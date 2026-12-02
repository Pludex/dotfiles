#!/usr/bin/env python3
"""Wrapper around nix: dotfiles-aware installables, nom output, and nh subcommands."""

import json
import os
import re
import shlex
import shutil
import socket
import subprocess
import sys
from dataclasses import dataclass
from functools import partial
from pathlib import Path

CFG = json.loads(Path(os.environ["NIXW_CONFIG"]).read_text())
NIX = CFG["nix"]
NOM = CFG["nom"]
NH = CFG["nh"]
DOTFILES = CFG["dotfiles"]
DOTFILES_REF = CFG["dotfiles_ref"]
# Extra args appended to `nh clean` when the user gives no --keep/--keep-since.
CLEAN_DEFAULTS = CFG.get("clean_defaults", [])

# Nix flags that consume the following argument(s), so those values are not read as installables.
VALUE_FLAGS = {
    # generic nix
    "-o": 1, "--out-link": 1, "-I": 1, "--store": 1, "--eval-store": 1,
    "--inputs-from": 1, "--update-input": 1, "--reference-lock-file": 1,
    "--profile": 1, "-j": 1, "--max-jobs": 1, "--cores": 1,
    "--option": 2, "--arg": 2, "--argstr": 2,
    "--override-input": 2, "--override-flake": 2,
    "--log-format": 1, "--log-lines": 1, "--max-silent-time": 1,
    "--timeout": 1, "--system": 1, "--builders": 1,
    "--extra-experimental-features": 1, "--substituters": 1,
    "--extra-substituters": 1, "--extra-trusted-public-keys": 1,
    "--include": 1, "--to": 1, "--from": 1, "--bundler": 1,
    # file / expression selection
    "-f": 1, "--file": 1, "-A": 1, "--attr": 1, "--expr": 1, "--apply": 1,
    # nixos-install / nh
    "-H": 1, "--hostname": 1, "-s": 1, "--specialisation": 1,
    "--target-host": 1, "--build-host": 1, "--root": 1,
}

# When one of these is present, positionals are attribute paths, not installables.
FILE_FLAGS = {"-f", "--file", "--expr", "-A", "--attr"}

# nix subcommands whose positional arguments are installables.
INSTALLABLE_SUBS = {"eval", "path-info", "log", "copy", "why-depends",
                    "print-dev-env", "bundle"}

NH_FLAKE_SUBS = {"switch", "boot", "test", "build", "repl"}
DIFF_SUBS = {"switch", "boot", "test"}
NH_GLOBAL_VALUE_FLAGS = {"-e", "--elevation-strategy"}
NH_GLOBAL_FLAGS = {"-h", "--help", "-V", "--version"}
NH_VERBOSITY = re.compile(r"-[vq]+")
CLEAN_KEEP_FLAGS = {"-k", "--keep", "-K", "--keep-since"}
FLAKE_LOCK_SUBS = {"update", "lock"}
WRAPPER_FLAGS = {"--allow-write", "--no-nom", "--yes", "--show-resolved",
                 "--show-cmd", "--show-diff"}
LOCK_ERROR = re.compile(r"lock file|no-write-lock-file", re.IGNORECASE)

DRY_RUN = False


@dataclass(frozen=True)
class Opts:
    allow_write: bool = False
    use_nom: bool = True
    yes: bool = False
    show_resolved: bool = False
    show_cmd: bool = False
    show_diff: bool = False


def die(msg, code=1):
    print(f"nix: {msg}", file=sys.stderr)
    sys.exit(code)


def build_env():
    env = os.environ.copy()
    lines = [env.get("NIX_CONFIG", ""), "warn-dirty = false"]
    if CFG["substituters"]:
        lines.append("extra-substituters = " + " ".join(CFG["substituters"]))
    if CFG["trusted_keys"]:
        lines.append("extra-trusted-public-keys = " + " ".join(CFG["trusted_keys"]))
    env["NIX_CONFIG"] = "\n".join(x for x in lines if x)
    return env


