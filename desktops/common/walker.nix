{
  config,
  lib,
  base,
  meta,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkMerge
    mkDefault
    concatStringsSep
    attrNames
    ;

  prefixes = {
    calc = "=";
    clipboard = ":";
    runner = "!";
    windows = "$";
    symbols = ".";
  };

  settings = {
    close_when_open = true;
    click_to_close = true;
    force_keyboard_focus = true;
    selection_wrap = true;
    show_initial_entries = true;
    placeholder = "Apps · ${prefixes.calc} calc · ${prefixes.clipboard} clip · ${prefixes.runner} run · ${prefixes.windows} win · ${prefixes.symbols} sym";
    as_window = false;
    terminal = "${lib.getExe base.tools.term}";
    providers = {
      max_results = 10;
      default = [
        "desktopapplications"
      ];
      prefixes = [
        {
          prefix = prefixes.calc;
          provider = "calc";
        }
        {
          prefix = prefixes.clipboard;
          provider = "clipboard";
        }
        {
          prefix = prefixes.runner;
          provider = "runner";
        }
        {
          prefix = prefixes.windows;
          provider = "windows";
        }
        {
          prefix = prefixes.symbols;
          provider = "symbols";
        }
      ];
    };
  };

  cfg = config.stylix.targets.walker;
  themed = config.stylix.enable && cfg.enable;

  colors = config.lib.stylix.colors.withHashtag;
  inherit (config.stylix) fonts opacity;
  fontSize = fonts.sizes.popups;

  inherit (meta) desktop;
  walkerBin = lib.getExe config.services.walker.package;

  desktopBinds = {
    hyprland = {
      programs.hyprland.settings.binds = {
        "Mod+A".dsp.exec_cmd = walkerBin;
      };
    };
    mango = {
      wayland.windowManager.mango.settings = {
        bind = [
          "SUPER,A,spawn,${walkerBin}"
        ];
      };
    };
  };
in
{
  options.stylix.targets.walker.enable = config.lib.stylix.mkEnableTarget "Walker" true;

  config = mkMerge [
    {
      # Stylix sets autoEnable = false globally.
      stylix.targets.walker.enable = mkDefault true;

      services.elephant = {
        enable = true;
        settings = {
          launch_prefix = "${pkgs.writeShellScript "elephant-launch" ''
            app=$(basename "$1" | tr -c 'a-zA-Z0-9._-' '-' | tr -s '-' | sed 's/^-//; s/-$//')
            rand=$(tr -dc 'a-z0-9' < /dev/urandom | head -c 6)
            exec ${pkgs.systemd}/bin/systemd-run --user --slice=app.slice \
              --unit="$app-$rand" --description="$app" -- "$@"
          ''}";
          ignored_providers = [ "icons" ];
        };
      };

      services.walker = {
        enable = true;
        systemd.enable = true;
        inherit settings;
      };

      # The Home Manager module does not restart Walker on config or theme changes.
      systemd.user.services.walker.Unit = {
        PartOf = [ "graphical-session.target" ];
        X-Restart-Triggers = [
          (builtins.hashString "sha256" (
            builtins.toJSON { inherit (config.services.walker) settings theme; }
          ))
        ];
      };

      home.activation.restartElephant = lib.hm.dag.entryAfter [ "installPackages" "reloadSystemd" ] ''
        stateFile="${config.xdg.stateHome}/elephant/desktop-entries.hash"

        newHash=$(
          {
            ${pkgs.findutils}/bin/find -L \
              "${config.xdg.configHome}/elephant" \
              "${config.xdg.dataHome}/applications" \
              "${config.home.profileDirectory}/share/applications" \
              /run/current-system/sw/share/applications \
              -type f \( -name '*.desktop' -o -name '*.toml' \) \
              -exec ${pkgs.coreutils}/bin/sha256sum {} + 2>/dev/null || true
          } | ${pkgs.coreutils}/bin/sort | ${pkgs.coreutils}/bin/sha256sum
        )

        if [[ ! -f "$stateFile" || "$(< "$stateFile")" != "$newHash" ]]; then
          export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
          run ${pkgs.systemd}/bin/systemctl --user try-restart elephant.service || true

          if [[ ! -v DRY_RUN ]]; then
            ${pkgs.coreutils}/bin/mkdir -p "$(${pkgs.coreutils}/bin/dirname "$stateFile")"
            echo "$newHash" > "$stateFile"
          fi
        fi
      '';
    }

    (mkIf themed {
      services.walker.theme = {
        name = "stylix";
        style = ''
          @define-color window_bg_color ${colors.base00};
          @define-color accent_bg_color ${colors.base0D};
          @define-color accent_fg_color ${colors.base00};
          @define-color theme_fg_color ${colors.base05};
          @define-color error_bg_color ${colors.base08};
          @define-color error_fg_color ${colors.base00};
          @define-color success_bg_color ${colors.base0B};
          @define-color warning_bg_color ${colors.base0A};

          * {
            font-family: "${fonts.sansSerif.name}";
            font-size: ${toString fontSize}pt;
            color: ${colors.base05};
          }

          window {
            background: alpha(${colors.base01}, 0.42);
          }

          .box-wrapper {
            background: linear-gradient(
              160deg,
              alpha(${colors.base00}, ${toString opacity.popups}) 0%,
              alpha(${colors.base01}, ${toString opacity.popups}) 100%
            );
            border: 1px solid alpha(${colors.base0D}, 0.45);
            box-shadow:
              0 24px 54px rgba(0, 0, 0, 0.62),
              0 0 0 1px alpha(${colors.base0D}, 0.35),
              0 0 32px alpha(${colors.base0D}, 0.18),
              inset 0 1px 0 alpha(${colors.base07}, 0.16);
            border-radius: 18px;
            padding: 16px;
            margin: 24px;
          }

          .search-container {
            background: alpha(${colors.base01}, 0.88);
            border: 1px solid alpha(${colors.base03}, 0.55);
            border-radius: 12px;
            padding: 8px 14px;
            margin-bottom: 12px;
            box-shadow: inset 0 2px 6px rgba(0, 0, 0, 0.28);
            transition: all 180ms cubic-bezier(0.22, 1, 0.36, 1);
          }

          .search-container:focus-within {
            background: alpha(${colors.base01}, 0.98);
            border-color: ${colors.base0D};
            box-shadow:
              0 0 0 3px alpha(${colors.base0D}, 0.22),
              0 8px 20px alpha(${colors.base0D}, 0.24),
              inset 0 1px 2px rgba(0, 0, 0, 0.22);
          }

          .input {
            background: transparent;
            font-size: ${toString (fontSize + 3)}pt;
            font-weight: 500;
            letter-spacing: 0.2px;
            caret-color: ${colors.base0D};
            color: ${colors.base06};
          }

          .input placeholder {
            color: alpha(${colors.base04}, 0.72);
            font-style: normal;
          }

          .list {
            background: transparent;
            padding-top: 2px;
          }

          .item-box {
            padding: 9px 12px;
            margin: 2px 0;
            border-radius: 11px;
            border: 1px solid transparent;
            border-left: 3px solid transparent;
            transition: all 160ms cubic-bezier(0.22, 1, 0.36, 1);
          }

          child:hover .item-box,
          row:hover .item-box {
            background: alpha(${colors.base02}, 0.52);
            border-color: alpha(${colors.base03}, 0.38);
            border-left-color: alpha(${colors.base0D}, 0.5);
            transform: translateX(2px);
          }

          child:selected .item-box,
          row:selected .item-box {
            background: linear-gradient(
              90deg,
              alpha(${colors.base0D}, 0.26) 0%,
              alpha(${colors.base02}, 0.8) 58%,
              alpha(${colors.base0E}, 0.16) 100%
            );
            border-color: alpha(${colors.base0D}, 0.6);
            border-left-color: ${colors.base0D};
            box-shadow:
              0 6px 16px rgba(0, 0, 0, 0.26),
              inset 0 1px 0 alpha(${colors.base07}, 0.14);
            padding-left: 14px;
            transform: translateX(3px);
          }

          .item-text {
            font-size: ${toString fontSize}pt;
            font-weight: 500;
            color: ${colors.base05};
            transition: color 140ms ease;
          }

          child:selected .item-text,
          row:selected .item-text {
            color: ${colors.base07};
            font-weight: 600;
          }

          .item-subtext {
            font-size: ${toString (fontSize - 2)}pt;
            color: ${colors.base04};
            transition: color 140ms ease;
          }

          child:selected .item-subtext,
          row:selected .item-subtext {
            color: ${colors.base05};
          }

          .item-image {
            -gtk-icon-size: ${toString (fontSize * 3 + 2)}px;
            margin-right: 10px;
            transition: transform 170ms cubic-bezier(0.22, 1, 0.36, 1);
          }

          child:selected .item-image,
          row:selected .item-image {
            transform: scale(1.07);
          }

          .keybind-label,
          .item-quick-activation {
            background: alpha(${colors.base02}, 0.9);
            color: ${colors.base0D};
            border: 1px solid alpha(${colors.base0D}, 0.42);
            border-radius: 6px;
            padding: 2px 7px;
            font-family: "${fonts.monospace.name}";
            font-size: ${toString (fontSize - 2)}pt;
            font-weight: 600;
            transition: all 150ms ease;
          }

          child:selected .keybind-label,
          row:selected .keybind-label,
          child:selected .item-quick-activation,
          row:selected .item-quick-activation {
            background: ${colors.base0D};
            color: ${colors.base00};
            border-color: ${colors.base0D};
          }

          scrollbar {
            background: transparent;
            border: none;
            margin: 0;
            padding: 0;
          }

          scrollbar trough {
            background: transparent;
            border: none;
          }

          scrollbar slider {
            min-width: 5px;
            min-height: 24px;
            border: none;
            margin: 2px;
            background: alpha(${colors.base03}, 0.65);
            border-radius: 999px;
            transition: background 150ms ease;
          }

          scrollbar slider:hover {
            background: ${colors.base0D};
          }
        '';
      };
    })

    (desktopBinds.${desktop}
      or (throw "modules.home.programs.walker: unsupported desktop '${desktop}', expected one of: ${concatStringsSep ", " (attrNames desktopBinds)}")
    )
  ];
}
