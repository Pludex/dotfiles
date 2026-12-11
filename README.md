# dotfiles

Personal NixOS configuration by [@Pludex](https://github.com/Pludex), built on [flake-parts](https://github.com/hercules-ci/flake-parts) with a custom profile-based framework. The system, Home Manager, and NixVim are all declared in this repository, with a single source of truth defined in `flake/base.nix`.

![Hyprland desktop](assets/hyprland.png)

> This repo targets NixOS only. Darwin (macOS) is not supported yet, but the architecture makes it straightforward to add.

## Screenshots

![Ghostty with Fish and fastfetch](assets/terminal.png)

![NixVim editing flake.nix](assets/coding.png)

## Overview

| Component | Choice                    |
| --------- | ------------------------- |
| Distro    | NixOS                     |
| WM        | Hyprland (main)           |
| Bar       | Waybar                    |
| Terminal  | Ghostty                   |
| Shell     | Fish                      |
| Editor    | NixVim (profile `coding`) |
| Theming   | Carbonfox via Stylix      |

Other desktops live in `desktops/`:

- `mango`, `niri`, `river`: work in progress
- `plasma6`, `tty`: available, rarely used

## Highlights

- **NixOS, Home Manager, and NixVim** configured in one flake.
- **Single source of truth** (`flake/base.nix`): shared packages, overlays, and helpers for every configuration.
- **Module registry**: modules, tools, and features are declared once and selected by name from profiles.
- **Carbonfox theme** applied across the system with [Stylix](https://github.com/nix-community/stylix), except NixVim.
- **Secrets** managed with [sops-nix](https://github.com/Mic92/sops-nix) and an age key.
- **Wrapper CLI** that adds a better developer experience and integrates tools such as [nh](https://github.com/nix-community/nh).

## How it works

### Single source of truth

`flake/base.nix` builds the package sets, channels, and helpers that every configuration uses. Hosts and profiles read from it instead of importing nixpkgs on their own, so package and overlay setup is defined in one place.

### Registry

The registry (`flake/registry.nix`) decides what a machine gets:

- **`modules.<framework>.<catalog>.<name>`** declares a module once. Frameworks include `nixos`, `home`, `rootHome`, and `nixvim`.
- **`tools.<domain>.<slot>.<backend>`** defines mutually exclusive backends. For example, `desktop.launcher` can select `walker`. Each slot takes exactly one backend.
- **`profiles.<name>`** selects modules, tools, features, and a desktop for a kind of machine or purpose.
- **`features.<name>`** adds cross-framework concepts that combine with each other.
- **`desktops.<name>`** provides a desktop environment. Each profile uses at most one.
- **`roles.<name>`** describes the kind of machine. Hosts assign roles, and roles belong to `roleGroups` that can gate features and profiles.

### Hosts

Each machine is an entry in `hosts.<name>` (defined in `flake/host.nix`). A host sets its system, role, and GPUs, and can inherit them from another host with `extends`.

## Structure

```
assets/     # screenshots
desktops/   # window managers and desktop environments
emacs/      # Doom Emacs config (abandoned, unfinished)
features/   # larger self-contained features (hermes-agent, omniroute, ...)
flake/      # flake definition, base.nix (single source of truth), registry, hosts
home/       # Home Manager configuration: shell, terminal, git, tools, apps
hosts/      # per-machine configuration, currently dp7530
lib/        # utility functions (lib extension)
modules/    # shared NixOS, Home Manager, and NixVim modules
nixos/      # system-level services and applications
overlays/   # nixpkgs overlays
patches/    # patches applied to upstream packages
pkgs/       # packages written or repackaged here
profiles/   # named selections: coding, desktop, ci, live, leetcode
scripts/    # helper scripts
secrets/    # secrets encrypted with sops/age and raw age files
settings/   # identity, appearance, environment, and secrets settings
```

## Requirements

- NixOS with flakes enabled
- An age key at `/hub/secrets/dotfiles.age-key.txt`

Without this key, sops cannot decrypt the secrets and will fail with an error about a missing age key. Nothing else needs to be prepared.

## Installation

This repository uses a wrapper around `nix` that adds developer tooling. Cachix and several other components depend on the wrapper, so **always apply the configuration through it** instead of running `nixos-rebuild` directly.

```bash
git clone https://github.com/Pludex/dotfiles.git
cd dotfiles
nix run .#nix -- os switch
```

Make sure `/hub/secrets/dotfiles.age-key.txt` exists before running the command.

## Adding a new host

1. Add an entry in `flake/host.nix`. If the new machine is similar to an existing host, inherit from it with `extends`:

   ```nix
   hosts.my-laptop = {
     extends = "dp7530";
     # withHome = false; # disable Home Manager for this host
   };
   ```

2. Without `extends`, set `system` and `role` yourself. `gpus` defaults to an empty list.

3. Add host-specific modules under `modules.<framework>` (for example `nixos` or `home`). Modules from a child host are applied after its parent's, so they can override them.

4. Create `hosts/<name>/` with `default.nix` and `hardware-configuration.nix`. Copying `hosts/dp7530/` is a good starting point.

## Secrets

`secrets/` only contains encrypted files and public keys:

| Pattern                    | Encrypted with                                          |
| -------------------------- | ------------------------------------------------------- |
| `*.enc.yaml`, `*.enc.json` | [sops](https://github.com/getsops/sops)                 |
| `*.age`                    | raw [age](https://github.com/FiloSottile/age) (no sops) |
| `*.pub`                    | public keys, safe to read                               |

These files are encrypted for my own keys. If you fork this repo, you must replace them with your own secrets.

## Theming

Colors, fonts, and wallpapers are managed by [Stylix](https://github.com/nix-community/stylix). `pkgs/schemes` extends [tinted-theming/schemes](https://github.com/tinted-theming/schemes) with extra color schemes.

## Notes

- The Hyprland configuration has not been fully tested after several refactors, so some parts may be broken. It will be fixed as it is needed.
- This repo is tied to my hardware and personal data. Use it as a reference for the structure rather than cloning it as is.
- `emacs/` and `features/android-remote-control-mcp` are unfinished.

## Credits

- [Stylix](https://github.com/nix-community/stylix)
- [tinted-theming/schemes](https://github.com/tinted-theming/schemes)

## License

[MIT](LICENSE) © Pludex
