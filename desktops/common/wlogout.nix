{
  pkgs,
  config,
  lib,
  meta,
  ...
}:
let
  c = config.lib.stylix.colors;
  font = config.stylix.fonts.monospace.name;
  rgba =
    base: alpha: "rgba(${c."${base}-rgb-r"}, ${c."${base}-rgb-g"}, ${c."${base}-rgb-b"}, ${alpha})";
  icons = "${pkgs.wlogout}/share/wlogout/icons";

  wlogout = "${config.programs.wlogout.package}/bin/wlogout";
  pkill = "${pkgs.procps}/bin/pkill";
  toggle-wlogout = "${pkill} -x wlogout || ${wlogout}";
in
{
  config = lib.mkMerge [
    {
      programs.wlogout = {
        enable = true;

        layout = [
          {
            label = "suspend";
            action = "systemctl suspend";
            text = "Suspend";
            keybind = "u";
          }
          {
            label = "hibernate";
            action = "systemctl hibernate";
            text = "Hibernate";
            keybind = "h";
          }
          {
            label = "reboot";
            action = "systemctl reboot";
            text = "Reboot";
            keybind = "r";
          }
          {
            label = "shutdown";
            action = "systemctl poweroff";
            text = "Shutdown";
            keybind = "s";
          }
        ];

        style = ''
          * {
            background-image: none;
            box-shadow: none;
            font-family: "${font}";
            font-size: 16px;
            font-weight: 600;
          }

          window {
            background-color: ${rgba "base00" "0.68"};
          }

          button {
            color: #${c.base05};
            background-color: ${rgba "base01" "0.65"};
            border: 2px solid ${rgba "base03" "0.45"};
            border-radius: 24px;
            margin: 14px;
            padding: 16px;
            background-repeat: no-repeat;
            background-position: center 38%;
            background-size: 26%;
            text-shadow: 0 1px 4px ${rgba "base00" "0.8"};
            transition: all 0.22s cubic-bezier(0.16, 1, 0.3, 1);
          }

          button:focus,
          button:hover {
            background-color: ${rgba "base02" "0.88"};
            border-color: #${c.base0D};
            color: #${c.base07};
            background-size: 30%;
            margin: 8px;
            box-shadow: 0 8px 24px ${rgba "base00" "0.55"}, inset 0 0 12px ${rgba "base0D" "0.18"};
            outline-style: none;
          }

          /* Semantic accent colors on hover/focus */
          #lock:focus,
          #lock:hover {
            border-color: #${c.base0D};
            box-shadow: 0 8px 24px ${rgba "base00" "0.55"}, inset 0 0 14px ${rgba "base0D" "0.25"};
          }

          #logout:focus,
          #logout:hover {
            border-color: #${c.base0E};
            box-shadow: 0 8px 24px ${rgba "base00" "0.55"}, inset 0 0 14px ${rgba "base0E" "0.25"};
          }

          #suspend:focus,
          #suspend:hover {
            border-color: #${c.base0C};
            box-shadow: 0 8px 24px ${rgba "base00" "0.55"}, inset 0 0 14px ${rgba "base0C" "0.25"};
          }

          #hibernate:focus,
          #hibernate:hover {
            border-color: #${c.base0B};
            box-shadow: 0 8px 24px ${rgba "base00" "0.55"}, inset 0 0 14px ${rgba "base0B" "0.25"};
          }

          #reboot:focus,
          #reboot:hover {
            border-color: #${c.base0A};
            box-shadow: 0 8px 24px ${rgba "base00" "0.55"}, inset 0 0 14px ${rgba "base0A" "0.25"};
          }

          #shutdown:focus,
          #shutdown:hover {
            border-color: #${c.base08};
            box-shadow: 0 8px 24px ${rgba "base00" "0.55"}, inset 0 0 14px ${rgba "base08" "0.25"};
          }

          #lock      { background-image: url("${icons}/lock.png"); }
          #logout    { background-image: url("${icons}/logout.png"); }
          #suspend   { background-image: url("${icons}/suspend.png"); }
          #hibernate { background-image: url("${icons}/hibernate.png"); }
          #reboot    { background-image: url("${icons}/reboot.png"); }
          #shutdown  { background-image: url("${icons}/shutdown.png"); }
        '';
      };
    }

    (lib.mkIf (meta.desktop == "hyprland") {
      programs.hyprland.settings.binds = {
        "XF86PowerOff".dsp.exec_cmd = toggle-wlogout;
        "Mod+Escape".dsp.exec_cmd = toggle-wlogout;
      };

      # Enable Hyprland blur & fade layer rules for wlogout
      # wayland.windowManager.hyprland.settings.layerrule = [
      #   "blur, logout_dialog"
      #   "ignorezero, logout_dialog"
      #   "animation popin 85%, logout_dialog"
      # ];

      # 600 keeps Logout after Lock (mkBefore = 500 in hyprlock.nix) and before the common entries (1000)
      programs.wlogout.layout = lib.mkOrder 600 [
        {
          label = "logout";
          action = "hyprctl dispatch exit";
          text = "Logout";
          keybind = "e";
        }
      ];
    })
  ];
}
