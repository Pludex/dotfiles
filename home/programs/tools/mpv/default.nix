{ pkgs, ... }:
{
  programs.mpv = {
    enable = true;

    scripts = with pkgs.mpvScripts; [
      uosc
      thumbfast
      mpris
      memo
      autosubsync-mpv
      quality-menu
    ];

    scriptOpts = {
      uosc = {
        timeline_style = "bar";
        timeline_line_width = 3;
        timeline_size = 44;
        timeline_persistency = "";
        progress = "windowed";
        progress_size = 3;
        controls = "menu,gap,subtitles,<has_many_audio>audio,<has_many_video>video,<has_many_edition>editions,<stream>stream-quality,gap,space,speed,space,shuffle,loop-playlist,loop-file,gap,prev,items,next,gap,fullscreen";
        volume = "right";
        volume_size = 42;
        top_bar = "no-border";
        top_bar_controls = "right";
        top_bar_title = "\${media-title}";
        chapter_ranges = "openings:30abf964,endings:30abf964,ads:c54e4e80";
        autohide = true;
        animation_duration = 120;
        opacity = "timeline=0.9,position=1,chapters=0.8,slider=0.9,slider_gauge=1,controls=0.9,speed=0.7,menu=0.95,curtain=0.6,idle_indicator=0.8,audio_indicator=0.5,buffering_indicator=0.7,playlist_position=0.8";
      };

      thumbfast = {
        socket = "/tmp/thumbfast";
        max_height = 220;
        max_width = 220;
        spawn_first = true;
        network = true;
        hwdec = true;
      };
    };

    config = {
      # Core & Video Engine
      vo = "gpu-next";
      gpu-api = "vulkan";
      hwdec = "auto-safe";
      profile = "high-quality";

      # Frame Interpolation (Soap Opera / Smooth Motion effect)
      video-sync = "display-resample";
      interpolation = true;
      tscale = "oversample";

      # High-End Upscaling & Debanding
      scale = "ewa_lanczossharp";
      cscale = "ewa_lanczossharp";
      dscale = "mitchell";
      deband = true;
      deband-iterations = 4;
      deband-threshold = 48;
      deband-range = 16;
      deband-grain = 24;

      # Color & HDR Tone-Mapping
      target-colorspace-hint = true;
      tone-mapping = "bt.2446a";
      hdr-compute-peak = true;

      # UI & Window Aesthetics
      osc = "no";
      osd-bar = "no";
      border = "no";
      keep-open = true;
      autofit-larger = "85%x85%";
      cursor-autohide = 400;
      background-color = "#0d0f14";

      # Clean Minimal OSD Typography
      osd-font = "JetBrainsMono Nerd Font";
      osd-font-size = 24;
      osd-color = "#e0def4";
      osd-border-size = 1.5;
      osd-border-color = "#191724";
      osd-shadow-offset = 1;
      osd-shadow-color = "#80000000";

      # Styled Subtitles
      slang = "vie,vi,eng,en";
      sub-auto = "fuzzy";
      sub-font = "Inter";
      sub-font-size = 42;
      sub-bold = true;
      sub-color = "#ffffff";
      sub-border-size = 2.2;
      sub-border-color = "#cc000000";
      sub-shadow-offset = 1.5;
      sub-shadow-color = "#66000000";
      sub-margin-y = 36;
      blend-subtitles = "video";

      # Audio & Playback
      alang = "jpn,ja,eng,en";
      volume = 80;
      volume-max = 150;
      audio-pitch-correction = true;
      save-position-on-quit = true;

      # Cache for smooth streaming
      cache = true;
      demuxer-max-bytes = "512MiB";
      demuxer-max-back-bytes = "128MiB";
    };

    bindings = {
      # uosc Menu & Overlays
      "MBTN_RIGHT" = "script-binding uosc/menu";
      "tab" = "script-binding uosc/toggle-ui";
      "h" = "script-binding memo-history";
      "S" = "script-binding autosubsync/autosubsync-menu";

      # Shader & Effect Toggles
      "Ctrl+1" =
        "change-list glsl-shaders toggle \"~~/shaders/Anime4K_Restore_CNN_M.glsl:~~/shaders/Anime4K_Upscale_CNN_x2_M.glsl\"; show-text \"Anime4K Medium: Toggled\"";
      "Ctrl+2" = "change-list glsl-shaders clr \"\"; show-text \"Shaders: Cleared\"";
      "d" = "cycle deband; show-text \"Deband: \${deband}\"";
      "i" = "cycle interpolation; show-text \"Motion Interpolation: \${interpolation}\"";
    };
  };
}
