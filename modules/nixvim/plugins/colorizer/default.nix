{
  plugins.colorizer = {
    enable = true;
    lazyLoad.settings = {
      event = [
        "BufReadPost"
        "BufNewFile"
      ];
      cmd = [
        "ColorizerToggle"
        "ColorizerAttachToBuffer"
        "ColorizerReloadAllBuffers"
      ];
    };

    settings = {
      filetypes = [
        "*"
        "!neo-tree"
        "!TelescopePrompt"
        "!snacks_picker_input"
        "!snacks_notif"
        "!noice"
        "!notify"
        "!help"
        "!lazy"
        "!mason"
      ];

      buftypes = [
        "*"
        "!prompt"
        "!nofile"
        "!terminal"
      ];

      user_default_options = {
        RGB = true;
        RGBA = true;
        RRGGBB = true;
        RRGGBBAA = true;
        AARRGGBB = true;
        rgb_fn = true;
        hsl_fn = true;
        oklch_fn = true;
        css = true;
        css_fn = true;
        names = false;
        tailwind = "both";
        tailwind_opts = {
          update_names = true;
        };
        sass = {
          enable = true;
          parsers = [ "css" ];
        };

        mode = "virtualtext";
        virtualtext = "󱓻 ";
        virtualtext_inline = true;
        virtualtext_mode = "foreground";
        always_update = true;
      };
    };
  };

  maps.n = {
    "<leader>uc" = {
      desc = "Toggle Colorizer";
      icon = " ";
      action = "<CMD>ColorizerToggle<CR>";
      opts.silent = true;
    };
    "<leader>uC" = {
      desc = "Reload Colorizer";
      icon = "󰑓 ";
      action = "<CMD>ColorizerReloadAllBuffers<CR>";
      opts.silent = true;
    };
  };
}
