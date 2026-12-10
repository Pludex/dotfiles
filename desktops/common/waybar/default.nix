{
  pkgs,
  lib,
  config,
  host,
  base,
  ...
}:

let
  c = config.lib.stylix.colors;

  kitty = lib.getExe pkgs.kitty;
  btop = lib.getExe pkgs.btop;
  ncdu = lib.getExe pkgs.ncdu;
  nvtop = lib.getExe pkgs.nvtop;
  nmtui = lib.getExe' pkgs.networkmanager "nmtui";

  term = "${kitty} --class waybar-tui -e";
  playerMusic = base.players.music;
  playerIcon = base.players.musicIcon;

  playerctl = lib.getExe pkgs.playerctl;
  jq = lib.getExe pkgs.jq;
  walker = lib.getExe pkgs.walker;

  desktops = {
    mango = {
      workspaces = "mango/workspaces";
      layout = "mango/layout";
      window = "mango/window";
      mode = null;
    };
    hyprland = {
      workspaces = "hyprland/workspaces";
      layout = null;
      window = "hyprland/window";
      mode = "hyprland/submap";
    };
    niri = {
      workspaces = "niri/workspaces";
      layout = null;
      window = "niri/window";
      mode = null;
    };
  };

  wm =
    desktops.${config.desktop}
      or (throw "waybar: unsupported desktop \"${config.desktop}\", expected one of: ${lib.concatStringsSep ", " (lib.attrNames desktops)}");

  inherit (host) gpus;

  gpuScripts = {
    nvidia = pkgs.writeShellScript "waybar-gpu-nvidia" ''
      /run/current-system/sw/bin/nvidia-smi \
        --query-gpu=utilization.gpu --format=csv,noheader,nounits | head -n1 | tr -d ' '
    '';

    amd = pkgs.writeShellScript "waybar-gpu-amd" ''
      for dev in /sys/class/drm/card*/device; do
        if [ "$(cat "$dev/vendor" 2>/dev/null)" = 0x1002 ] && [ -r "$dev/gpu_busy_percent" ]; then
          cat "$dev/gpu_busy_percent"
          exit 0
        fi
      done
      echo 0
    '';

    # Requires CAP_PERFMON wrapper in system config
    intel = pkgs.writeShellScript "waybar-gpu-intel" ''
      top=/run/wrappers/bin/intel_gpu_top
      [ -x "$top" ] || top=${lib.getExe' pkgs.intel-gpu-tools "intel_gpu_top"}
      "$top" -J -s 1000 -n 2 2>/dev/null \
        | ${jq} -rs 'flatten | last | [(.engines // {})[].busy] | (max // 0) | round'
    '';
  };

  gpuTag = name: lib.optionalString (lib.length gpus > 1) "${lib.toUpper name} ";

  gpuModules = lib.listToAttrs (
    map (
      name:
      lib.nameValuePair "custom/gpu-${name}" {
        exec = "${gpuScripts.${name}}";
        interval = 5;
        format = "󰾲  ${gpuTag name}{}%";
        tooltip = false;
        on-click = "${term} ${nvtop}";
      }
    ) gpus
  );

  gpuNames = map (name: "custom/gpu-${name}") gpus;

  mediaScript = pkgs.writeShellScript "waybar-media" ''
    fmt='{{artist}} - {{title}}'

    render() {
      text="No music"
      class="stopped"
      status=$(${playerctl} -p ${playerMusic} status 2>/dev/null)
      if [ -n "$status" ]; then
        class=$(printf '%s' "$status" | ${jq} -Rr 'ascii_downcase')
        text=$(${playerctl} -p ${playerMusic} metadata --format "$fmt" 2>/dev/null)
      fi

      tooltip=$(${playerctl} -l 2>/dev/null | while IFS= read -r p; do
        case $(${playerctl} -p "$p" status 2>/dev/null) in
          Playing) icon="▶" ;;
          Paused) icon="⏸" ;;
          *) icon="⏹" ;;
        esac
        name=''${p%%.instance*}
        info=$(${playerctl} -p "$p" metadata --format "$fmt" 2>/dev/null)
        printf '%s  %s: %s\n' "$icon" "$name" "$info"
      done)
      [ -n "$tooltip" ] || tooltip="No players"

      ${jq} -cn --arg text "$text" --arg tooltip "$tooltip" --arg class "$class" \
        '{text: $text, tooltip: $tooltip, class: $class}'
    }

    render
    while true; do
      ${playerctl} -p ${playerMusic} --follow metadata \
        --format '{{status}}|{{artist}}|{{title}}' 2>/dev/null \
        | while IFS= read -r _; do render; done
      render
      sleep 2
    done
  '';

  mediaPick = pkgs.writeShellScript "waybar-media-pick" ''
    choice=$(${playerctl} -l 2>/dev/null | ${walker} --dmenu) || exit 0
    [ -n "$choice" ] || exit 0
    ${playerctl} -p "$choice" play-pause
  '';

  island = modules: {
    orientation = "horizontal";
    inherit modules;
  };
