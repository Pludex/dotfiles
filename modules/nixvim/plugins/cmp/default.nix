{ base, lib, ... }:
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
        format = lib.mkForce ''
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
              -- Keep source tag paired with optional labelDetails for crisp scanability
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

  maps.i = {
    "<A-u>" = {
      desc = "Toggle completion menu";
      icon = "󰌌 ";
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<A-u>"
      ];
    };
    "<C-d>" = {
      desc = "Scroll completion docs up";
      icon = "󰁝 ";
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<C-d>"
      ];
    };
    "<C-k>" = {
      desc = "Scroll completion docs down";
      icon = "󰁅 ";
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<C-k>"
      ];
    };
    "<CR>" = {
      desc = "Confirm completion item";
      icon = "󰌒 ";
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<CR>"
      ];
    };
    "<Tab>" = {
      desc = "Next item or snippet jump";
      icon = "󰒭 ";
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<Tab>"
      ];
    };
    "<S-Tab>" = {
      desc = "Previous item or snippet jump back";
      icon = "󰒮 ";
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<S-Tab>"
      ];
    };
    "<Down>" = {
      desc = "Select next item or expand snippet";
      icon = "󰁅 ";
      hidden = true;
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<Down>"
      ];
    };
    "<Up>" = {
      desc = "Select previous item or jump back";
      icon = "󰁝 ";
      hidden = true;
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<Up>"
      ];
    };
  };

  maps.c = {
    "<A-u>" = {
      desc = "Toggle cmdline completion";
      icon = "󰌌 ";
      managedBy = [
        "plugins"
        "cmp"
        "settings"
        "mapping"
        "<A-u>"
      ];
    };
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
