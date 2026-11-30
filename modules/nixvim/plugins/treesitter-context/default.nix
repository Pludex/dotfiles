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

  keymaps = [
    {
      mode = "n";
      key = "[c";
      action.__raw = ''
        function()
          require("treesitter-context").go_to_context(vim.v.count1)
        end
      '';
      options = {
        desc = "Jump to context";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ut";
      action = "<CMD>TSContextToggle<CR>";
      options = {
        desc = "Toggle Treesitter context";
        silent = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>ut";
      desc = "Toggle Treesitter context";
      icon = "󰙅 ";
    }
  ];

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
