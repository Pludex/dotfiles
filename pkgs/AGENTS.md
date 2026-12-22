# AGENTS.md: Adding a package to `myPkgs`

`myPkgs` is a flat package registry implemented in `package.nix` (a flake-parts module). Each entry `myPkgs.<name>` is exposed as:

| Output                                        | Condition                                                        |
| --------------------------------------------- | ---------------------------------------------------------------- |
| `pkgs.myPkgs.<name>` (overlay)                | always                                                           |
| `packages.<system>.<name>`                    | always                                                           |
| `ciPackages.<system>."myPkgs-<name>"`         | `ci.cache != null` and the package is available on that platform |
| update script in `myPkgsUpdateScripts.<name>` | `updateScript` is set                                            |

Adding a package should not require editing `package.nix`.

## Before writing anything

1. Run `grep -rn "myPkgs" --include='*.nix' .` to find where entries are registered, and follow that convention.
2. Find the value of `paths.rela.pkgs`. This is the pkgs directory referred to below.
3. Check `pureBase.cachix` for the valid cache keys.
4. Check that nixpkgs does not already provide what you need.

## Steps

1. Create `<pkgs dir>/<name>/default.nix` (or `<pkgs dir>/<name>.nix`). Use a directory if the package has patches, sources or an update script.
2. Register it the same way existing entries are registered, e.g. `myPkgs.<name> = <path to the file or directory>;`.
3. `git add` every new file. Flakes ignore untracked files.
4. Verify (see below).

The name must match `[A-Za-z_][A-Za-z0-9_'-]*`.

## Package file forms

A path entry must import to a **function**. How it is called depends on its arguments:

| Header                                     | Called as                   |
| ------------------------------------------ | --------------------------- |
| `{ lib, stdenv, ... }:` (named arguments)  | `pkgs.callPackage file { }` |
| `pkgs:` or `{ ... }:` (no named arguments) | `file pkgs`                 |

Prefer named arguments. The function must return either a derivation or an attrset with a `package` field.

Entries can also be written inline as a function, a derivation or an attrset with `package`. An inline function is always called with the whole `pkgs` set, not through `callPackage`. Inline entries get no `PKG_DIR` in update scripts.

To depend on another entry, take `myPkgs` as an argument and use `myPkgs.<other>`.

### Plain package

```nix
{ writeShellApplication, jq }:
writeShellApplication {
  name = "json-keys";
  runtimeInputs = [ jq ];
  text = ''jq 'keys' "$@"'';
}
```

### Package with metadata

```nix
{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update,
}:
{
  package = stdenv.mkDerivation (finalAttrs: {
    pname = "example";
    version = "1.0.0";

    src = fetchFromGitHub {
      owner = "owner";
      repo = "example";
      tag = "v${finalAttrs.version}";
      hash = lib.fakeHash;
    };

    meta = {
      description = "Example tool";
      platforms = lib.platforms.linux;
      mainProgram = "example";
    };
  });

  updateScript = ./update.sh;
  updateRuntimeInputs = [ nix-update ];
  ci.cache = "main";
}
```

Replace `lib.fakeHash` with the real hash reported by the first failing build.

| Field                 | Meaning                                                                  |
| --------------------- | ------------------------------------------------------------------------ |
| `package`             | Required. The derivation.                                                |
| `updateScript`        | Optional. A `.sh` path or a derivation.                                  |
| `updateRuntimeInputs` | Optional. Tools available to a `.sh` update script.                      |
| `ci.cache`            | A key of `pureBase.cachix`. Defaults to `"main"`. Use `null` to skip CI. |
| anything else         | Added as an attribute of the package.                                    |

Set `meta.platforms` accurately, because CI uses it to filter packages.

## Update scripts

A `.sh` script is wrapped with `writeShellApplication`, so it runs under `set -euo pipefail` and must pass ShellCheck. It must be run from the repository root.

| Variable    | Value                                                                         |
| ----------- | ----------------------------------------------------------------------------- |
| `REPO_ROOT` | Directory the script was started from                                         |
| `PKG_NAME`  | Entry name                                                                    |
| `PKG_DIR`   | Directory of the package; set only for path entries inside the pkgs directory |

Example `update.sh`:

```bash
nix-update --flake "$PKG_NAME"
```

The script must be safe to run repeatedly and make no changes when the package is already up to date.

## Verify

Replace `<system>` with the target, e.g. `x86_64-linux`.

```bash
nix build .#<name>
nix eval .#legacyPackages.<system>.myPkgs.<name>.name
nix eval .#ciPackages.<system> --apply builtins.attrNames
```

If there is an update script, find how this repository runs `myPkgsUpdateScripts`, run it, then check `git diff`.

## Common errors

| Error                                                            | Fix                                          |
| ---------------------------------------------------------------- | -------------------------------------------- |
| `path '...' does not exist`                                      | Check the spelling and `git add` the file.   |
| `must evaluate to a derivation or an attrs with a package field` | Fix the return value.                        |
| `unknown cache '...'`                                            | Use a key from `pureBase.cachix`, or `null`. |
| `invalid name`                                                   | Rename the entry.                            |

One broken entry can fail evaluation of the whole registry, so read the entry name in the error message first.
