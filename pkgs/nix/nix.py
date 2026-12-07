#!/usr/bin/env python3
"""Wrapper around nix: dotfiles-aware installables, nom output, and nh subcommands."""

import getpass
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
CLEAN_DEFAULTS = CFG.get("clean_defaults", [])

NIX_SETTINGS = [("warn-dirty", "false")]
if CFG["substituters"]:
    NIX_SETTINGS.append(("extra-substituters", " ".join(CFG["substituters"])))
if CFG["trusted_keys"]:
    NIX_SETTINGS.append(("extra-trusted-public-keys", " ".join(CFG["trusted_keys"])))
NIX_OPTS = [x for name, value in NIX_SETTINGS for x in ("--option", name, value)]

VALUE_FLAGS = {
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
    "-f": 1, "--file": 1, "-A": 1, "--attr": 1, "--expr": 1, "--apply": 1,
    "-H": 1, "--hostname": 1, "-s": 1, "--specialisation": 1,
    "--target-host": 1, "--build-host": 1, "--root": 1,
    "-k": 1, "--keep": 1, "-u": 1, "--unset": 1, "--redirect": 2,
}

# Flags accepted by `nix shell` / `nix develop` but not by `nix build` / `nix print-dev-env`
EXEC_ONLY_FLAGS = {
    "-i": 0, "--ignore-environment": 0,
    "-k": 1, "--keep": 1, "-u": 1, "--unset": 1,
    "--build": 0, "--configure": 0, "--check": 0, "--install": 0,
    "--installcheck": 0, "--unpack": 0, "--patch": 0, "--redirect": 2,
}

COMMAND_FLAGS = {"-c", "--command"}
FILE_FLAGS = {"-f", "--file", "--expr", "-A", "--attr"}

INSTALLABLE_SUBS = {"eval", "path-info", "log", "copy", "why-depends",
                    "print-dev-env", "bundle"}
NOM_SUBS = {"print-dev-env", "bundle"}

PROFILE_INSTALL_SUBS = {"install", "add"}
PROFILE_BUILD_SUBS = {"install", "add", "upgrade"}

NH_FLAKE_SUBS = {"switch", "boot", "test", "build", "repl"}
DIFF_SUBS = {"switch", "boot", "test"}
NH_GLOBAL_VALUE_FLAGS = {"-e", "--elevation-strategy"}
NH_GLOBAL_FLAGS = {"-h", "--help", "-V", "--version"}
NH_VERBOSITY = re.compile(r"-[vq]+")
CLEAN_KEEP_FLAGS = {"-k", "--keep", "-K", "--keep-since"}
FLAKE_LOCK_SUBS = {"update", "lock"}
WRAPPER_FLAGS = {"--allow-write", "--no-nom", "--no-prebuild", "--yes",
                 "--show-resolved", "--show-cmd", "--show-diff",
                 "--unfree", "--insecure", "--broken"}
LOCK_ERROR = re.compile(r"lock file|no-write-lock-file", re.IGNORECASE)

ALLOW_ENV = {
    "unfree": "NIXPKGS_ALLOW_UNFREE",
    "insecure": "NIXPKGS_ALLOW_INSECURE",
    "broken": "NIXPKGS_ALLOW_BROKEN",
}

DRY_RUN = False
ENV_OVERRIDES = {}


@dataclass(frozen=True)
class Opts:
    allow_write: bool = False
    use_nom: bool = True
    no_prebuild: bool = False
    yes: bool = False
    show_resolved: bool = False
    show_cmd: bool = False
    show_diff: bool = False
    unfree: bool = False
    insecure: bool = False
    broken: bool = False

    @property
    def impure(self):
        return self.unfree or self.insecure or self.broken


def die(msg, code=1):
    print(f"nix: {msg}", file=sys.stderr)
    sys.exit(code)


def nix(*args):
    return [NIX, *NIX_OPTS, *args]


def base_env():
    return {**os.environ, **ENV_OVERRIDES}


def config_env():
    # nh and nixos-install spawn nix internally and expose no option flag for it,
    # so the settings can only reach them through NIX_CONFIG.
    env = base_env()
    lines = [env.get("NIX_CONFIG", "")] + [f"{name} = {value}" for name, value in NIX_SETTINGS]
    env["NIX_CONFIG"] = "\n".join(x for x in lines if x)
    return env


def nh_env():
    env = config_env()
    env["PATH"] = os.path.dirname(NOM) + os.pathsep + env.get("PATH", "")
    env["NIXW_NO_NOM"] = "1"
    return env


def nom_active(opts):
    if not opts.use_nom or DRY_RUN or os.environ.get("NIXW_NO_NOM"):
        return False
    return sys.stderr.isatty()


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
        ans = input("Type 'yes' to continue: ")
    except EOFError:
        ans = ""
    return ans.strip() == "yes"


