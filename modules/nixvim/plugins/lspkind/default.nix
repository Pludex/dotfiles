{
  plugins.lspkind = {
    enable = true;

    settings = {
      mode = "symbol_text";
      preset = "codicons";
      maxwidth = 50;
      ellipsis_char = "...";

      menu = {
        buffer = "[Buffer]";
        nvim_lsp = "[LSP]";
        luasnip = "[Snippet]";
        nvim_lua = "[Lua]";
        path = "[Path]";
        copilot = "[AI]";
      };

      symbol_map = {
        Text = " ";
        Method = " ";
        Function = "󰊕 ";
        Constructor = " ";
        Field = " ";
        Variable = " ";
        Class = " ";
        Interface = " ";
        Module = " ";
        Property = " ";
        Unit = " ";
        Value = " ";
        Enum = " ";
        Keyword = " ";
        Snippet = " ";
        Color = " ";
        File = " ";
        Reference = " ";
        Folder = " ";
        EnumMember = " ";
        Constant = " ";
        Struct = " ";
        Event = " ";
        Operator = " ";
        TypeParameter = " ";
        Namespace = " ";
        Package = " ";
        String = " ";
        Number = " ";
        Boolean = " ";
        Array = " ";
        Object = " ";
        Key = " ";
        Null = " ";
        Copilot = " ";
        Codeium = " ";
        TabNine = " ";
      };
    };
  };
}
