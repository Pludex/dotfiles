{
  plugins.treesitter-context = {
    enable = true;
    settings = {
      enable = true;
      multiwindow = false;
      max_lines = 3;
      min_window_height = 20;
      line_numbers = true;
      multiline_threshold = 20;
      trim_scope = "outer";
      mode = "cursor";
      separator = "─";
      zindex = 20;
      patterns = {
        default = [
          "class"
          "function"
          "method"
          "for"
          "while"
          "if"
          "switch"
          "case"
        ];
      };
    };
  };

  maps.n = {
    "[c" = {
      # Jump upward to the enclosing context header respecting count1
      desc = "Jump to context";
      icon = "󰄿 ";
      action = {
        __raw = ''
          function()
            require("treesitter-context").go_to_context(vim.v.count1)
          end
        '';
      };
    };
    "<leader>ut" = {
      # Toggle sticky Treesitter context headers on and off
      desc = "Toggle Treesitter context";
      icon = "󰙅 ";
      action = "<CMD>TSContextToggle<CR>";
    };
  };

  highlight = {
    TreesitterContext = {
      bg = "NONE";
    };
    TreesitterContextLineNumber = {
      fg = "#6c7086";
      bg = "NONE";
    };
    TreesitterContextSeparator = {
      fg = "#6c7086";
      bg = "NONE";
    };
    TreesitterContextBottom = {
      underline = true;
      sp = "#6c7086";
    };
  };
}
