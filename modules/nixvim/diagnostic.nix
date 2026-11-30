{
  diagnostic = {
    settings = {
      update_in_insert = false;
      severity_sort = true;
      virtual_text = false;
      # Keep core virtual_lines off so lsp-lines.nvim controls virtual line toggle cleanly
      virtual_lines = false;

      float = {
        border = "rounded";
        source = "if_many";
        header = "";
        prefix = " ";
        scope = "line";
      };

      signs = {
        text.__raw = ''
          {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.INFO] = " ",
            [vim.diagnostic.severity.HINT] = "󰌵 ",
          }
        '';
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
      key = "<leader>cd";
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
      __unkeyed-1 = "<leader>u";
      group = "UI / Toggle";
      icon = "󰙅 ";
    }
    {
      __unkeyed-1 = "<leader>ud";
      desc = "Toggle LSP virtual lines";
      icon = "󰙅 ";
    }
    {
      __unkeyed-1 = "<leader>cd";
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
