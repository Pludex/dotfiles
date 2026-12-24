{ inputs, config, ... }:
{
  programs.ghostty = {
    enable = true;

    settings = {
      # Effects & cursor
      custom-shader = [ "${inputs.ghostty-cursor}/boo-cursor.glsl" ];
      custom-shader-animation = "always";
      cursor-style = "bar";
      cursor-style-blink = true;
      cursor-opacity = 0.9;
      background-blur = true;
      unfocused-split-opacity = 0.78;
      unfocused-split-fill = config.lib.stylix.colors.withHashtag.base00;

      # Window & layout
      scrollbar = "never";
      window-padding-x = 8;
      window-padding-y = 8;
      window-padding-balance = true;
      window-decoration = true;
      window-show-tab-bar = "never";
      window-save-state = "always";
      window-inherit-working-directory = true;
      resize-overlay = "never";
      confirm-close-surface = false;

      # Fonts & readability (synced with Stylix)
      font-family = config.stylix.fonts.monospace.name;
      font-size = config.stylix.fonts.sizes.terminal;
      font-thicken = true;
      adjust-cell-height = "12%";

      # Performance, mouse & clipboard DX
      scrollback-limit = 50000000;
      mouse-hide-while-typing = true;
      copy-on-select = "clipboard";
      clipboard-trim-trailing-spaces = true;
      link-url = true;
      focus-follows-mouse = true;

      # Shell integration
      shell-integration-features = "cursor,sudo,title,ssh-env,ssh-terminfo";

      keybind = [
        # Tabs & surfaces
        "alt+shift+a=new_tab"
        "alt+shift+s=close_surface"
        "alt+1=goto_tab:1"
        "alt+2=goto_tab:2"
        "alt+3=goto_tab:3"
        "alt+4=goto_tab:4"
        "alt+5=goto_tab:5"
        "alt+6=goto_tab:6"
        "alt+7=goto_tab:7"
        "alt+8=goto_tab:8"
        "alt+9=goto_tab:9"

        # Splits (navigation & resize)
        "alt+shift+v=new_split:right"
        "alt+shift+h=new_split:down"
        "alt+h=goto_split:left"
        "alt+j=goto_split:down"
        "alt+k=goto_split:up"
        "alt+l=goto_split:right"
        "alt+shift+z=toggle_split_zoom"
        "alt+shift+e=equalize_splits"

        # DX utilities
        "ctrl+l=clear_screen"
        "ctrl+shift+r=reload_config"
        "alt+shift+f=toggle_fullscreen"
        "alt+shift+space=toggle_quick_terminal"
        "ctrl+shift+j=jump_to_prompt:1"
        "ctrl+shift+k=jump_to_prompt:-1"
      ];
    };

    # clearDefaultKeybinds = true;
    installVimSyntax = true;
    # installBatSyntax = true;
    systemd.enable = true;
  };

  stylix.targets.ghostty = {
    enable = true;
    fonts.enable = false;
  };
}
