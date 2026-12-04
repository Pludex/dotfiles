{
  plugins.mini.modules.surround = {
    mappings = {
      add = "sa";
      delete = "sd";
      find = "sf";
      find_left = "sF";
      highlight = "sh";
      replace = "sr";
      update_n_lines = "sn";
    };
  };

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "s";
      group = "Surround";
      icon = "󰅪 ";
      mode = [
        "n"
        "x"
      ];
    }
    {
      __unkeyed-1 = "sa";
      desc = "Add surrounding";
      icon = "󰐕 ";
      mode = [
        "n"
        "x"
      ];
    }
    {
      __unkeyed-1 = "sd";
      desc = "Delete surrounding";
      icon = "󰍴 ";
      mode = "n";
    }
    {
      __unkeyed-1 = "sr";
      desc = "Replace surrounding";
      icon = "󰑕 ";
      mode = "n";
    }
    {
      __unkeyed-1 = "sf";
      desc = "Find surrounding right";
      icon = "󰍉 ";
      mode = "n";
    }
    {
      __unkeyed-1 = "sF";
      desc = "Find surrounding left";
      icon = "󰍉 ";
      mode = "n";
    }
    {
      __unkeyed-1 = "sh";
      desc = "Highlight surrounding";
      icon = "󰸱 ";
      mode = "n";
    }
    {
      __unkeyed-1 = "sn";
      desc = "Update n_lines surrounding";
      icon = "󰕌 ";
      mode = "n";
    }
  ];
}
