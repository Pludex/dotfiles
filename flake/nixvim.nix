{
  lib,
  config,
  inputs,
  flake-parts-lib,
  ...
}:
let
  inherit (lib) mkOption types;
  cfg = config;

  hostOf = c: if c.host == null then null else cfg.builders.host c.host;

  # host is null for host-independent profiles, role is then null and all role flags false
  metaOf =
    profile: c:
    cfg.builders.mkMeta {
      name = profile;
      inherit profile;
      host = hostOf c;
    };

  launcherModule =
    { pkgs, ... }:
    let
      tomlFormat = pkgs.formats.toml { };
    in
    {
      options = {
        startupArgs = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Extra arguments passed to nvim on startup (after `--` in neovide).";
        };
        guiFonts = mkOption {
          type = types.listOf types.package;
          default = [ ];
          description = "Font packages bundled into the neovide launcher via a private fontconfig.";
        };

        launcher = {
          defaultMode = mkOption {
            type = types.enum [
              "gui"
              "tui"
            ];
            default = "gui";
            description = "What the launcher starts when neither --gui nor --tui is given.";
          };

          env = mkOption {
            type = types.attrsOf types.str;
            default = { };
            description = "Environment variables exported by the launcher in both modes.";
          };

          neovide = {
            package = mkOption {
              type = types.package;
              default = pkgs.neovide;
              description = "Neovide package used by the launcher.";
            };
            args = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "Extra neovide flags (placed before `--`).";
            };
            settings = mkOption {
              inherit (tomlFormat) type;
              default = { };
              description = ''
                Neovide config.toml contents. When non-empty, the generated file
                is forced through NEOVIDE_CONFIG.
              '';
            };
          };

          desktop = {
            enable = mkOption {
              type = types.bool;
              default = true;
              description = "Generate a .desktop entry for the GUI launcher.";
            };
            name = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Desktop entry name, defaults to the profile name.";
            };
            genericName = mkOption {
              type = types.str;
              default = "Text Editor";
            };
            comment = mkOption {
              type = types.str;
              default = "Edit text files";
            };
            icon = mkOption {
              type = types.either types.path types.str;
              default = "neovide";
              description = "Icon name or path.";
            };
            categories = mkOption {
              type = types.listOf types.str;
              default = [
                "Development"
                "TextEditor"
              ];
            };
            mimeTypes = mkOption {
              type = types.listOf types.str;
              default = [
                "text/plain"
                "text/markdown"
              ];
            };
            keywords = mkOption {
              type = types.listOf types.str;
              default = [
                "vim"
                "neovim"
                "editor"
              ];
            };
            startupWMClass = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Window class / app id, defaults to the profile name.";
            };
            extraConfig = mkOption {
              type = types.attrsOf types.str;
              default = { };
              description = "Extra keys for the [Desktop Entry] section.";
            };
          };
        };
      };
    };

  # Wrapper for $EDITOR: when run inside a nvim :terminal ($NVIM is set),
  # open the file in that running instance; otherwise start a plain nvim.
  mkNvimEdit =
    pkgs:
    pkgs.writeShellApplication {
      name = "nvim-edit";
      runtimeInputs = [
        pkgs.neovim-remote
        pkgs.neovim-unwrapped
      ];
      text = ''
        if [ -n "''${NVIM:-}" ]; then
          exec nvr --servername "$NVIM" --nostart --remote-tab-wait \
            -c 'setlocal bufhidden=wipe' "$@"
        fi
        exec nvim "$@"
      '';
    };

  mkConfig =
    base: profile: c:
    let
      host = hostOf c;
      meta = base.configMeta.nixvim.${profile};
      resolved = cfg.resolve meta;
    in
    inputs.nixvim.lib.evalNixvim {
      extraSpecialArgs = base.extraSpecialArgs // {
        inherit base host meta;
      };
      modules =
        cfg.nixvimModules
        ++ c.extraModules
        ++ cfg.builders.hostModules host "nixvim"
        ++ (resolved.nixvim or [ ])
        ++ [
          # Overlays are baked into base.pkgs
          { nixpkgs.pkgs = base.pkgs; }
          (
            { pkgs, ... }:
            let
              nvimEdit = mkNvimEdit pkgs;
            in
            {
              extraConfigLua = ''
                vim.env.EDITOR = "${nvimEdit}/bin/nvim-edit"
                vim.env.VISUAL = vim.env.EDITOR
              '';
            }
          )
          launcherModule
        ];
    };

  # `<profile> [files/neovide flags] -- [nvim flags]`
  # Starts neovide by default, `--tui` runs plain nvim, `--gui` forces neovide.
  # --tui/--gui are only parsed before `--`, so they never reach nvim.
  mkPackage =
    {
      profile,
      pkgs,
      nc,
    }:
    let
      l = nc.launcher;
      d = l.desktop;
      orProfile = v: if v == null then profile else v;
      wmClass = orProfile d.startupWMClass;

      nvimBin = "${nc.build.package}/bin/nvim";
      # nixpkgs' neovide is a wrapper without meta.mainProgram, the binary is plain `neovide`
      neovideBin = lib.getExe' l.neovide.package "neovide";
      nvimArgs = lib.escapeShellArgs nc.startupArgs;
      neovideArgs = lib.escapeShellArgs l.neovide.args;

      fontsConf = pkgs.makeFontsConf { fontDirectories = nc.guiFonts; };
      neovideConfig = (pkgs.formats.toml { }).generate "neovide-config.toml" l.neovide.settings;

      envExports = lib.concatStringsSep "\n" (
        lib.mapAttrsToList (n: v: "export ${n}=${lib.escapeShellArg v}") l.env
      );

      # neovide may look up `nvim` on PATH, so expose the nixvim one both ways
      guiSetup = lib.concatStringsSep "\n" (
        [
          "export NEOVIM_BIN=${lib.escapeShellArg nvimBin}"
          "export PATH=${nc.build.package}/bin:$PATH"
          "export NEOVIDE_APP_ID=${lib.escapeShellArg wmClass}"
          "export NEOVIDE_WM_CLASS=${lib.escapeShellArg wmClass}"
        ]
        ++ lib.optional (nc.guiFonts != [ ]) "export FONTCONFIG_FILE=${fontsConf}"
        ++ lib.optional (l.neovide.settings != { }) "export NEOVIDE_CONFIG=${neovideConfig}"
      );

      launcher = pkgs.writeShellApplication {
        name = profile;
        text = ''
          export NVIM_APPNAME=${lib.escapeShellArg profile}
          ${envExports}

          mode=${l.defaultMode}
          pre=()
          post=()
          while [ "$#" -gt 0 ]; do
            case "$1" in
              --tui) mode=tui ;;
              --gui) mode=gui ;;
              --) shift; post=("$@"); break ;;
              *) pre+=("$1") ;;
            esac
            shift
          done

          if [ "$mode" = gui ] && [ -z "''${DISPLAY:-}" ] && [ -z "''${WAYLAND_DISPLAY:-}" ]; then
            mode=tui
          fi

          if [ "$mode" = tui ]; then
            exec ${nvimBin} ${nvimArgs} "''${pre[@]}" "''${post[@]}"
          fi

          ${guiSetup}
          exec ${neovideBin} --neovim-bin ${nvimBin} ${neovideArgs} "''${pre[@]}" -- ${nvimArgs} "''${post[@]}"
        '';
      };

      desktopItem = pkgs.makeDesktopItem {
        name = profile;
        desktopName = orProfile d.name;
        inherit (d)
          genericName
          comment
          icon
          categories
          mimeTypes
          keywords
          extraConfig
          ;
        exec = "${launcher}/bin/${profile} %F";
        startupWMClass = wmClass;
        startupNotify = true;
        terminal = false;
      };
    in
    pkgs.symlinkJoin {
      name = profile;
      paths = [ launcher ] ++ lib.optional d.enable desktopItem;
      meta.mainProgram = profile;
    };

  mkNvimPkg =
    { profile, pkgs }:
    pkgs.myPkgs.${profile} or (throw "base.nixvim: no profile '${profile}' in myPkgs");

  # `final` is the overlay fixed-point, so it's safe to use as `pkgs`
  # here even though this overlay is itself part of building that same
  # pkgs set.
  mkMyPkgsOverlay =
    final: prev:
    let
      base = cfg.pureBase.builders.mkBaseFromPkgs { pkgs = final; };
      nixvimConfigs = lib.mapAttrs (profile: c: mkConfig base profile c) cfg.nixvim;
    in
    {
      myPkgs =
        (prev.myPkgs or { })
        // lib.mapAttrs (
          profile: nvimCfg:
          mkPackage {
            inherit profile;
            pkgs = final;
            nc = nvimCfg.config;
          }
        ) nixvimConfigs;
    };

  configurationType = lib.mkOptionType {
    name = "configuration";
    description = "configuration";
    descriptionClass = "noun";
    merge = lib.options.mergeOneOption;
    check = x: x._type or null == "configuration";
  };