in
{
  programs.waybar = {
    enable = true;
    package = pkgs.waybar;
    style = ''
      @import url("${./style.css}");
      * { font-family: "${config.stylix.fonts.monospace.name}"; }
    '';
    settings = [
      (
        gpuModules
        // lib.optionalAttrs (wm.mode != null) {
          ${wm.mode} = {
            format = "󰩨  {}";
            max-length = 12;
            always-on = false;
            tooltip = false;
          };
        }
        // {
          layer = "top";
          position = "top";
          height = 38;
          spacing = 6;
          margin-top = 0;
          margin-left = 0;
          margin-right = 0;

          "mango/workspaces" = {
            disable-scroll = false;
            all-outputs = false;
            format = "{icon}";
            format-icons = {
              "1" = "󰈙 ";
              "2" = "󰈙 ";
              "4" = "󰈙 ";
              "8" = "󰈙 ";
              "16" = "󰗔 ";
              default = "";
            };
          };

          "mango/layout" = {
            format = " {symbol} ";
            format-T = " 󰕴 Tile ";
            format-S = "  Scroller ";
            format-M = " 󰊓 Monocle ";
            format-G = " 󰝘 Grid ";
            format-K = "  Deck ";
            format-CT = "  Center Tile ";
            format-RT = "  Right Tile ";
            format-VT = "  Vertical Tile ";
            format-VS = "  Vertical Scroller ";
            format-VG = "  Vertical Grid ";
            format-VK = "  Vertical Deck ";
            format-DW = "  Dwindle ";
            format-F = "  Fair ";
            format-VF = "  Vertical Fair ";
            tooltip = false;
            expand = false;
          };

          ${wm.window} = {
            "format" = "{title}";
            "rewrite" = {
              "^.*Github.*" = "  Github";
              "~/(.*)" = "   [~/$1]";
              "nvim (.*)" = "   [$1]";
              "(.*)fish" = " 󰈺 [~/$1]";
            };
            "icon" = true;
            "max-length" = 45;
            "separate-outputs" = true;
          };

          "clock#2" = {
            format = "󰥔  {:%H:%M}";
            tooltip-format = "{:%A, %d %B %Y}";
          };

          "clock#4" = {
            format = "󰃭  {:%a, %d %b}";
            tooltip-format = "<tt><small>{calendar}</small></tt>";
            calendar = {
              mode = "month";
              mode-mon-col = 3;
              weeks-pos = "right";
              on-scroll = 1;
              format = {
                months = "<span color='#${c.base0E}'><b>{}</b></span>";
                days = "<span color='#${c.base05}'><b>{}</b></span>";
                weeks = "<span color='#${c.base0C}'><b>W{}</b></span>";
                weekdays = "<span color='#${c.base0A}'><b>{}</b></span>";
                today = "<span color='#${c.base08}'><b><u>{}</u></b></span>";
              };
            };
            actions = {
              on-click-right = "mode";
              on-scroll-up = "shift_up";
              on-scroll-down = "shift_down";
            };
          };

          network = {
            format = "󰁝 {bandwidthUpBits}  󰁅 {bandwidthDownBits}";
            tooltip-format = "󰁝 {bandwidthUpBytes}/s  󰁅 {bandwidthDownBytes}/s";
            on-click = "${term} ${nmtui}";
          };

          memory = {
            interval = 5;
            format = "󰍛  {}%";
            on-click = "${term} ${btop}";
          };

          cpu = {
            interval = 5;
            format = "󰻠  {usage}%";
            tooltip = false;
            on-click = "${term} ${btop}";
          };

          disk = {
            interval = 5;
            format = "󰋊  {percentage_used}%";
            path = "/";
            on-click = "${term} ${ncdu} /";
          };

          battery = {
            states = {
              good = 95;
              warning = 30;
              critical = 15;
            };
            format = "{icon}  {capacity}%";
            format-charging = "󰂄  {capacity}%";
            format-plugged = "󰚥  {capacity}%";
            format-icons = [
              "󰂎"
              "󰁼"
              "󰁾"
              "󰂀"
              "󰁹"
            ];
          };

          "custom/media" = {
            exec = "${mediaScript}";
            return-type = "json";
            escape = true;
            on-click = "${playerctl} -p ${playerMusic} play-pause";
            on-click-right = "${mediaPick}";
            max-length = 28;
          };

          "custom/player" = {
            format = "${playerIcon}";
            tooltip = false;
          };

          tray = {
            icon-size = 14;
            show-passive-items = true;
            spacing = 6;
          };

          "group/wm" = island ([ wm.workspaces ] ++ lib.optional (wm.layout != null) wm.layout);
          "group/datetime" = island [
            "clock#2"
            "clock#4"
          ];
          "group/media" = island [
            "custom/player"
            "custom/media"
          ];
          "group/stats" = island (
            [
              "network"
              "cpu"
              "memory"
            ]
            ++ gpuNames
            ++ [
              "disk"
              "battery"
            ]
          );

          # Left: workspaces, date/time, tray, and active submap mode
          modules-left = [
            "group/wm"
            "group/datetime"
            "tray"
          ]
          ++ lib.optional (wm.mode != null) wm.mode;
          # Center: active window title
          modules-center = [
            wm.window
          ];
          # Right: media and system stats
          modules-right = [
            "group/media"
            "group/stats"
          ];
        }
      )
    ];
    systemd.enable = true;
  };

  stylix.targets.waybar = {
    enable = true;
    colors.enable = true;
  };
}
