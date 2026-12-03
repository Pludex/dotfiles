{
  inputs,
  config,
  lib,
  base,
  meta,
  ...
}:
let
  settings = {
    close_when_open = true;
    click_to_close = true;
    force_keyboard_focus = true;
    selection_wrap = true;
    show_initial_entries = true;
    placeholder = "Search apps, = calc, : clipboard, ! run, $ windows...";
    as_window = false;
    terminal = "${lib.getExe base.tools.term}";
    providers = {
      max_results = 8;
      default = [
        "desktopapplications"
        "calc"
        "runner"
      ];
    };
    calc.prefix = "=";
    clipboard.prefix = ":";
    runner.prefix = "!";
    windows.prefix = "$";
  };

  inherit (lib)
    mkIf
    mkMerge
    mkDefault
    importTOML
    recursiveUpdate
    optionalAttrs
    ;

  cfg = config.stylix.targets.walker;
  themed = config.stylix.enable && cfg.enable;

  colors = config.lib.stylix.colors.withHashtag;
  inherit (config.stylix) fonts opacity;

  fontSize = fonts.sizes.popups;

  # Upstream defaults, overridden below in a single definition
  upstreamConfig = importTOML "${inputs.walker}/resources/config.toml";

  inherit (meta) desktop;
in
{
  imports = [
    inputs.walker.homeManagerModules.walker
  ];

  options.stylix.targets.walker.enable = config.lib.stylix.mkEnableTarget "Walker" true;

  config = mkMerge [
    {
      # autoEnable = false in stylix, so enable this target explicitly
      stylix.targets.walker.enable = mkDefault true;

      programs.walker = {
        enable = true;
        runAsService = true;

        config = recursiveUpdate upstreamConfig (settings // optionalAttrs themed { theme = "stylix"; });
      };
    }

    (mkIf themed {
      programs.walker.themes.stylix.style = ''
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
          background: transparent;
        }

        .box-wrapper {
          background: linear-gradient(
            145deg,
            alpha(${colors.base00}, ${toString opacity.popups}),
            alpha(${colors.base01}, ${toString opacity.popups})
          );
          border: 2px solid transparent;
          background-clip: padding-box;
          box-shadow:
            0 18px 42px rgba(0, 0, 0, 0.55),
            0 0 0 1px alpha(${colors.base0D}, 0.65),
            0 0 24px alpha(${colors.base0D}, 0.22),
            inset 0 1px 0 alpha(${colors.base07}, 0.12);
          border-radius: 18px;
          padding: 16px;
          margin: 24px;
        }

        .search-container {
          background: alpha(${colors.base01}, 0.85);
          border: 1px solid alpha(${colors.base03}, 0.45);
          border-radius: 12px;
          padding: 6px 12px;
          margin-bottom: 10px;
          box-shadow: inset 0 2px 6px rgba(0, 0, 0, 0.25);
          transition: all 180ms cubic-bezier(0.22, 1, 0.36, 1);
        }

        .search-container:focus-within {
          background: alpha(${colors.base01}, 0.98);
          border-color: ${colors.base0D};
          box-shadow:
            0 0 0 3px alpha(${colors.base0D}, 0.18),
            0 4px 14px alpha(${colors.base0D}, 0.2),
            inset 0 1px 2px rgba(0, 0, 0, 0.2);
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
          color: alpha(${colors.base04}, 0.65);
          font-style: italic;
        }

        .list {
          background: transparent;
          padding-top: 2px;
        }

        .item-box {
          padding: 8px 12px;
          margin: 2px 0;
          border-radius: 11px;
          border: 1px solid transparent;
          transition: all 160ms cubic-bezier(0.22, 1, 0.36, 1);
        }

        child:hover .item-box,
        row:hover .item-box {
          background: alpha(${colors.base02}, 0.45);
          border-color: alpha(${colors.base03}, 0.35);
        }

        child:selected .item-box,
        row:selected .item-box {
          background: linear-gradient(
            90deg,
            alpha(${colors.base0D}, 0.24) 0%,
            alpha(${colors.base02}, 0.72) 55%,
            alpha(${colors.base0E}, 0.16) 100%
          );
          border: 1px solid alpha(${colors.base0D}, 0.55);
          border-left: 4px solid ${colors.base0D};
          box-shadow:
            0 4px 14px rgba(0, 0, 0, 0.22),
            inset 0 1px 0 alpha(${colors.base07}, 0.1);
          padding-left: 15px;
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
        }

        child:selected .item-subtext,
        row:selected .item-subtext {
          color: alpha(${colors.base0D}, 0.9);
        }

        .item-image {
          -gtk-icon-size: ${toString (fontSize * 3 + 4)}px;
          margin-right: 10px;
          transition: transform 180ms cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        child:selected .item-image,
        row:selected .item-image {
          transform: scale(1.08);
        }

        .keybind-label,
        .item-quick-activation {
          background: alpha(${colors.base02}, 0.85);
          color: ${colors.base0D};
          border: 1px solid alpha(${colors.base0D}, 0.4);
          border-radius: 6px;
          padding: 2px 7px;
          font-family: "${fonts.monospace.name}";
          font-size: ${toString (fontSize - 2)}pt;
          font-weight: 600;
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
          min-height: 5px;
          border: none;
          margin: 2px;
          background: alpha(${colors.base03}, 0.6);
          border-radius: 999px;
          transition: background 150ms ease;
        }

        scrollbar slider:hover {
          background: ${colors.base0D};
        }
      '';
    })

    (
      if (desktop == "hyprland") then
        {
          programs.hyprland.settings.binds = {
            "Mod+A".dsp.exec_cmd = "${lib.getExe config.programs.walker.package}";
          };
        }
      else if (desktop == "mango") then
        {
          wayland.windowManager.mango.settings = {
            bind = [
              "SUPER,A,spawn,${lib.getExe config.programs.walker.package}"
            ];
          };
        }
      else
        throw "modules.home.programs.walker: could not determine desktop '${desktop}'"
    )
  ];
}
