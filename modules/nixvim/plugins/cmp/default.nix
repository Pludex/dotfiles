{
  base,
  config,
  lib,
  ...
}:
let
  cmpEnabled = config.plugins.cmp.enable;
  mkCmpMap =
    modePath: key: desc: icon: extra:
    {
      enable = cmpEnabled;
      action = null;
      inherit desc icon;
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        modePath
        key
      ];
    }
    // extra;
in
{
  plugins.cmp = {
    enable = false;
    autoEnableSources = true;

    lazyLoad.settings = {
      event = [
        "InsertEnter"
        "CmdlineEnter"
      ];
    };

    settings = {
      experimental = {
        ghost_text = true;
      };

      snippet.expand.__raw = ''
        function(args)
          require("luasnip").lsp_expand(args.body)
        end
      '';

      performance = {
        max_view_entries = 30;
        debounce = 40;
        throttle = 20;
        fetching_timeout = 200;
      };

      window = {
        completion = {
          side_padding = 1;
          scrollbar = true;
          col_offset = -3;
          border = base.glyphs.border;
          winhighlight = "FloatBorder:CmpBorder,Normal:CmpPmenu,CursorLine:CmpSel,Search:PmenuSel";
        };

        documentation = {
          max_width = 72;
          max_height = 24;
          border = base.glyphs.border;
          winhighlight = "FloatBorder:CmpDocBorder,Normal:CmpDoc,CursorLine:CmpSel,Search:PmenuSel";
        };
      };

      mapping = {
        "<A-u>".__raw = ''
          cmp.mapping(function()
            if cmp.visible() then
              cmp.abort()
            else
              cmp.complete()
            end
          end, { "i", "c" })
        '';

        "<C-d>".__raw = "cmp.mapping.scroll_docs(-4)";
        "<C-k>".__raw = "cmp.mapping.scroll_docs(4)";

        "<CR>".__raw = "cmp.mapping.confirm({ select = false })";

        "<Tab>".__raw = ''
          cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
            elseif require("luasnip").expand_or_jumpable() then
              require("luasnip").expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" })
        '';

        "<S-Tab>".__raw = ''
          cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
            elseif require("luasnip").jumpable(-1) then
              require("luasnip").jump(-1)
            else
              fallback()
            end
          end, { "i", "s" })
        '';

        "<Down>".__raw = ''
          function(fallback)
            if cmp.visible() then
              cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
            elseif require("luasnip").expand_or_jumpable() then
              vim.fn.feedkeys(vim.api.nvim_replace_termcodes("<Plug>luasnip-expand-or-jump", true, true, true), "")
            else
              fallback()
            end
          end
        '';

        "<Up>".__raw = ''
          function(fallback)
            if cmp.visible() then
              cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
            elseif require("luasnip").jumpable(-1) then
              vim.fn.feedkeys(vim.api.nvim_replace_termcodes("<Plug>luasnip-jump-prev", true, true, true), "")
            else
              fallback()
            end
          end
        '';
      };

      sources = [
        {
          name = "nvim_lsp";
          priority = 1000;
        }
        {
          name = "luasnip";
          priority = 750;
        }
        {
          name = "buffer";
          priority = 500;
        }
        {
          name = "path";
          priority = 250;
        }
      ];

      formatting = {
        fields = [
          "kind"
          "abbr"
          "menu"
        ];
        format = lib.mkForce {
          __raw = ''
            require("lspkind").cmp_format({
              mode = "symbol_text",
              maxwidth = {
                menu = 48,
                abbr = 48,
              },
              ellipsis_char = "…",
              show_labelDetails = true,
              menu = {
                nvim_lsp = "[LSP]",
                luasnip = "[Snip]",
                buffer = "[Buf]",
                path = "[Path]",
              },
              before = function(entry, vim_item)
                local source_tag = ({
                  nvim_lsp = "[LSP]",
                  luasnip = "[Snip]",
                  buffer = "[Buf]",
                  path = "[Path]",
                })[entry.source.name] or ""

                if source_tag ~= "" then
                  if vim_item.menu and vim_item.menu ~= "" then
                    vim_item.menu = source_tag .. " " .. vim_item.menu
                  else
                    vim_item.menu = source_tag
                  end
                end

                return vim_item
              end,
            })
          '';
        };
      };
    };
  };

  maps.i = {
    "<A-u>" = mkCmpMap "mapping" "<A-u>" "Toggle completion menu" "󰌌 " { };
    "<C-d>" = mkCmpMap "mapping" "<C-d>" "Scroll completion docs up" "󰁝 " { };
    "<C-k>" = mkCmpMap "mapping" "<C-k>" "Scroll completion docs down" "󰁅 " { };
    "<CR>" = mkCmpMap "mapping" "<CR>" "Confirm completion item" "󰌒 " { };
    "<Tab>" = mkCmpMap "mapping" "<Tab>" "Next item or snippet jump" "󰒭 " { };
    "<S-Tab>" = mkCmpMap "mapping" "<S-Tab>" "Previous item or snippet jump back" "󰒮 " { };
    "<Down>" = mkCmpMap "mapping" "<Down>" "Select next item or expand snippet" "󰁅 " { hidden = true; };
    "<Up>" = mkCmpMap "mapping" "<Up>" "Select previous item or jump back" "󰁝 " { hidden = true; };
  };

  maps.c = {
    "<A-u>" = mkCmpMap "mapping" "<A-u>" "Toggle cmdline completion" "󰌌 " { };
  };

  highlight = {
    CmpPmenu = {
      bg = "NONE";
    };
    CmpDoc = {
      bg = "NONE";
    };
    CmpBorder = {
      bg = "NONE";
    };
    CmpDocBorder = {
      bg = "NONE";
    };
    CmpSel = {
      link = "Visual";
      bold = true;
    };
  };
}
