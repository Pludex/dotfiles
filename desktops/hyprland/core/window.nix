{
  pkgs,
  config,
  base,
  ...
}:
let
  resizePx = 30;
  colors = config.lib.stylix.colors;

  # Maps UI keys 1-9 to workspace IDs 5-9 and 1-4
  workspaceMap = {
    "1" = "5";
    "2" = "6";
    "3" = "7";
    "4" = "8";
    "5" = "9";
    "6" = "1";
    "7" = "2";
    "8" = "3";
    "9" = "4";
  };

  mkRawFn = body: { __raw = "function() ${body} end"; };

  confirmExpo = mkRawFn ''
    hl.plugin.hyprexpo.kb_confirm()
    hl.dispatch(hl.dsp.submap("reset"))
  '';

  mkResizeBind = x: y: {
    dsp."window.resize" = {
      inherit x y;
      relative = true;
    };
    flags.repeating = true;
  };

  mkWorkspaceBinds =
    prefix: dspKey: argKey: extraMap:
    builtins.listToAttrs (
      map (key: {
        name = "${prefix}${key}";
        value.dsp.${dspKey}.${argKey} = extraMap.${key};
      }) (builtins.attrNames extraMap)
    );

  dirKeys = {
    "H" = "left";
    "J" = "down";
    "K" = "up";
    "L" = "right";
    "Left" = "left";
    "Down" = "down";
    "Up" = "up";
    "Right" = "right";
  };

  expoDirBinds = builtins.mapAttrs (_: dir: {
    dsp = mkRawFn ''hl.plugin.hyprexpo.kb_focus("${dir}")'';
  }) dirKeys;
