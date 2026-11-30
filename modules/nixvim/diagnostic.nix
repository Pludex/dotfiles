{
  diagnostic = {
    settings = {
      update_in_insert = false;
      severity_sort = true;
      virtual_text = false;
      virtual_lines = true;

      float = {
        border = "rounded";
        source = "if_many";
        header = "";
        prefix = " ";
        scope = "line";
      };

      signs = {
        text = {
          "1" = " ";
          "2" = " ";
          "3" = " ";
          "4" = "󰌵 ";
        };
      };
    };
  };

  plugins.lsp-lines = {
    enable = true;
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>ud";
      action.__raw = ''
        function()
          require("lsp_lines").toggle()
        end
      '';
      options = {
        desc = "Toggle LSP virtual lines";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>df";
      action.__raw = ''
        function()
          vim.diagnostic.open_float({ scope = "line" })
        end
      '';
      options = {
        desc = "Line diagnostic float";
        silent = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>ud";
      desc = "Toggle LSP virtual lines";
      icon = "󰙅 ";
    }
    {
      __unkeyed-1 = "<leader>d";
      group = "Delete / Diagnostic";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>df";
      desc = "Line diagnostic float";
      icon = "󰋽 ";
    }
  ];

  highlight = {
    DiagnosticFloatingError.bg = "NONE";
    DiagnosticFloatingWarn.bg = "NONE";
    DiagnosticFloatingInfo.bg = "NONE";
    DiagnosticFloatingHint.bg = "NONE";
    DiagnosticSignError.bg = "NONE";
    DiagnosticSignWarn.bg = "NONE";
    DiagnosticSignInfo.bg = "NONE";
    DiagnosticSignHint.bg = "NONE";
  };
}