def nh_env():
    env = build_env()
    env["PATH"] = os.path.dirname(NOM) + os.pathsep + env.get("PATH", "")
    # nh calls nix through PATH, which may resolve back to this wrapper; skip nom in that nested call.
    env["NIXW_NO_NOM"] = "1"
    return env


def exec_cmd(cmd, env):
    if DRY_RUN:
        print(shlex.join(cmd))
        sys.exit(0)
    os.execve(cmd[0], cmd, env)


def run_cmd(cmd, env):
    if DRY_RUN:
        print(shlex.join(cmd))
        return 0
    return subprocess.call(cmd, env=env)


def confirm(opts):
    if opts.yes:
        return True
    try:
        ans = input("Gõ 'yes' để tiếp tục: ")
    except EOFError:
        ans = ""
    return ans.strip() == "yes"


def parse_wrapper_flags(argv):
    """Split wrapper flags from nix args. Everything after a bare '--' is passed through untouched."""
    k = argv.index("--") if "--" in argv else len(argv)
    own, tail = argv[:k], argv[k:]
    opts = Opts(
        allow_write="--allow-write" in own,
        use_nom="--no-nom" not in own,
        yes="--yes" in own,
        show_resolved="--show-resolved" in own,
        show_cmd="--show-cmd" in own,
        show_diff="--show-diff" in own,
    )
    return opts, [a for a in own if a not in WRAPPER_FLAGS] + tail


def positional_indices(args):
    out = []
    i = 0
    while i < len(args):
        a = args[i]
        if a == "--":
            break
        if a.startswith("-"):
            if "=" not in a:
                i += VALUE_FLAGS.get(a, 0)
            i += 1
            continue
        out.append(i)
        i += 1
    return out


def uses_file_input(args):
    return any(a.split("=", 1)[0] in FILE_FLAGS for a in args if a.startswith("-"))


def resolve(inst, allow_write):
    if inst == "dotfiles" or inst.startswith("dotfiles#"):
        base = DOTFILES if allow_write else DOTFILES_REF
        return base + inst[len("dotfiles"):]
    if inst.startswith((".", "/", "~")) or "#" in inst or ":" in inst:
        return inst
    return f"nixpkgs#{inst}"


def finish_resolved(items, opts):
    if opts.show_resolved:
        for item in items:
            print(item)
        sys.exit(0)
    return items


def rewrite_installables(rest, opts, first_only=False):
    """Resolve every positional as an installable (bare names become nixpkgs#name)."""
    pos = positional_indices(rest)
    if first_only:
        pos = pos[:1]
    for i in pos:
        rest[i] = resolve(rest[i], opts.allow_write)
    return finish_resolved([rest[i] for i in pos], opts)


def rewrite_dotfiles_only(rest, allow_write):
    """Only touch arguments explicitly prefixed with dotfiles#, leave everything else alone."""
    for i in positional_indices(rest):
        if rest[i].startswith("dotfiles#") or rest[i] == "dotfiles":
            rest[i] = resolve(rest[i], allow_write)


def rewrite_args(rest, opts):
    if uses_file_input(rest):
        rewrite_dotfiles_only(rest, opts.allow_write)
    else:
        rewrite_installables(rest, opts)


def lock_args(opts):
    # dotfiles-ref is read-only: without --allow-write, never rewrite flake.lock.
    return [] if opts.allow_write else ["--no-write-lock-file"]


