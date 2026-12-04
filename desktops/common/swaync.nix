{
  config,
  pkgs,
  lib,
  meta,
  ...
}:
let
  hyprshot = "${pkgs.hyprshot}/bin/hyprshot";
  hyprlock = "${config.programs.hyprlock.package}/bin/hyprlock";
  wlogout = "${config.programs.wlogout.package}/bin/wlogout";
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  nmcli = "${pkgs.networkmanager}/bin/nmcli";
  bluetoothctl = "${pkgs.bluez}/bin/bluetoothctl";
  rfkill = "${pkgs.util-linux}/bin/rfkill";
  swaync-client = "${config.services.swaync.package}/bin/swaync-client";

  c = config.lib.stylix.colors;
  font = config.stylix.fonts.monospace.name;

  inherit (meta) desktop;
in
{
  config = lib.mkMerge [
    {
      # Custom CSS below replaces the stylix-generated one
      stylix.targets.swaync.enable = false;

      services.swaync = {
        enable = true;

        settings = {
          positionX = "right";
          positionY = "bottom";
          layer = "overlay";
          control-center-layer = "top";
          cssPriority = "user";

          control-center-width = 430;
          control-center-height = 770;
          control-center-margin-top = 0;
          control-center-margin-right = 14;
          control-center-margin-bottom = 14;
          control-center-margin-left = 0;

          notification-window-width = 410;
          notification-icon-size = 52;
          notification-body-image-height = 128;
          notification-body-image-width = 210;
          notification-inline-replies = true;

          timeout = 8;
          timeout-low = 5;
          timeout-critical = 0;
          transition-time = 240;
          fit-to-screen = false;
          keyboard-shortcuts = true;
          image-visibility = "when-available";
          hide-on-clear = false;
          hide-on-action = true;
          script-fail-notify = true;

          widgets = [
            "title"
            "dnd"
            "menubar#power"
            "buttons-grid"
            "volume"
            "backlight"
            "mpris"
            "notifications"
          ];

          widget-config = {
            title = {
              text = "Notifications";
              clear-all-button = true;
              button-text = "Clear";
            };

            dnd.text = "Do Not Disturb";

            "menubar#power" = {
              "menu#power" = {
                label = "󰐥  Power";
                position = "right";
                actions = [
                  {
                    label = "󰌾  Lock";
                    command = hyprlock;
                  }
                  {
                    label = "󰤄  Suspend";
                    command = "systemctl suspend";
                  }
                  {
                    label = "󰜉  Reboot";
                    command = "systemctl reboot";
                  }
                  {
                    label = "󰐥  Shutdown";
                    command = "systemctl poweroff";
                  }
                ];
              };
            };

            buttons-grid = {
              buttons-per-row = 3;
              actions = [
                {
                  label = "󰖩";
                  type = "toggle";
                  active = true;
                  command = "sh -c '[[ $SWAYNC_TOGGLE_STATE == true ]] && ${nmcli} radio wifi on || ${nmcli} radio wifi off' ";
                  update-command = ''sh -c '[[ $(${nmcli} radio wifi) == "enabled" ]] && echo true || echo false' '';
                }
                {
                  label = "󰂯";
                  type = "toggle";
                  active = true;
                  command = "sh -c '[[ $SWAYNC_TOGGLE_STATE == true ]] && ${rfkill} unblock bluetooth || ${rfkill} block bluetooth' ";
                  update-command = ''sh -c '${bluetoothctl} show | grep -q "Powered: yes" && echo true || echo false' '';
                }
                {
                  label = "󰍭";
                  type = "toggle";
                  active = false;
                  command = "${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
                  update-command = "sh -c '${wpctl} get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED && echo true || echo false' ";
                }
                {
                  label = "󰹑";
                  command = "sh -c '${swaync-client} -cp; sleep 0.4; ${hyprshot} -m region --clipboard-only' ";
                }
                {
                  label = "󰌾";
                  command = "sh -c '${swaync-client} -cp; ${hyprlock}' ";
                }
                {
                  label = "󰍃";
                  command = "sh -c '${swaync-client} -cp; ${wlogout}' ";
                }
              ];
            };

            volume = {
              label = "󰕾";
              show-per-app = true;
              show-per-app-icon = true;
              show-per-app-label = false;
            };

            backlight = {
              label = "󰃟";
              subsystem = "backlight";
              device = "intel_backlight";
            };

            mpris = {
              image-size = 96;
              image-radius = 12;
            };
          };
        };

        style = ''
          @define-color base00 #${c.base00};
          @define-color base01 #${c.base01};
          @define-color base02 #${c.base02};
          @define-color base03 #${c.base03};
          @define-color base04 #${c.base04};
          @define-color base05 #${c.base05};
          @define-color base08 #${c.base08};
          @define-color base0D #${c.base0D};
          @define-color base0E #${c.base0E};

          * {
            font-family: "${font}";
            font-size: 14px;
          }

          /* Notifications */
          .notification-row {
            outline: none;
            transition: all 180ms cubic-bezier(0.22, 1, 0.36, 1);
          }

          .notification {
            background: linear-gradient(150deg, alpha(@base00, 0.92), alpha(@base01, 0.86));
            border: 1px solid alpha(@base0D, 0.42);
            border-left: 3px solid @base0D;
            border-radius: 16px;
            margin: 6px 12px;
            padding: 2px;
            box-shadow: 0 10px 24px rgba(0, 0, 0, 0.38);
            transition: all 180ms cubic-bezier(0.22, 1, 0.36, 1);
          }

          .notification:hover {
            border-color: alpha(@base0D, 0.85);
            box-shadow:
              0 12px 28px rgba(0, 0, 0, 0.46),
              0 0 14px alpha(@base0D, 0.18);
          }

          .notification.critical {
            border-color: alpha(@base08, 0.85);
            border-left: 3px solid @base08;
            box-shadow: 0 10px 26px alpha(@base08, 0.24);
          }

          .notification-content {
            background: transparent;
            padding: 10px;
          }

          .summary {
            color: @base05;
            font-weight: bold;
          }

          .body {
            color: @base04;
          }

          .time {
            color: @base03;
          }

          .close-button {
            background: alpha(@base01, 0.85);
            color: @base05;
            border-radius: 99px;
            margin: 6px;
            padding: 2px;
            transition: all 150ms ease;
          }

          .close-button:hover {
            background: @base08;
            color: @base00;
          }

          .notification-action > button {
            background: alpha(@base02, 0.85);
            color: @base05;
            border: 1px solid alpha(@base03, 0.25);
            border-radius: 10px;
            margin: 4px;
            transition: all 150ms ease;
          }

          .notification-action > button:hover {
            background: @base0D;
            color: @base00;
          }

          /* Control center */
          .control-center {
            background: linear-gradient(160deg, alpha(@base00, 0.92), alpha(@base01, 0.88));
            border: 1px solid alpha(@base0D, 0.45);
            border-radius: 20px;
            padding: 10px;
            box-shadow:
              0 20px 44px rgba(0, 0, 0, 0.55),
              0 0 22px alpha(@base0D, 0.15);
          }

          .control-center-list {
            background: transparent;
          }

          .widget-title {
            margin: 8px;
            color: @base05;
            font-size: 1.3em;
          }

          .widget-title > button {
            background: alpha(@base01, 0.9);
            color: @base05;
            border: 1px solid alpha(@base03, 0.3);
            border-radius: 11px;
            padding: 4px 14px;
            transition: all 150ms ease;
          }

          .widget-title > button:hover {
            background: @base0D;
            color: @base00;
          }

          .widget-dnd {
            margin: 8px;
            color: @base05;
          }

          .widget-dnd > switch {
            background: alpha(@base01, 0.9);
            border: 1px solid alpha(@base03, 0.35);
            border-radius: 99px;
            transition: all 180ms ease;
          }

          .widget-dnd > switch:checked {
            background: linear-gradient(90deg, @base0D, @base0E);
            border-color: @base0D;
          }

          .widget-dnd > switch slider {
            background: @base05;
            border-radius: 99px;
            transition: all 180ms cubic-bezier(0.22, 1, 0.36, 1);
          }

          .widget-menubar {
            margin: 0 8px;
          }

          .widget-menubar button {
            background: alpha(@base01, 0.9);
            color: @base05;
            border: 1px solid alpha(@base03, 0.3);
            border-radius: 11px;
            padding: 4px 12px;
            transition: all 150ms ease;
          }

          .widget-menubar button:hover {
            background: @base0D;
            color: @base00;
          }

          .widget-buttons-grid {
            background: alpha(@base01, 0.65);
            border: 1px solid alpha(@base03, 0.2);
            border-radius: 16px;
            margin: 8px;
            padding: 8px;
          }

          .widget-buttons-grid > flowbox > flowboxchild > button {
            background: alpha(@base02, 0.78);
            color: @base05;
            border: 1px solid transparent;
            border-radius: 13px;
            margin: 4px;
            min-height: 50px;
            font-size: 18px;
            transition: all 170ms cubic-bezier(0.22, 1, 0.36, 1);
          }

          .widget-buttons-grid > flowbox > flowboxchild > button:hover {
            background: alpha(@base02, 1.0);
            border-color: alpha(@base0D, 0.55);
          }

          .widget-buttons-grid > flowbox > flowboxchild > button:checked {
            background: linear-gradient(135deg, @base0D, @base0E);
            color: @base00;
            box-shadow: 0 4px 14px alpha(@base0D, 0.32);
          }

          .widget-volume,
          .widget-backlight {
            background: alpha(@base01, 0.65);
            border: 1px solid alpha(@base03, 0.2);
            color: @base05;
            border-radius: 16px;
            margin: 8px;
            padding: 10px;
          }

          scale trough {
            background: alpha(@base02, 0.85);
            border-radius: 99px;
            min-height: 6px;
          }

          scale highlight {
            background: linear-gradient(90deg, @base0D, @base0E);
            border-radius: 99px;
          }

          scale slider {
            background: @base05;
            border: 2px solid @base0D;
            border-radius: 99px;
            min-height: 15px;
            min-width: 15px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.4);
            transition: all 150ms cubic-bezier(0.22, 1, 0.36, 1);
          }

          scale slider:hover {
            min-height: 18px;
            min-width: 18px;
          }

          .widget-mpris {
            background: linear-gradient(145deg, alpha(@base01, 0.72), alpha(@base02, 0.55));
            border: 1px solid alpha(@base0D, 0.3);
            border-radius: 16px;
            margin: 8px;
            padding: 10px;
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.28);
          }

          .widget-mpris-title {
            color: @base05;
            font-weight: bold;
          }

          .widget-mpris-subtitle {
            color: @base04;
          }

          .widget-mpris button {
            background: transparent;
            color: @base05;
            border: none;
            border-radius: 10px;
            transition: all 150ms ease;
          }

          .widget-mpris button:hover {
            color: @base0D;
            background: alpha(@base02, 0.65);
          }
        '';
      };
    }

    (
      if (desktop == "hyprland") then
        {
          programs.hyprland.settings = {
            rules.layer = [
              {
                match.namespace = "swaync-control-center";
                blur = true;
                ignore_alpha = 0.3;
              }
              {
                match.namespace = "swaync-notification-window";
                blur = true;
                ignore_alpha = 0.3;
              }
            ];

            binds = {
              "Mod+N".dsp.exec_cmd = "swaync-client -t -sw";
              "Mod+Shift+N".dsp.exec_cmd = "swaync-client -d -sw";
            };
          };
        }
      else if (desktop == "mango") then
        {
          programs.mango.settings.binds = [
            "SUPER,N,spawn,swaync-client -t -sw"
            "SUPER,Shift+N,spawn,swaync-client -d -sw"
          ];
        }
      else
        throw "modules.home.services.swaync: could not determine desktop '${desktop}'"
    )
  ];
}
