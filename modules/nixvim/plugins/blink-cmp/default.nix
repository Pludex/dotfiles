{ base, ... }:
let
  p = base.base16Scheme.palette;
in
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
                    local lspkind_ok, lspkind = pcall(require, "lspkind")
                    local raw_label = ctx.label or ""
                    local name = vim.fn.fnamemodify(raw_label, ":t")
                    local ext = vim.fn.fnamemodify(name, ":e")

                    local kind_str = ctx.kind_name and tostring(ctx.kind_name):lower() or ""
                    local is_folder = kind_str == "folder" or ctx.kind == 19
                    local is_file = not is_folder and (
                      kind_str == "file"
                      or ctx.kind == 17
                      or (ctx.source_name == "Path" and ext ~= "")
                    )

                    if is_file then
                      local devicons_ok, devicons = pcall(require, "nvim-web-devicons")
                      if devicons_ok then
                        local icon = devicons.get_icon(name, ext, { strict = true })
                        if not icon or icon == "" then
                          icon = devicons.get_icon(name, ext, { default = true })
                        end
                        if icon and icon ~= "" then
                          return icon .. ctx.icon_gap
                        end
                      end
                    elseif is_folder and lspkind_ok then
                      local folder_icon = lspkind.symbolic("Folder", { mode = "symbol" })
                      if folder_icon and folder_icon ~= "" then
                        return folder_icon .. ctx.icon_gap
                      end
                    end

                    -- Fallback to lspkind symbol or default kind_icon for remaining kinds
                    local icon = nil
                    if lspkind_ok then
                      local kind_arg = ctx.kind_name or ctx.kind
                      icon = lspkind.symbolic(kind_arg, { mode = "symbol" })
                    end
                    if not icon or icon == "" then
                      icon = ctx.kind_icon or ""
                    end
                    return icon .. ctx.icon_gap
                  end
                '';
                highlight.__raw = ''
                  function(ctx)
                    local raw_label = ctx.label or ""
                    local name = vim.fn.fnamemodify(raw_label, ":t")
                    local ext = vim.fn.fnamemodify(name, ":e")

                    local kind_str = ctx.kind_name and tostring(ctx.kind_name):lower() or ""
                    local is_folder = kind_str == "folder" or ctx.kind == 19
                    local is_file = not is_folder and (
                      kind_str == "file"
                      or ctx.kind == 17
                      or (ctx.source_name == "Path" and ext ~= "")
                    )

                    if is_file then
                      local devicons_ok, devicons = pcall(require, "nvim-web-devicons")
                      if devicons_ok then
                        local _, hl = devicons.get_icon(name, ext, { strict = true })
                        if not hl or hl == "" then
                          _, hl = devicons.get_icon(name, ext, { default = true })
                        end
                        if hl and hl ~= "" then
                          return hl
                        end
                      end
                    end
                    return ctx.kind_hl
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
    BlinkCmpMenu = {
      bg = "NONE";
      fg = "#${p.base05}";
    };
    BlinkCmpMenuBorder = {
      bg = "NONE";
      fg = "#${p.base03}";
    };
    BlinkCmpMenuSelection = {
      bg = "#${p.base02}";
      bold = true;
    };
    BlinkCmpDoc = {
      bg = "NONE";
      fg = "#${p.base05}";
    };
    BlinkCmpDocBorder = {
      bg = "NONE";
      fg = "#${p.base03}";
    };
    BlinkCmpDocCursorLine = {
      bg = "#${p.base01}";
    };
    BlinkCmpSignatureHelp = {
      bg = "NONE";
      fg = "#${p.base05}";
    };
    BlinkCmpSignatureHelpBorder = {
      bg = "NONE";
      fg = "#${p.base03}";
    };
    BlinkCmpSource = {
      fg = "#${p.base04}";
    };
    BlinkCmpLabel = {
      fg = "#${p.base05}";
    };
    BlinkCmpLabelMatch = {
      fg = "#${p.base0D}";
      bold = true;
    };
    BlinkCmpGhostText = {
      fg = "#${p.base03}";
    };

    # Per-kind highlight groups mapped to Base16 accent slots
    BlinkCmpKindText = {
      fg = "#${p.base05}";
    };
    BlinkCmpKindMethod = {
      fg = "#${p.base0D}";
    };
    BlinkCmpKindFunction = {
      fg = "#${p.base0D}";
    };
    BlinkCmpKindConstructor = {
      fg = "#${p.base0C}";
    };
    BlinkCmpKindField = {
      fg = "#${p.base08}";
    };
    BlinkCmpKindVariable = {
      fg = "#${p.base05}";
    };
    BlinkCmpKindClass = {
      fg = "#${p.base0A}";
    };
    BlinkCmpKindInterface = {
      fg = "#${p.base0A}";
    };
    BlinkCmpKindModule = {
      fg = "#${p.base0E}";
    };
    BlinkCmpKindProperty = {
      fg = "#${p.base08}";
    };
    BlinkCmpKindUnit = {
      fg = "#${p.base09}";
    };
    BlinkCmpKindValue = {
      fg = "#${p.base09}";
    };
    BlinkCmpKindEnum = {
      fg = "#${p.base0A}";
    };
    BlinkCmpKindKeyword = {
      fg = "#${p.base0E}";
    };
    BlinkCmpKindSnippet = {
      fg = "#${p.base0B}";
    };
    BlinkCmpKindColor = {
      fg = "#${p.base0F}";
    };
    BlinkCmpKindFile = {
      fg = "#${p.base05}";
    };
    BlinkCmpKindReference = {
      fg = "#${p.base08}";
    };
    BlinkCmpKindFolder = {
      fg = "#${p.base0D}";
    };
    BlinkCmpKindEnumMember = {
      fg = "#${p.base09}";
    };
    BlinkCmpKindConstant = {
      fg = "#${p.base09}";
    };
    BlinkCmpKindStruct = {
      fg = "#${p.base0A}";
    };
    BlinkCmpKindEvent = {
      fg = "#${p.base0A}";
    };
    BlinkCmpKindOperator = {
      fg = "#${p.base0C}";
    };
    BlinkCmpKindTypeParameter = {
      fg = "#${p.base0A}";
    };
    BlinkCmpKindNamespace = {
      fg = "#${p.base0E}";
    };
    BlinkCmpKindPackage = {
      fg = "#${p.base0E}";
    };
    BlinkCmpKindString = {
      fg = "#${p.base0B}";
    };
    BlinkCmpKindNumber = {
      fg = "#${p.base09}";
    };
    BlinkCmpKindBoolean = {
      fg = "#${p.base09}";
    };
    BlinkCmpKindArray = {
      fg = "#${p.base08}";
    };
    BlinkCmpKindObject = {
      fg = "#${p.base0E}";
    };
    BlinkCmpKindKey = {
      fg = "#${p.base08}";
    };
    BlinkCmpKindNull = {
      fg = "#${p.base08}";
    };
    BlinkCmpKindCopilot = {
      fg = "#${p.base0C}";
    };
    BlinkCmpKindCodeium = {
      fg = "#${p.base0B}";
    };
    BlinkCmpKindTabNine = {
      fg = "#${p.base0E}";
    };
  };
}
