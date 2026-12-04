{
  plugins.nvim-surround = {
    enable = true;

    lazyLoad.settings.keys = [
      {
        __unkeyed-1 = "ys";
        mode = "n";
        desc = "Add surrounding";
      }
      {
        __unkeyed-1 = "yss";
        mode = "n";
        desc = "Add surrounding to line";
      }
      {
        __unkeyed-1 = "yS";
        mode = "n";
        desc = "Add surrounding on new lines";
      }
      {
        __unkeyed-1 = "ySS";
        mode = "n";
        desc = "Add surrounding to line on new lines";
      }
      {
        __unkeyed-1 = "ds";
        mode = "n";
        desc = "Delete surrounding";
      }
      {
        __unkeyed-1 = "cs";
        mode = "n";
        desc = "Change surrounding";
      }
      {
        __unkeyed-1 = "cS";
        mode = "n";
        desc = "Change surrounding on new lines";
      }
      {
        __unkeyed-1 = "S";
        mode = "x";
        desc = "Add surrounding to selection";
      }
      {
        __unkeyed-1 = "gS";
        mode = "x";
        desc = "Add surrounding to selection on new lines";
      }
    ];

    settings = {
      keymaps = {
        insert = "<C-g>s";
        insert_line = "<C-g>S";
        normal = "ys";
        normal_cur = "yss";
        normal_line = "yS";
        normal_cur_line = "ySS";
        visual = "S";
        visual_line = "gS";
        delete = "ds";
        change = "cs";
        change_line = "cS";
      };

      aliases = {
        a = ">";
        b = ")";
        B = "}";
        r = "]";
        q = [
          "\""
          "'"
          "`"
        ];
        s = [
          "}"
          "]"
          ")"
          ">"
          "\""
          "'"
          "`"
        ];
      };

      highlight = {
        duration = 150;
      };

      move_cursor = "begin";
    };
  };

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "ys";
      group = "Surround add";
      icon = "󰅪 ";
    }
    {
      __unkeyed-1 = "ds";
      group = "Surround delete";
      icon = "󰅪 ";
    }
    {
      __unkeyed-1 = "cs";
      group = "Surround change";
      icon = "󰅪 ";
    }
  ];
}
