{
  plugins.nvim-surround = {
    enable = true;

    # Keep lazyLoad keys so lz-n triggers plugin loading on first press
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

  maps.n = {
    "ys" = {
      # Owned by nvim-surround operator mapping in normal mode
      desc = "Add surrounding";
      icon = "󰐕 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "normal"
      ];
    };
    "yss" = {
      # Owned by nvim-surround current-line mapping
      desc = "Add surrounding to line";
      icon = "󰐕 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "normal_cur"
      ];
    };
    "yS" = {
      # Owned by nvim-surround multi-line operator mapping
      desc = "Add surrounding on new lines";
      icon = "󰐕 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "normal_line"
      ];
    };
    "ySS" = {
      # Owned by nvim-surround current-line multi-line mapping
      desc = "Add surrounding to line on new lines";
      icon = "󰐕 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "normal_cur_line"
      ];
    };
    "ds" = {
      # Owned by nvim-surround delete mapping
      desc = "Delete surrounding";
      icon = "󰍴 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "delete"
      ];
    };
    "cs" = {
      # Owned by nvim-surround change mapping
      desc = "Change surrounding";
      icon = "󰑕 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "change"
      ];
    };
    "cS" = {
      # Owned by nvim-surround multi-line change mapping
      desc = "Change surrounding on new lines";
      icon = "󰑕 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "change_line"
      ];
    };
  };

  maps.x = {
    "S" = {
      # Owned by nvim-surround visual selection mapping
      desc = "Add surrounding to selection";
      icon = "󰅪 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "visual"
      ];
    };
    "gS" = {
      # Owned by nvim-surround visual linewise surrounding mapping
      desc = "Add surrounding to selection on new lines";
      icon = "󰅪 ";
      managedBy = [
        "plugins"
        "nvim-surround"
        "settings"
        "keymaps"
        "visual_line"
      ];
    };
  };
}