in
{
  programs.hyprland.plugins = [
    pkgs.hyprlandPlugins.hyprexpo
  ];

  programs.hyprland.settings = {
    binds = {
      "Mod+S".dsp."window.close" = true;

      # Focus window
      "Mod+H".dsp.focus.direction = "l";
      "Mod+J".dsp.focus.direction = "d";
      "Mod+K".dsp.focus.direction = "u";
      "Mod+L".dsp.focus.direction = "r";

      # Move window
      "Mod+Shift+H".dsp."window.move".direction = "l";
      "Mod+Shift+J".dsp."window.move".direction = "d";
      "Mod+Shift+K".dsp."window.move".direction = "u";
      "Mod+Shift+L".dsp."window.move".direction = "r";

      "Mod+mouse:272" = {
        dsp."window.drag" = true;
        flags.mouse = true;
      };
      "Mod+mouse:273" = {
        dsp."window.resize" = true;
        flags.mouse = true;
      };

      "Mod+Q".dsp.focus.workspace = "1";
      "Mod+W".dsp.focus.workspace = "2";
      "Mod+E".dsp.focus.workspace = "3";
      "Mod+R".dsp.focus.workspace = "4";

      "Mod+Shift+Q".dsp."window.move".workspace = "1";
      "Mod+Shift+W".dsp."window.move".workspace = "2";
      "Mod+Shift+E".dsp."window.move".workspace = "3";
      "Mod+Shift+R".dsp."window.move".workspace = "4";

      "Mod+C".dsp.submap = "Resize";
      "Mod+Return" = {
        dsp."window.fullscreen" = {
          mode = "maximized";
          action = "toggle";
        };
      };

      "Mod+Tab".dsp = mkRawFn ''
        hl.plugin.hyprexpo.expo("toggle")
        hl.dispatch(hl.dsp.submap("hyprexpo"))
      '';
    }
    // mkWorkspaceBinds "Mod+" "focus" "workspace" workspaceMap
    // mkWorkspaceBinds "Mod+Shift+" "window.move" "workspace" workspaceMap;

    submaps.Resize.binds = {
      "L" = mkResizeBind resizePx 0;
      "H" = mkResizeBind (-resizePx) 0;
      "K" = mkResizeBind 0 (-resizePx);
      "J" = mkResizeBind 0 resizePx;

      "Right" = mkResizeBind resizePx 0;
      "Left" = mkResizeBind (-resizePx) 0;
      "Up" = mkResizeBind 0 (-resizePx);
      "Down" = mkResizeBind 0 resizePx;

      "Escape".dsp.submap = "reset";
      "Return".dsp.submap = "reset";
    };

    submaps.hyprexpo.binds = expoDirBinds // {
      "Return".dsp = confirmExpo;
      "Escape".dsp = confirmExpo;
      "Mod+Tab".dsp = confirmExpo;
    };

    general = {
      border_size = 5;
      gaps_in = 5;
      gaps_out = {
        top = 3;
        right = 10;
        bottom = 10;
        left = 10;
      };

      col = {
        active_border = {
          colors = [
            "rgba(${colors.base0D}b3)"
            "rgba(${colors.base0E}b3)"
            "rgba(${colors.base0D}b3)"
          ];
          angle = 45;
        };
        inactive_border = "rgba(${colors.base03}66)";
      };
    };

    decoration =
      let
        inherit (base) opacity;
      in
      {
        rounding = 12;
        rounding_power = 3.0;
        active_opacity = opacity.all;
        inactive_opacity = opacity.all-nonfocus;
        fullscreen_opacity = opacity.all;

        dim_inactive = true;
        dim_strength = 0.08;

        shadow = {
          enabled = false;
          range = 30;
          render_power = 3;
          color = {
            colors = [
              "rgba(${colors.base09}cc)"
              "rgba(${colors.base0A}cc)"
              "rgba(${colors.base08}cc)"
              "rgba(${colors.base0E}cc)"
              "rgba(${colors.base0D}cc)"
              "rgba(${colors.base09}cc)"
            ];
            angle = 45;
          };
          color_inactive = "rgba(${colors.base03}66)";
        };

        blur = {
          enabled = true;
          inherit (base.blur)
            brightness
            size
            passes
            noise
            vibrancy
            vibrancy_darkness
            ;

          new_optimizations = true;
          ignore_opacity = true;
          xray = false;
          popups = true;
        };

        wobble.enabled = true;
        motion_blur.enabled = true;
      };

    input.follow_mouse = 2;

    plugins.hyprexpo = {
      columns = 3;
      gaps_in = 5;
      gaps_out = 10;
      bg_col = "rgb(${colors.base00})";
      workspace_method = "center current";
      skip_empty = 0;
      max_workspace = 0;
      cancel_key = "escape";
      show_cursor = 1;
      show_pinned_windows = 0;

      gesture_fingers = 3;
      gesture_direction = "vertical";
      gesture_distance = 200;

      tile_rounding = 8;
      tile_rounding_power = 2.0;
      tile_rounding_focus = -1;
      tile_rounding_current = -1;
      tile_rounding_hover = -1;
      border_width = 2;
      border_color = "";
      border_color_current = "rgb(${colors.base0D})";
      border_color_focus = "rgb(${colors.base0A})";
      border_color_hover = "rgb(${colors.base0C})";

      drag_drop_proxy_color = "rgba(${colors.base0D}26)";
      drag_drop_proxy_active_color = "rgba(${colors.base0D}4D)";
      drag_drop_proxy_border_color = "rgb(${colors.base0D})";
      drag_drop_proxy_border_width = 2;
      drag_drop_proxy_rounding = 8;
      drag_drop_source_border_color = "rgb(${colors.base0A})";
      drag_drop_source_border_width = 2;

      label_enable = 1;
      label_text_mode = "token";
      label_position = "center";
      label_show = "always";
      label_color_default = "rgb(${colors.base05})";
      label_color_hover = "rgb(${colors.base06})";
      label_color_focus = "rgb(${colors.base0A})";
      label_color_current = "rgb(${colors.base0D})";
      label_font_size = 16;
      label_font_family = config.stylix.fonts.sansSerif.name;
      label_bg_enable = 1;
      label_bg_color = "rgba(${colors.base00}88)";
      label_bg_shape = "circle";

      selection_label_enable = 0;
      selection_label_token_map = "a,s,d,f,g,q,w,e,r,t";
      selection_label_position = "top-right";
      selection_label_color = "rgb(${colors.base0A})";

      keynav_enable = 1;
      number_key_mode = "workspace";
      keynav_wrap_h = 1;
      keynav_wrap_v = 1;
      keynav_reading_order = 0;
    };

    rules.win = [
      {
        match.class = "^(Vivaldi-stable|vivaldi-stable|zen|firefox)$";
        opacity = "1.0 1.0";
      }
    ];
  };
}
