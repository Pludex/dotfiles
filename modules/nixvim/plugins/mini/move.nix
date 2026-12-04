{
  plugins.mini.modules.move = {
    mappings = {
      left = "<C-h>";
      right = "<C-l>";
      down = "<C-j>";
      up = "<C-k>";

      line_left = "<C-h>";
      line_right = "<C-l>";
      line_down = "<C-j>";
      line_up = "<C-k>";
    };

    options = {
      reindent_linewise = true;
    };
  };

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<C-h>";
      desc = "Move left";
      icon = "󰁎 ";
      mode = [
        "n"
        "x"
      ];
    }
    {
      __unkeyed-1 = "<C-j>";
      desc = "Move down";
      icon = "󰁅 ";
      mode = [
        "n"
        "x"
      ];
    }
    {
      __unkeyed-1 = "<C-k>";
      desc = "Move up";
      icon = "󰁝 ";
      mode = [
        "n"
        "x"
      ];
    }
    {
      __unkeyed-1 = "<C-l>";
      desc = "Move right";
      icon = "󰁕 ";
      mode = [
        "n"
        "x"
      ];
    }
  ];
}
