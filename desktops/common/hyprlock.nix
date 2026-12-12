{
  config,
  pkgs,
  lib,
  ...
}:
let
  c = config.lib.stylix.colors;
  font = config.stylix.fonts.monospace.name;
  sansFont = config.stylix.fonts.sansSerif.name;

  rgba = color: alpha: "rgba(${color}${alpha})";

  playerctl = "${pkgs.playerctl}/bin/playerctl";
  curl = "${pkgs.curl}/bin/curl";
  pkill = "${pkgs.procps}/bin/pkill";
  hyprlock = "${config.programs.hyprlock.package}/bin/hyprlock";

  # Close wlogout first, otherwise it stays open behind the lock screen
  lock = "${pkill} -x wlogout; sleep 0.3; ${hyprlock}";

  label =
    extra:
    {
      monitor = "";
      font_family = font;
      halign = "center";
      valign = "center";
    }
    // extra;
in
{
  stylix.targets.hyprlock.enable = false;

  programs.wlogout.layout = lib.mkBefore [
    {
      label = "lock";
      action = lock;
      text = "Lock";
      keybind = "l";
    }
  ];

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
        grace = 0;
        immediate_render = false;
      };

      animations = {
        enabled = true;
        bezier = "smooth, 0.16, 1, 0.3, 1";
        bezier_snap = "snap, 0.34, 1.56, 0.64, 1";
        animation = [
          "fadeIn, 1, 6, smooth"
          "fadeOut, 1, 5, smooth"
          "inputFieldColors, 1, 4, smooth"
          "inputFieldDots, 1, 3, snap"
          "inputFieldWidth, 1, 4, smooth"
        ];
      };

      background = [
        {
          monitor = "";
          path = "screenshot";
          blur_passes = 3;
          blur_size = 6;
          noise = 0.015;
          contrast = 0.92;
          brightness = 0.65;
          vibrancy = 0.25;
          vibrancy_darkness = 0.2;
        }
      ];

      # Subtle glassmorphic card frame behind center elements
      shape = [
        {
          monitor = "";
          size = "460, 420";
          color = rgba c.base00 "40";
          rounding = 28;
          border_size = 1;
          border_color = rgba c.base0D "4d";
          position = "0, 80";
          halign = "center";
          valign = "center";
        }
        # Top-left pill
        {
          monitor = "";
          size = "180, 42";
          color = rgba c.base00 "40";
          rounding = 21;
          border_size = 1;
          border_color = rgba c.base05 "26";
          position = "24, -24";
          halign = "left";
          valign = "top";
        }
        # Top-right pill
        {
          monitor = "";
          size = "160, 42";
          color = rgba c.base00 "40";
          rounding = 21;
          border_size = 1;
          border_color = rgba c.base05 "26";
          position = "-24, -24";
          halign = "right";
          valign = "top";
        }
        # Bottom media pill
        {
          monitor = "";
          size = "440, 40";
          color = rgba c.base00 "40";
          rounding = 20;
          border_size = 1;
          border_color = rgba c.base0B "40";
          position = "0, 52";
          halign = "center";
          valign = "bottom";
        }
      ];

      image = [
        {
          monitor = "";
          path = "${config.home.homeDirectory}/.face";
          size = 112;
          rounding = -1;
          border_size = 3;
          border_color = rgba c.base0D "e6";
          shadow_passes = 2;
          shadow_size = 8;
          shadow_color = rgba c.base00 "99";
          position = "0, 225";
          halign = "center";
          valign = "center";
        }
      ];

      input-field = [
        {
          monitor = "";
          size = "320, 52";
          outline_thickness = 2;
          dots_size = 0.28;
          dots_spacing = 0.35;
          dots_center = true;
          dots_rounding = -1;
          fade_on_empty = false;
          rounding = 16;
          outer_color = rgba c.base0D "99";
          inner_color = rgba c.base01 "66";
          font_color = rgba c.base05 "ff";
          check_color = rgba c.base0B "ff";
          fail_color = rgba c.base08 "ff";
          capslock_color = rgba c.base0A "ff";
          numlock_color = rgba c.base0C "cc";
          bothlock_color = rgba c.base0E "cc";
          font_family = font;
          placeholder_text = "<i>Enter Password...</i>";
          fail_text = "<b>$FAIL</b> <span foreground=\"#${c.base04}\">($ATTEMPTS)</span>";
          position = "0, -60";
          halign = "center";
          valign = "center";
        }
      ];

      label = [
        # Clock
        (label {
          text = "$TIME";
          font_size = 84;
          color = rgba c.base05 "f2";
          shadow_passes = 2;
          shadow_size = 6;
          shadow_color = rgba c.base00 "80";
          position = "0, 125";
        })
        # Date
        (label {
          text = ''cmd[update:60000] date +"%A, %d %B %Y"'';
          font_family = sansFont;
          font_size = 18;
          color = rgba c.base04 "ff";
          position = "0, 55";
        })
        # Greeting + CapsLock indicator
        (label {
          text = ''cmd[update:200] echo "Hey, $USER"'';
          font_family = sansFont;
          font_size = 15;
          color = rgba c.base0D "ff";
          position = "0, 18";
        })
        # Now playing with icon
        (label {
          text = ''cmd[update:1000] status=$(${playerctl} status 2>/dev/null); if [ "$status" = "Playing" ]; then icon="󰎈"; elif [ "$status" = "Paused" ]; then icon="󰏤"; else icon=""; fi; info=$(${playerctl} metadata --format '{{artist}} - {{title}}' 2>/dev/null); [ -n "$info" ] && echo "$icon  $info" || echo "󰝛  Nothing playing"'';
          font_size = 14;
          color = rgba c.base05 "e6";
          position = "0, 62";
          valign = "bottom";
        })
        # Weather
        (label {
          text = "cmd[update:600000] ${curl} -s 'wttr.in/?format=%c+%t' | xargs";
          font_size = 15;
          color = rgba c.base05 "e6";
          position = "42, -35";
          halign = "left";
          valign = "top";
        })
        # Battery with dynamic icon
        (label {
          text = ''cmd[update:15000] cap=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo "100"); status=$(cat /sys/class/power_supply/BAT0/status 2>/dev/null); [ "$status" = "Charging" ] && icon="󰂄" || icon="󰁹"; echo "$icon  $cap%"'';
          font_size = 15;
          color = rgba c.base05 "e6";
          position = "-42, -35";
          halign = "right";
          valign = "top";
        })
        # Uptime
        (label {
          text = ''cmd[update:60000] echo "󰅐  $(uptime -p | sed 's/up //')"'';
          font_size = 13;
          color = rgba c.base04 "ff";
          position = "32, 26";
          halign = "left";
          valign = "bottom";
        })
        # Keyboard layout
        (label {
          text = ''cmd[update:500] echo "󰌌  ${
            config.wayland.windowManager.hyprland.settings.input.kb_layout or "US"
          }"'';
          font_size = 13;
          color = rgba c.base04 "ff";
          position = "-32, 26";
          halign = "right";
          valign = "bottom";
        })
      ];
    };
  };
}