def run_with_nom(cmd, opts, nix_cmd=True):
    env = build_env()
    if DRY_RUN or not opts.use_nom or os.environ.get("NIXW_NO_NOM") or not sys.stderr.isatty():
        return run_cmd(cmd, env)

    if nix_cmd:
        cmd = [cmd[0], "--log-format", "internal-json", *cmd[1:]]

    proc = subprocess.Popen(cmd, env=env, stderr=subprocess.PIPE,
                            text=True, errors="replace")
    nom = subprocess.Popen([NOM, "--json"], stdin=subprocess.PIPE,
                           text=True, env=env)
    saw_lock_error = False
    try:
        for line in proc.stderr:
            if line.startswith("@nix "):
                try:
                    nom.stdin.write(line)
                    nom.stdin.flush()
                except BrokenPipeError:
                    pass
            else:
                saw_lock_error |= bool(LOCK_ERROR.search(line))
                sys.stderr.write(line)
    finally:
        proc.stderr.close()
        rc = proc.wait()
        try:
            nom.stdin.close()
        except BrokenPipeError:
            pass
        nom.wait()

    if rc and saw_lock_error and not opts.allow_write:
        print("nix: flake.lock cần cập nhật. Chạy lại với --allow-write nếu muốn ghi.",
              file=sys.stderr)
    return rc


def cmd_build(rest, opts):
    rewrite_args(rest, opts)
    cmd = [NIX, "build", *lock_args(opts), *rest]
    if "--json" in rest:
        return run_cmd(cmd, build_env())
    return run_with_nom(cmd, opts)


def cmd_shell(rest, opts):
    rewrite_args(rest, opts)
    installables = [] if uses_file_input(rest) else [rest[i] for i in positional_indices(rest)]
    if "--" in rest:
        k = rest.index("--")
        prog = rest[k + 1:]
        rest = rest[:k] + (["-c", *prog] if prog else [])
    if installables:
        # Realize through nom first so the build log is readable; nix shell reuses the store paths.
        rc = run_with_nom([NIX, "build", "--no-link", *lock_args(opts), *installables], opts)
        if rc:
            return rc
    exec_cmd([NIX, "shell", *lock_args(opts), *rest], build_env())


def cmd_exec(sub, rest, opts):
    # run and develop are interactive, so their output is not piped through nom.
    rewrite_installables(rest, opts, first_only=True)
    exec_cmd([NIX, sub, *lock_args(opts), *rest], build_env())


def cmd_profile(rest, opts):
    if not rest or rest[0] not in ("install", "add"):
        exec_cmd([NIX, "profile", *rest], build_env())
    sub, args = rest[0], rest[1:]
    rewrite_args(args, opts)
    exec_cmd([NIX, "profile", sub, *lock_args(opts), *args], build_env())


def cmd_installables(sub, rest, opts):
    rewrite_args(rest, opts)
    exec_cmd([NIX, sub, *lock_args(opts), *rest], build_env())


def cmd_flake(rest, opts):
    if not rest:
        exec_cmd([NIX, "flake"], build_env())
    sub, args = rest[0], rest[1:]
    if sub in FLAKE_LOCK_SUBS:
        # These rewrite flake.lock in the current directory and the args are input names, not refs.
        if not opts.allow_write:
            die(f"'nix flake {sub}' sẽ ghi flake.lock ở thư mục hiện tại. "
                "Thêm --allow-write nếu đúng ý bạn.")
    else:
        rewrite_dotfiles_only(args, opts.allow_write)
    exec_cmd([NIX, "flake", sub, *args], build_env())


def cmd_passthrough(sub, rest, opts):
    # Unknown subcommands: only dotfiles# refs are rewritten, nothing else is guessed.
    rewrite_dotfiles_only(rest, opts.allow_write)
    exec_cmd([NIX, sub, *rest], build_env())


def cmd_install(rest, opts):
    extra = []
    if "--" in rest:
        k = rest.index("--")
        extra = rest[k + 1:]
        rest = rest[:k]

    root = "/mnt"
    if "--root" in rest:
        i = rest.index("--root")
        if i + 1 >= len(rest):
            die("--root cần một đường dẫn")
        root = rest[i + 1]
        del rest[i:i + 2]

    pos = positional_indices(rest)
    host = rest[pos[0]] if pos else socket.gethostname()

    if os.geteuid() != 0:
        die("nix os install cần quyền root, hãy chạy với sudo")
    if not os.path.ismount(root):
        die(f"{root} chưa được mount")

    print(f"Cài host '{host}' từ {DOTFILES} vào {root}.")
    print("Dữ liệu hiện có dưới root này có thể bị ghi đè.")
    if not confirm(opts):
        die("đã hủy", 130)

    installer = shutil.which("nixos-install") or "/run/current-system/sw/bin/nixos-install"
    cmd = [installer, "--flake", f"{DOTFILES}#{host}", "--root", root, *extra]
    return run_with_nom(cmd, opts, nix_cmd=False)


