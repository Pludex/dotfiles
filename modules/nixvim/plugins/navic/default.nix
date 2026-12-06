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

      icons = {
        File = "󰈙 ";
        Module = " ";
        Namespace = "󰌗 ";
        Package = "󰏗 ";
        Class = "󰌗 ";
        Method = "󰆧 ";
        Property = "󰜢 ";
        Field = "󰜢 ";
        Constructor = " ";
        Enum = " ";
        Interface = " ";
        Function = "󰊕 ";
        Variable = "󰀫 ";
        Constant = "󰏿 ";
        String = "󰉿 ";
        Number = "󰎠 ";
        Boolean = "◩ ";
        Array = "󰅪 ";
        Object = "󰅩 ";
        Key = "󰌋 ";
        Null = "󰟢 ";
        EnumMember = " ";
        Struct = "󰌗 ";
        Event = " ";
        Operator = "󰆕 ";
        TypeParameter = "󰊄 ";
      };
    };
  };

  lsp.onAttach = ''
    if client.server_capabilities.documentSymbolProvider then
      require("nvim-navic").attach(client, bufnr)
    end
  '';

  extraConfigLuaPost = ''
    do
      local ok_navic, navic = pcall(require, "nvim-navic")
      if ok_navic and type(navic.get_data) == "function" then
        local orig_get_data = navic.get_data
        local max_label_width = 24

        -- Fallback icons + short labels when symbol name is empty or quote-only
        local kind_fallbacks = {
          [1] = "󰈙 F",
          [2] = " M",
          [3] = "󰌗 N",
          [4] = "󰏗 P",
          [5] = "󰌗 C",
          [6] = "󰆧 m",
          [7] = "󰜢 p",
          [8] = "󰜢 f",
          [9] = " ctr",
          [10] = " E",
          [11] = " I",
          [12] = "󰊕 fn",
          [13] = "󰀫 v",
          [14] = "󰏿 k",
          [15] = "󰉿 s",
          [16] = "󰎠 #",
          [17] = "◩ b",
          [18] = "󰅪 []",
          [19] = "󰅩 {}",
          [20] = "󰌋 k",
          [21] = "󰟢 nil",
          [22] = " em",
          [23] = "󰌗 S",
          [24] = " ev",
          [25] = "󰆕 op",
          [26] = "󰊄 T",
        }

        local function truncate_display(str, max_w)
          if vim.fn.strdisplaywidth(str) <= max_w then
            return str
          end
          if max_w <= 1 then
            return "…"
          end
          return vim.fn.strcharpart(str, 0, max_w - 1) .. "…"
        end

        local function sanitize_name(name, kind)
          if type(name) ~= "string" then
            return kind_fallbacks[kind] or "󰘓 anon"
          end

          -- Normalize whitespace/newlines (e.g. multiline strings) into a single space
          local single_line = vim.trim(name:gsub("[%c]+", " "))
          local stripped = single_line:gsub("^['\"]+", ""):gsub("['\"]+$", "")
          stripped = vim.trim(stripped)

          if stripped == "" then
            return kind_fallbacks[kind] or "󰘓 anon"
          end

          return truncate_display(single_line, max_label_width)
        end

        local function sanitize_nodes(nodes)
          if type(nodes) ~= "table" then
            return nodes
          end

          for _, node in ipairs(nodes) do
            if type(node) == "table" then
              node.name = sanitize_name(node.name, node.kind)
              if type(node.children) == "table" then
                sanitize_nodes(node.children)
              end
            end
          end
          return nodes
        end

        navic.get_data = function(bufnr)
          local data = orig_get_data(bufnr)
          return sanitize_nodes(data)
        end
      end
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
