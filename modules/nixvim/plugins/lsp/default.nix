{
  plugins.lsp = {
    enable = true;
    inlayHints = true;

    keymaps = {
      silent = true;

      lspBuf = {
        "gd" = {
          action = "definition";
          desc = "Goto definition";
        };
        "gD" = {
          action = "declaration";
          desc = "Goto declaration";
        };
        "gi" = {
          action = "implementation";
          desc = "Goto implementation";
        };
        # Use "gy" instead of "gt" to keep native Vim next-tab motion intact
        "gy" = {
          action = "type_definition";
          desc = "Goto type definition";
        };
        "gr" = {
          action = "references";
          desc = "Goto references";
        };
        "K" = {
          action = "hover";
          desc = "Hover documentation";
        };
        "<F2>" = {
          action = "rename";
          desc = "Rename symbol";
        };
        "<leader>cr" = {
          action = "rename";
          desc = "Rename symbol";
        };
        "<F4>" = {
          action = "code_action";
          desc = "Code action";
        };
        "<leader>ca" = {
          action = "code_action";
          desc = "Code action";
        };
      };

      diagnostic = {
        "[d" = {
          action = "goto_prev";
          desc = "Prev diagnostic";
        };
        "]d" = {
          action = "goto_next";
          desc = "Next diagnostic";
        };
        "gl" = {
          action = "open_float";
          desc = "Line diagnostics";
        };
      };
    };
  };

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>c";
      group = "Code";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>ca";
      desc = "Code action";
      icon = "󰌵 ";
      mode = [
        "n"
        "v"
      ];
    }
    {
      __unkeyed-1 = "<leader>cr";
      desc = "Rename symbol";
      icon = "󰑕 ";
    }
    {
      __unkeyed-1 = "gd";
      desc = "Goto definition";
    }
    {
      __unkeyed-1 = "gD";
      desc = "Goto declaration";
    }
    {
      __unkeyed-1 = "gi";
      desc = "Goto implementation";
    }
    {
      __unkeyed-1 = "gy";
      desc = "Goto type definition";
    }
    {
      __unkeyed-1 = "gr";
      desc = "Goto references";
    }
    {
      __unkeyed-1 = "gl";
      desc = "Line diagnostics";
    }
  ];
}