def split_nh_globals(args):
    out = []
    i = 0
    while i < len(args):
        a = args[i]
        if a in NH_GLOBAL_VALUE_FLAGS:
            out.extend(args[i:i + 2])
            i += 2
        elif a.startswith("--elevation-strategy=") or a in NH_GLOBAL_FLAGS or NH_VERBOSITY.fullmatch(a):
            out.append(a)
            i += 1
        else:
            break
    return out, args[i:]


def show_closure_diff(kind, host, opts):
    """Build the new system closure and print what changes against the running one."""
    attr_set = "nixosConfigurations" if kind == "os" else "darwinConfigurations"
    attr = f"{DOTFILES}#{attr_set}.{host}.config.system.build.toplevel"
    env = build_env()
    proc = subprocess.run([NIX, "build", "--no-link", "--print-out-paths", attr],
                          env=env, text=True, stdout=subprocess.PIPE)
    if proc.returncode != 0:
        die("build thất bại, không hiển thị được diff", proc.returncode)
    new_path = proc.stdout.strip().splitlines()[-1]
    subprocess.call([NIX, "store", "diff-closures", "/run/current-system", new_path], env=env)


def cmd_nh(kind, rest, opts):
    global_args, rest = split_nh_globals(rest)
    if not rest:
        exec_cmd([NH, *global_args, kind], nh_env())

    sub, rest = rest[0], rest[1:]
    if kind == "os" and sub == "install":
        return cmd_install(rest, opts)

    if sub in NH_FLAKE_SUBS:
        pos = positional_indices(rest)
        if pos:
            host = rest.pop(pos[0])
        elif kind in ("os", "darwin"):
            host = socket.gethostname()
        else:
            host = None
        target = f"{DOTFILES}#{host}" if host else DOTFILES
        finish_resolved([target], opts)

        if opts.show_diff and kind in ("os", "darwin") and sub in DIFF_SUBS and not DRY_RUN:
            show_closure_diff(kind, host, opts)
            if not confirm(opts):
                die("đã hủy", 130)

        rest.append(target)

    exec_cmd([NH, *global_args, kind, sub, *rest], nh_env())


def cmd_clean(rest, _opts):
    args = list(rest)
    has_keep = any(a.split("=", 1)[0] in CLEAN_KEEP_FLAGS for a in args)
    if args and not has_keep:
        args += CLEAN_DEFAULTS
    exec_cmd([NH, "clean", *args], nh_env())


def cmd_flake_help_guard(rest, opts):
    return cmd_flake(rest, opts)


HANDLERS = {
    "os": partial(cmd_nh, "os"),
    "home": partial(cmd_nh, "home"),
    "darwin": partial(cmd_nh, "darwin"),
    "clean": cmd_clean,
    "build": cmd_build,
    "shell": cmd_shell,
    "run": partial(cmd_exec, "run"),
    "develop": partial(cmd_exec, "develop"),
    "profile": cmd_profile,
    "flake": cmd_flake,
    **{sub: partial(cmd_installables, sub) for sub in INSTALLABLE_SUBS},
}


def main(argv):
    global DRY_RUN
    opts, args = parse_wrapper_flags(argv)
    DRY_RUN = opts.show_cmd

    if not args:
        exec_cmd([NIX], build_env())
    head, rest = args[0], args[1:]
    if head.startswith("-"):
        exec_cmd([NIX, *args], build_env())

    handler = HANDLERS.get(head)
    if handler is None:
        return cmd_passthrough(head, rest, opts)
    return handler(rest, opts)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
