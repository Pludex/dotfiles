{
  plugins.colorizer = {
    enable = true;
    lazyLoad.settings.event = [
      "BufReadPost"
      "BufNewFile"
    ];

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
        AARRGGBB = false;
        rgb_fn = true;
        hsl_fn = true;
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
        virtualtext = "  ";
        virtualtext_inline = true;
        virtualtext_mode = "background";
        always_update = false;
      };
    };
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>uc";
      action = "<CMD>ColorizerToggle<CR>";
      options = {
        desc = "Toggle Colorizer";
        silent = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>u";
      group = "UI / Toggle";
      icon = "󰙵 ";
    }
    {
      __unkeyed-1 = "<leader>uc";
      desc = "Toggle Colorizer";
      icon = " ";
    }
  ];
}
