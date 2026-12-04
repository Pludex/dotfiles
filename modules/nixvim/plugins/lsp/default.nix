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

  maps.n = {
    "gd" = {
      desc = "Goto definition";
      icon = "󰆦 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "gd"
      ];
    };
    "gD" = {
      desc = "Goto declaration";
      icon = "󰆦 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "gD"
      ];
    };
    "gi" = {
      desc = "Goto implementation";
      icon = "󰡱 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "gi"
      ];
    };
    "gy" = {
      # Tracked alongside native motions so type-definition lookup stays registered
      desc = "Goto type definition";
      icon = "󰜁 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "gy"
      ];
    };
    "gr" = {
      desc = "Goto references";
      icon = "󰈇 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "gr"
      ];
    };
    "K" = {
      desc = "Hover documentation";
      icon = "󰋖 ";
      hidden = true;
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "K"
      ];
    };
    "<F2>" = {
      desc = "Rename symbol";
      icon = "󰑕 ";
      hidden = true;
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "<F2>"
      ];
    };
    "<leader>cr" = {
      desc = "Rename symbol";
      icon = "󰑕 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "<leader>cr"
      ];
    };
    "<F4>" = {
      desc = "Code action";
      icon = "󰌵 ";
      hidden = true;
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "<F4>"
      ];
    };
    "<leader>ca" = {
      desc = "Code action";
      icon = "󰌵 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "lspBuf"
        "<leader>ca"
      ];
    };
    "[d" = {
      desc = "Prev diagnostic";
      icon = "󰒮 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "diagnostic"
        "[d"
      ];
    };
    "]d" = {
      desc = "Next diagnostic";
      icon = "󰒭 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "diagnostic"
        "]d"
      ];
    };
    "gl" = {
      desc = "Line diagnostics";
      icon = "󰍉 ";
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        "diagnostic"
        "gl"
      ];
    };
  };
}