in
{
  imports = [
    # Keeps the flake output shape nixvimConfigurations.<system>.<profile>
    (flake-parts-lib.mkTransposedPerSystemModule {
      name = "nixvimConfigurations";
      option = lib.mkOption {
        type = lib.types.lazyAttrsOf configurationType;
        default = { };
        description = ''
          An attribute set of Nixvim configurations.
        '';
      };
      file = ./nixvim.nix;
    })
  ];

  options = {
    # Modules added to every nixvim configuration
    nixvimModules = mkOption {
      type = types.listOf types.raw;
      default = [ ];
    };

    # Attr name is the profile
    nixvim = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            host = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Key in hosts.<name> to use, null when the profile is host-independent";
            };
            extraModules = mkOption {
              type = types.listOf types.raw;
              default = [ ];
            };
          };
        }
      );
      default = { };
    };
  };

  config = {
    builders.mkNvimPkg = mkNvimPkg;
    builders.mkNixvimConfig = mkConfig;

    base.pure.configMeta.nixvim = lib.mapAttrs metaOf cfg.nixvim;

    # Root overlay: shared by every channel, so `pkgs.stable.myPkgs` exists too
    nixpkgs.overlays = [ mkMyPkgsOverlay ];

    perSystem =
      { base, ... }:
      {
        nixvimConfigurations = lib.mapAttrs (profile: c: mkConfig base profile c) cfg.nixvim;
      };
  };
}
