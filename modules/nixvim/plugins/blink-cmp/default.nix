{
  plugins.blink-cmp = {
    enable = true;
    setupLspCapabilities = true;

    settings = {
      keymap = {
        preset = "none";

        "<A-j>" = [
          "select_next"
          "fallback"
        ];
        "<A-k>" = [
          "select_prev"
          "fallback"
        ];

        "<Down>" = [
          "select_next"
          "fallback"
        ];
        "<Up>" = [
          "select_prev"
          "fallback"
        ];

        "<C-u>" = [
          "scroll_documentation_up"
          "fallback"
        ];
        "<C-d>" = [
          "scroll_documentation_down"
          "fallback"
        ];

        "<C-space>" = [
          "show"
          "show_documentation"
          "hide_documentation"
        ];
        "<C-e>" = [
          "hide"
          "fallback"
        ];
        "<Tab>" = [
          "accept"
          "fallback"
        ];
      };

      appearance = {
        nerd_font_variant = "mono";
        use_nvim_cmp_as_default = true;
      };

      completion = {
        accept.auto_brackets.enabled = true;

        list.selection = {
          preselect = true;
          auto_insert = false;
        };

        trigger = {
          show_on_keyword = true;
          show_on_trigger_character = true;
        };

        documentation = {
          auto_show = true;
          auto_show_delay_ms = 150;
          window = {
            border = "rounded";
            winhighlight = "Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,CursorLine:BlinkCmpDocCursorLine,Search:None";
          };
        };

        ghost_text = {
          enabled = true;
          show_with_menu = true;
        };

        menu = {
          auto_show = true;
          border = "rounded";
          winhighlight = "Normal:BlinkCmpMenu,FloatBorder:BlinkCmpMenuBorder,CursorLine:BlinkCmpMenuSelection,Search:None";

          draw = {
            gap = 2;
            treesitter = [ "lsp" ];
            columns.__raw = ''
              { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind", "source_name", gap = 1 } }
            '';
            components = {
              kind_icon = {
                ellipsis = false;
                text.__raw = ''
                  function(ctx)
                    local icon = ctx.kind_icon
                    if ctx.item.source_name == "Path" then
                      local dev_icon, _ = require("nvim-web-devicons").get_icon(ctx.label)
                      if dev_icon then
                        icon = dev_icon
                      end
                    else
                      icon = require("lspkind").symbolic(ctx.kind, { mode = "symbol" })
                    end
                    return icon .. ctx.icon_gap
                  end
                '';
                highlight.__raw = ''
                  function(ctx)
                    local hl = ctx.kind_hl
                    if ctx.item.source_name == "Path" then
                      local dev_icon, dev_hl = require("nvim-web-devicons").get_icon(ctx.label)
                      if dev_icon then
                        hl = dev_hl
                      end
                    end
                    return hl
                  end
                '';
              };

              source_name = {
                width = {
                  max = 10;
                };
                text.__raw = ''
                  function(ctx)
                    return "[" .. ctx.source_name .. "]"
                  end
                '';
                highlight = "BlinkCmpSource";
              };
            };
          };
        };
      };

      fuzzy = {
        frecency.enabled = true;
        implementation = "prefer_rust_with_warning";
        sorts = [
          "exact"
          "score"
          "sort_text"
        ];
        use_proximity = true;
      };

      snippets = {
        preset = "luasnip";
      };

      sources = {
        default = [
          "lsp"
          "path"
          "snippets"
          "buffer"
        ];

        providers = {
          lsp = {
            enabled = true;
            name = "LSP";
            module = "blink.cmp.sources.lsp";
            score_offset = 90;
          };
          path = {
            enabled = true;
            name = "Path";
            module = "blink.cmp.sources.path";
            score_offset = 3;
            opts.trailing_slash = false;
          };
          snippets = {
            enabled = true;
            name = "Snippets";
            module = "blink.cmp.sources.snippets";
            score_offset = 85;
          };
          buffer = {
            enabled = true;
            name = "Buffer";
            module = "blink.cmp.sources.buffer";
            score_offset = 0;
            min_keyword_length = 3;
          };
        };
      };

      signature = {
        enabled = true;
        window.border = "rounded";
      };
    };
  };

  maps.i = {
    "<A-j>" = {
      desc = "Select next completion item";
      icon = "󰒭 ";
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<A-j>"
      ];
    };
    "<A-k>" = {
      desc = "Select previous completion item";
      icon = "󰒮 ";
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<A-k>"
      ];
    };
    "<Down>" = {
      desc = "Select next completion item";
      icon = "󰒭 ";
      hidden = true;
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<Down>"
      ];
    };
    "<Up>" = {
      desc = "Select previous completion item";
      icon = "󰒮 ";
      hidden = true;
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<Up>"
      ];
    };
    "<C-u>" = {
      desc = "Scroll completion docs up";
      icon = "󰁝 ";
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<C-u>"
      ];
    };
    "<C-d>" = {
      desc = "Scroll completion docs down";
      icon = "󰁅 ";
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<C-d>"
      ];
    };
    "<C-space>" = {
      # Handled directly by blink.cmp keymap table for menu/documentation toggle
      desc = "Toggle completion and docs";
      icon = "󰌌 ";
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<C-space>"
      ];
    };
    "<C-e>" = {
      desc = "Hide completion menu";
      icon = "󰅖 ";
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<C-e>"
      ];
    };
    "<Tab>" = {
      desc = "Accept completion item";
      icon = "󰌒 ";
      managedBy = [
        "plugins"
        "blink-cmp"
        "settings"
        "keymap"
        "<Tab>"
      ];
    };
  };

  highlight = {
    BlinkCmpMenu.bg = "NONE";
    BlinkCmpMenuBorder.bg = "NONE";
    BlinkCmpDoc.bg = "NONE";
    BlinkCmpDocBorder.bg = "NONE";
    BlinkCmpSignatureHelp.bg = "NONE";
    BlinkCmpSignatureHelpBorder.bg = "NONE";
  };
}
