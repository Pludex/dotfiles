{
  plugins.mini = {
    enable = true;

    modules = {
      move = {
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

      comment = {
        mappings = {
          comment = "<leader>/";
          comment_line = "<leader>/";
          comment_visual = "<leader>/";
          textobject = "<leader>/";
        };

        options = {
          ignore_blank_line = true;
        };
      };

      surround = {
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

      ai = {
        n_lines = 500;
        search_method = "cover_or_next";
      };

      splitjoin = {
        mappings = {
          toggle = "gS";
          split = "";
          join = "";
        };
      };

      hipatterns = {
        highlighters = {
          fixme = {
            pattern = "%f[%w]()FIXME()%f[%W]";
            group = "MiniHipatternsFixme";
          };
          hack = {
            pattern = "%f[%w]()HACK()%f[%W]";
            group = "MiniHipatternsHack";
          };
          todo = {
            pattern = "%f[%w]()TODO()%f[%W]";
            group = "MiniHipatternsTodo";
          };
          note = {
            pattern = "%f[%w]()NOTE()%f[%W]";
            group = "MiniHipatternsNote";
          };
          hex_color.__raw = ''
            require("mini.hipatterns").gen_highlighter.hex_color()
          '';
        };
      };
    };
  };

  plugins.which-key.settings.spec = [
    # mini.comment
    {
      __unkeyed-1 = "<leader>/";
      desc = "Toggle comment";
      icon = "󰆈 ";
      mode = [
        "n"
        "x"
        "o"
      ];
    }

    # mini.move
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

    # mini.surround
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

    # mini.splitjoin
    {
      __unkeyed-1 = "gS";
      desc = "Split or join block/args";
      icon = "󰤼 ";
      mode = "n";
    }
  ];
}