def parse_wrapper_flags(argv):
    k = argv.index("--") if "--" in argv else len(argv)
    own, tail = argv[:k], argv[k:]
    opts = Opts(
        allow_write="--allow-write" in own,
        use_nom="--no-nom" not in own,
        no_prebuild="--no-prebuild" in own,
        yes="--yes" in own,
        show_resolved="--show-resolved" in own,
        show_cmd="--show-cmd" in own,
        show_diff="--show-diff" in own,
        unfree="--unfree" in own,
        insecure="--insecure" in own,
        broken="--broken" in own,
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


def strip_flags(args, flags):
    out = []
    i = 0
    while i < len(args):
        a = args[i]
        name = a.split("=", 1)[0]
        if name in flags:
            if "=" not in a:
                i += flags[name]
        else:
            out.append(a)
        i += 1
    return out


def split_command(args):
    for i, a in enumerate(args):
        if a == "--" or a in COMMAND_FLAGS:
            return args[:i], args[i + 1:]
    return args, []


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
    pos = positional_indices(rest)
    if first_only:
        pos = pos[:1]
    for i in pos:
        rest[i] = resolve(rest[i], opts.allow_write)
    return finish_resolved([rest[i] for i in pos], opts)


def rewrite_dotfiles_only(rest, allow_write):
    for i in positional_indices(rest):
        if rest[i].startswith("dotfiles#") or rest[i] == "dotfiles":
            rest[i] = resolve(rest[i], allow_write)


def rewrite_args(rest, opts, first_only=False):
    if uses_file_input(rest):
        rewrite_dotfiles_only(rest, opts.allow_write)
    else:
        rewrite_installables(rest, opts, first_only)


def eval_args(opts):
    args = [] if opts.allow_write else ["--no-write-lock-file"]
    if opts.impure:
        args.append("--impure")
    return args


def run_with_nom(cmd, opts, nix_cmd=True, stdout=None):
    env = base_env()
    if not nom_active(opts):
        return run_cmd(cmd, env)

    if nix_cmd:
        cmd = [cmd[0], "--log-format", "internal-json", "-v", *cmd[1:]]

    proc = subprocess.Popen(cmd, env=env, stdout=stdout, stderr=subprocess.PIPE,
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
        print("nix: flake.lock needs updating. Re-run with --allow-write to write it.",
              file=sys.stderr)
    return rc


def prebuild(args, opts):
    if opts.no_prebuild or not nom_active(opts):
        return
    if not (positional_indices(args) or uses_file_input(args)):
        return
    cmd = nix("build", "--no-link", *eval_args(opts), *strip_flags(args, EXEC_ONLY_FLAGS))
    rc = run_with_nom(cmd, opts)
    if rc:
        sys.exit(rc)


def cmd_build(rest, opts):
    rewrite_args(rest, opts)
    cmd = nix("build", *eval_args(opts), *rest)
    if "--json" in rest:
        return run_cmd(cmd, base_env())
    return run_with_nom(cmd, opts)


def cmd_shell(rest, opts):
    args, command = split_command(rest)
    rewrite_args(args, opts)
    prebuild(args, opts)
    cmd = nix("shell", *eval_args(opts), *args, *(["-c", *command] if command else []))
    exec_cmd(cmd, base_env())


def cmd_run(rest, opts):
    k = rest.index("--") if "--" in rest else len(rest)
    args, tail = rest[:k], rest[k:]
    rewrite_args(args, opts, first_only=True)
    pos = positional_indices(args)
    prebuild(args[:pos[0] + 1] if pos else args, opts)
    exec_cmd(nix("run", *eval_args(opts), *args, *tail), base_env())


def cmd_develop(rest, opts):
    args, command = split_command(rest)
    rewrite_args(args, opts, first_only=True)
    if nom_active(opts) and not opts.no_prebuild:
        probe = nix("print-dev-env", *eval_args(opts), *strip_flags(args, EXEC_ONLY_FLAGS))
        rc = run_with_nom(probe, opts, stdout=subprocess.DEVNULL)
        if rc:
            return rc
    cmd = nix("develop", *eval_args(opts), *args, *(["-c", *command] if command else []))
    exec_cmd(cmd, base_env())


def cmd_profile(rest, opts):
    if not rest:
        exec_cmd(nix("profile"), base_env())
    sub, args = rest[0], rest[1:]
    if sub in PROFILE_INSTALL_SUBS:
        rewrite_args(args, opts)
        cmd = nix("profile", sub, *eval_args(opts), *args)
    else:
        cmd = nix("profile", *rest)
    if sub in PROFILE_BUILD_SUBS:
        return run_with_nom(cmd, opts)
    exec_cmd(cmd, base_env())


def cmd_installables(sub, rest, opts):
    rewrite_args(rest, opts)
    cmd = nix(sub, *eval_args(opts), *rest)
    if sub in NOM_SUBS:
        return run_with_nom(cmd, opts)
    exec_cmd(cmd, base_env())


def cmd_flake(rest, opts):
    if not rest:
        exec_cmd(nix("flake"), base_env())
    sub, args = rest[0], rest[1:]
    if sub in FLAKE_LOCK_SUBS:
        if not opts.allow_write:
            die(f"'nix flake {sub}' would write flake.lock in the current directory. "
                "Add --allow-write if that is what you want.")
    else:
        rewrite_dotfiles_only(args, opts.allow_write)
    cmd = nix("flake", sub, *args)
    if sub == "check":
        return run_with_nom(cmd, opts)
    exec_cmd(cmd, base_env())


def is_flake_ref(ref):
    if ref in ("nixpkgs", "dotfiles") or ref.startswith(("nixpkgs/", ".", "/", "~")):
        return True
    return "#" in ref or ":" in ref


def cmd_search(rest, opts):
    pos = positional_indices(rest)
    if pos and not is_flake_ref(rest[pos[0]]):
        rest.insert(pos[0], "nixpkgs")
    rewrite_dotfiles_only(rest, opts.allow_write)
    exec_cmd(nix("search", *rest), base_env())


def cmd_update(rest, _opts):
    exec_cmd(nix("flake", "update", "--flake", DOTFILES, *rest), base_env())


def cmd_size(rest, opts):
    rewrite_args(rest, opts)
    rc = run_with_nom(nix("build", "--no-link", *eval_args(opts), *rest), opts)
    if rc or DRY_RUN:
        return rc
    exec_cmd(nix("path-info", "-Sh", *eval_args(opts), *rest), base_env())


def cmd_passthrough(sub, rest, opts):
    rewrite_dotfiles_only(rest, opts.allow_write)
    exec_cmd(nix(sub, *rest), base_env())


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
            die("--root requires a path")
        root = rest[i + 1]
        del rest[i:i + 2]

    pos = positional_indices(rest)
    host = rest[pos[0]] if pos else socket.gethostname()

    if os.geteuid() != 0:
        die("nix os install requires root, run it with sudo")
    if not os.path.ismount(root):
        die(f"{root} is not mounted")

    print(f"Installing host '{host}' from {DOTFILES} into {root}.")
    print("Existing data under this root may be overwritten.")
    if not confirm(opts):
        die("cancelled", 130)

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


def home_profile():
    state = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
    return state / "nix/profiles/home-manager"


def default_name(kind):
    if kind == "home":
        return f"{getpass.getuser()}@{socket.gethostname()}"
    return socket.gethostname()


def diff_spec(kind, name):
    if kind == "home":
        return f'homeConfigurations."{name}".activationPackage', str(home_profile())
    attr_set = "nixosConfigurations" if kind == "os" else "darwinConfigurations"
    return f"{attr_set}.{name}.config.system.build.toplevel", "/run/current-system"


def show_closure_diff(kind, name, opts):
    attr, current = diff_spec(kind, name)
    target = f"{DOTFILES}#{attr}"
    rc = run_with_nom(nix("build", "--no-link", target), opts)
    if rc:
        die("build failed, cannot show diff", rc)
    if DRY_RUN:
        return
    proc = subprocess.run(nix("path-info", target), env=base_env(),
                          text=True, stdout=subprocess.PIPE)
    if proc.returncode != 0:
        die("could not resolve the built path", proc.returncode)
    subprocess.call(nix("store", "diff-closures", current, proc.stdout.strip()),
                    env=base_env())


def cmd_diff(kind, rest, opts):
    pos = positional_indices(rest)
    name = rest[pos[0]] if pos else default_name(kind)
    show_closure_diff(kind, name, opts)
    return 0


def cmd_nh(kind, rest, opts):
    global_args, rest = split_nh_globals(rest)
    if not rest:
        exec_cmd([NH, *global_args, kind], nh_env())

    sub, rest = rest[0], rest[1:]
    if kind == "os" and sub == "install":
        return cmd_install(rest, opts)
    if sub == "diff":
        return cmd_diff(kind, rest, opts)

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
                die("cancelled", 130)

        rest.append(target)

    exec_cmd([NH, *global_args, kind, sub, *rest], nh_env())


def cmd_clean(rest, _opts):
    args = list(rest)
    has_keep = any(a.split("=", 1)[0] in CLEAN_KEEP_FLAGS for a in args)
    if args and not has_keep:
        args += CLEAN_DEFAULTS
    exec_cmd([NH, "clean", *args], nh_env())


HANDLERS = {
    "os": partial(cmd_nh, "os"),
    "home": partial(cmd_nh, "home"),
    "darwin": partial(cmd_nh, "darwin"),
    "clean": cmd_clean,
    "build": cmd_build,
    "shell": cmd_shell,
    "run": cmd_run,
    "develop": cmd_develop,
    "profile": cmd_profile,
    "flake": cmd_flake,
    "search": cmd_search,
    "update": cmd_update,
    "size": cmd_size,
    **{sub: partial(cmd_installables, sub) for sub in INSTALLABLE_SUBS},
}


def main(argv):
    global DRY_RUN
    opts, args = parse_wrapper_flags(argv)
    DRY_RUN = opts.show_cmd
    ENV_OVERRIDES.update({var: "1" for attr, var in ALLOW_ENV.items() if getattr(opts, attr)})

    if not args:
        exec_cmd(nix(), base_env())
    head, rest = args[0], args[1:]
    if head.startswith("-"):
        exec_cmd(nix(*args), base_env())

    handler = HANDLERS.get(head)
    if handler is None:
        return cmd_passthrough(head, rest, opts)
    return handler(rest, opts)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
