{
  plugins.navic = {
    enable = true;

    settings = {
      highlight = true;
      separator = "  ";
      depth_limit = 5;
      depth_limit_indicator = "…";
      safe_output = true;
      click = true;

      lsp = {
        auto_attach = true;
        preference = null;
      };

      icons.__raw = ''
        (function()
          local ok, lspkind = pcall(require, "lspkind")
          if not ok or not lspkind.symbol_map then
            return {}
          end

          local navic_icons = {}
          for kind, icon in pairs(lspkind.symbol_map) do
            navic_icons[kind] = vim.trim(icon) .. " "
          end
          return navic_icons
        end)()
      '';
    };
  };

  lsp.onAttach = ''
    if client.server_capabilities.documentSymbolProvider then
      require("nvim-navic").attach(client, bufnr)
    end
  '';

  highlight = {
    NavicSeparator = {
      fg = "#6c7086";
      bg = "NONE";
    };
    NavicText = {
      fg = "#cdd6f4";
      bg = "NONE";
    };
  };
}
