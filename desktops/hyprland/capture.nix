{ config, pkgs, ... }:
let
  shotDir = "${config.home.homeDirectory}/Pictures/Screenshots";
  recDir = "${config.home.homeDirectory}/Videos/Recordings";

  notify = "${pkgs.libnotify}/bin/notify-send";
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
  jq = "${pkgs.jq}/bin/jq";
  slurp = "${pkgs.slurp}/bin/slurp";
  wfRecorder = "${pkgs.wf-recorder}/bin/wf-recorder";
  hyprshot = "${pkgs.hyprshot}/bin/hyprshot";
  satty = "${pkgs.satty}/bin/satty";
  wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
  pactl = "${pkgs.pulseaudio}/bin/pactl";
  pkill = "${pkgs.procps}/bin/pkill";

  screenshot = pkgs.writeShellScript "hypr-screenshot" ''
    mode="$1"
    action="$2"
    mkdir -p "${shotDir}"
    file="${shotDir}/$(date +%F_%H-%M-%S).png"

    if [ "$action" = "annotate" ]; then
      ${hyprshot} -m "$mode" --raw | ${satty} \
        --filename - \
        --output-filename "$file" \
        --early-exit \
        --copy-command "${wlCopy}"
    else
      ${hyprshot} -m "$mode" -o "${shotDir}" -f "$(basename "$file")"
      [ -f "$file" ] && ${notify} -i "$file" "Screenshot saved" "$(basename "$file") (copied to clipboard)"
    fi
  '';

  recordToggle = pkgs.writeShellScript "record-toggle" ''
    mode="''${1:-output}"
    with_audio="''${2:-false}"

    if ${pkill} -SIGINT -x wf-recorder; then
      ${notify} -i video-x-generic "Screen recording" "Saved to ${recDir}"
      exit 0
    fi

    mkdir -p "${recDir}"
    file="${recDir}/$(date +%F_%H-%M-%S).mp4"

    audio_args=()
    if [ "$with_audio" = "true" ]; then
      sink="$(${pactl} get-default-sink).monitor"
      audio_args=(--audio="$sink")
    fi

    if [ "$mode" = "region" ]; then
      geom="$(${slurp})" || exit 0
      ${notify} -i media-record "Screen recording (Region)" "Started recording selection"
      exec ${wfRecorder} -g "$geom" "''${audio_args[@]}" -f "$file"
    else
      out="$(${hyprctl} monitors -j | ${jq} -r '.[] | select(.focused) | .name')"
      ${notify} -i media-record "Screen recording ($out)" "Started recording monitor"
      exec ${wfRecorder} -o "$out" "''${audio_args[@]}" -f "$file"
    fi
  '';
in
{
  programs.hyprland.settings = {
    binds."Mod+Shift+S".dsp.submap = "Capture";

    submaps.Capture = {
      binds = {
        "W" = {
          dsp.exec_cmd = "${screenshot} window";
        };
        "O" = {
          dsp.exec_cmd = "${screenshot} output";
        };
        "R" = {
          dsp.exec_cmd = "${screenshot} region";
        };

        "Shift+R" = {
          dsp.exec_cmd = "${screenshot} region annotate";
        };
        "Shift+W" = {
          dsp.exec_cmd = "${screenshot} window annotate";
        };

        "Q" = {
          dsp.exec_cmd = "${recordToggle} output false";
        };
        "Shift+Q" = {
          dsp.exec_cmd = "${recordToggle} region false";
        };
        "Ctrl+Q" = {
          dsp.exec_cmd = "${recordToggle} output true";
        };

        "Escape".dsp.submap = "reset";
      };

      catchall = true;
    };
  };
}
