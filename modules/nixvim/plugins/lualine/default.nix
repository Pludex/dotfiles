{ lib, base, ... }:
let
  base16Scheme = base.base16Scheme;
  mkStatusBadge =
    {
      icon,
      cond ? ''
        function()
          return true
        end
      '',
      bg,
      fg ? null,
      sepBg ? null,
      sepFg ? null,
      theme ? base16Scheme,
      palette ? theme.palette,
      minContrast ? 110,
      padding ? {
        left = 0;
        right = 1;
      },
      separator ? {
        left = "";
        right = "";
      },
      modeColors ? {
        n = "base0D";
        i = "base0B";
        v = "base0E";
        V = "base0E";
        "^V" = "base0E";
        s = "base0C";
        c = "base09";
        R = "base0A";
        t = "base0B";
      },
    }:
    let
      res = s: if s != null && palette ? ${s} then "#${palette.${s}}" else s;
      toLuaStr = s: builtins.toJSON (res s);
      orNil = s: if s == null then "nil" else toLuaStr s;

      modeTable = lib.concatStringsSep ", " (
        lib.mapAttrsToList (k: v: "[${builtins.toJSON k}] = ${toLuaStr v}") modeColors
      );

      hasCustomSep = sepBg != null || sepFg != null;
      leftSep = separator.left or "";
      rightSep = separator.right or "";

      iconIsRaw = builtins.isAttrs icon && icon ? __raw;
      iconFn = if iconIsRaw then icon.__raw else "function() return ${builtins.toJSON icon} end";

      padOf = side: toString (if builtins.isAttrs padding then padding.${side} or 0 else padding);

      id = builtins.substring 0 8 (
        builtins.hashString "sha256" (
          builtins.toJSON {
            inherit
              bg
              fg
              sepBg
              sepFg
              leftSep
              rightSep
              ;
            icon = if iconIsRaw then icon.__raw else icon;
          }
        )
      );

      luaHelpers = ''
        local function to_hex(c)
          if type(c) == "number" then
            return string.format("#%06x", c)
          elseif type(c) == "string" and c:match("^#%x%x%x%x%x%x$") then
            return c
          end
          return nil
        end

        local function resolve_color(spec, fallback)
          if spec == nil then return fallback end
          if spec == "NONE" then return "NONE" end
          local direct = to_hex(spec)
          if direct then return direct end
          if type(spec) ~= "string" or spec == "" then return fallback end
          local group = vim.api.nvim_get_hl(0, { name = spec, link = false })
          return to_hex(group.fg) or to_hex(group.bg) or fallback
        end

        local function hex_to_rgb(hex)
          hex = hex:gsub("#", "")
          if #hex ~= 6 then return nil end
          return tonumber(hex:sub(1, 2), 16),
                 tonumber(hex:sub(3, 4), 16),
                 tonumber(hex:sub(5, 6), 16)
        end

        local function rgb_to_hex(r, g, b)
          local function clamp(v)
            return math.max(0, math.min(255, math.floor(v + 0.5)))
          end
          return string.format("#%02x%02x%02x", clamp(r), clamp(g), clamp(b))
        end

        local function luminance(hex)
          local r, g, b = hex_to_rgb(hex)
          if not r then return 128 end
          return 0.2126 * r + 0.7152 * g + 0.0722 * b
        end

        local function mix(hex, target, t)
          local r1, g1, b1 = hex_to_rgb(hex)
          local r2, g2, b2 = hex_to_rgb(target)
          if not r1 or not r2 then return hex end
          return rgb_to_hex(r1 + (r2 - r1) * t, g1 + (g2 - g1) * t, b1 + (b2 - b1) * t)
        end
      '';
    in
    if !hasCustomSep then
      {
        __unkeyed-1 = if iconIsRaw then icon else { __raw = iconFn; };
        inherit padding separator;
        cond.__raw = cond;
        color.__raw = ''
          function()
            ${luaHelpers}

            local mode_colors = { ${modeTable} }
            local mode = vim.api.nvim_get_mode().mode
            local key = mode == "\22" and "^V" or mode:sub(1, 1)

            local block_bg = resolve_color(${toLuaStr bg}, "#f38ba8")
            local bg_lum = luminance(block_bg)
            local is_dark_bg = bg_lum < 128

            local auto_fg = resolve_color(
              is_dark_bg and ${toLuaStr "base05"} or ${toLuaStr "base00"},
              is_dark_bg and "#ffffff" or "#000000"
            )

            local fg_spec = ${if fg == null then "mode_colors[key]" else toLuaStr fg}
            local mode_driven = ${if fg == null then "mode_colors[key] ~= nil" else "false"}
            local icon_fg = resolve_color(fg_spec, auto_fg)

            if not mode_driven and math.abs(luminance(icon_fg) - bg_lum) < ${toString minContrast} then
              icon_fg = mix(icon_fg, is_dark_bg and "#ffffff" or "#000000", 0.75)
            end

            return { fg = icon_fg, bg = block_bg }
          end
        '';
      }
    else
      {
        __unkeyed-1.__raw = ''
          function()
            ${luaHelpers}

            local block_bg = resolve_color(${toLuaStr bg}, "#89b4fa")
            local block_fg = resolve_color(${
              if fg == null then toLuaStr "base00" else toLuaStr fg
            }, "#11111b")
            local sep_bg = resolve_color(${orNil sepBg}, "NONE")
            local sep_fg = resolve_color(${orNil (if sepFg == null then bg else sepFg)}, block_bg)

            local sep_hl = "StatusBadgeSep_${id}"
            local body_hl = "StatusBadgeBody_${id}"
            vim.api.nvim_set_hl(0, sep_hl, { fg = sep_fg, bg = sep_bg })
            vim.api.nvim_set_hl(0, body_hl, { fg = block_fg, bg = block_bg })

            local pad_l = string.rep(" ", ${padOf "left"})
            local pad_r = string.rep(" ", ${padOf "right"})
            local icon = tostring((${iconFn})()):gsub("%%", "%%%%")

            return "%#" .. sep_hl .. "#" .. ${builtins.toJSON leftSep}
              .. "%#" .. body_hl .. "#" .. pad_l .. icon .. pad_r
              .. "%#" .. sep_hl .. "#" .. ${builtins.toJSON rightSep}
              .. "%*"
          end
        '';
        padding = 0;
        separator = {
          left = "";
          right = "";
        };
        cond.__raw = cond;
        color.__raw = ''
          function()
            return { bg = "NONE" }
          end
        '';
      };

  palette = base16Scheme.palette;
  searchCond = ''
    function()
      if vim.v.hlsearch == 0 then return false end
      local ok, res = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 500 })
      return ok and res.total ~= nil and res.total > 0
    end
  '';
  selectionCond = ''
    function()
      local m = vim.fn.mode()
      return m == "v" or m == "V" or m == "\22"
    end
  '';
  lspCond = ''
    function()
      return vim.o.columns > 100
    end
  '';
in
{
  plugins.lualine = {
    enable = true;

    settings = {
      options = {
        theme = "auto";
        icons_enabled = true;
        globalstatus = true;

        component_separators.__raw = ''{left = "", right = ""}'';
        section_separators.__raw = ''{left = "", right = ""}'';

        disabled_filetypes = {
          statusline = [
            "dashboard"
            "alpha"
            "starter"
          ];
          winbar = [
            "dashboard"
            "alpha"
            "starter"
            "neo-tree"
            "oil"
            "help"
            "qf"
          ];
        };

        refresh = {
          statusline = 500;
          winbar = 1000;
        };
      };

      extensions = [
        "quickfix"
        "man"
      ];

      sections = {
        lualine_a = [
          {
            __unkeyed-1 = "mode";
            icon = "";
            padding = {
              left = 1;
              right = 0;
            };
            separator = {
              right = "";
            };
          }
          {
            __unkeyed-1.__raw = ''function() return "" end'';
            padding = 0;
            separator = {
              right = "";
            };
            color.__raw = ''
              function()
                local map = {
                  n = "normal", i = "insert", v = "visual", V = "visual", ["\22"] = "visual",
                  c = "command", R = "replace", t = "terminal",
                }
                local mode = map[vim.fn.mode()] or "normal"
                local to_hex = function(c)
                  return type(c) == "number" and string.format("#%06x", c) or c
                end
                local hl = function(name)
                  return vim.api.nvim_get_hl(0, { name = name, link = false })
                end

                local b_bg = to_hex(hl("lualine_b_" .. mode).bg) or to_hex(hl("lualine_b_normal").bg)
                local grey = to_hex(hl("Comment").fg) or "#686868"

                return { fg = b_bg, bg = grey }
              end
            '';
          }
        ];

        lualine_b = [
          {
            __unkeyed-1 = "filetype";
            icon_only = true;
            colored = true;
            padding = {
              left = 1;
              right = 0;
            };
            separator = "";
          }

          {
            __unkeyed-1 = "filename";
            path = 0;
            file_status = false;
            newfile_status = false;
            padding = {
              left = 0;
              right = 1;
            };
            separator = {
              right = "";
            };
          }
        ];

        lualine_c = [
          {
            __unkeyed-1 = "branch";
            icon = " ";
            padding = 1;
          }

          {
            __unkeyed-1 = "diff";
            symbols = {
              added = " ";
              removed = " ";
              ignored = " ";
              modified = " ";
              renamed = " ";
              untracked = "󰰧 ";
              conflict = "󰰰 ";
            };
          }
        ];

        lualine_x = [
          {
            __unkeyed-1 = "encoding";
            cond.__raw = ''
              function()
                return vim.bo.fileencoding ~= "" and vim.bo.fileencoding ~= "utf-8"
              end
            '';
          }

          {
            __unkeyed-1 = "fileformat";
            cond.__raw = ''
              function()
                return vim.bo.fileformat ~= "unix"
              end
            '';
          }
        ];

        lualine_y = lib.flatten [
          {
            __unkeyed-1.__raw = ''
              function()
                return "recording @" .. vim.fn.reg_recording()
              end
            '';
            cond.__raw = ''function() return vim.fn.reg_recording() ~= "" end'';
            color = {
              fg = "#f38ba8";
            };
          }

          [
            (mkStatusBadge {
              icon = " ";
              bg = "base0A";
              fg = "base00";
              cond = searchCond;
            })
            {
              __unkeyed-1 = "searchcount";
              cond.__raw = searchCond;
            }
          ]

          [
            (mkStatusBadge {
              icon = "󰩭 ";
              bg = "base0E";
              fg = "base00";
              cond = selectionCond;
            })
            {
              __unkeyed-1 = "selectioncount";
              cond.__raw = selectionCond;
            }
          ]

          [
            (mkStatusBadge {
              icon = " ";
              bg = "base09";
              fg = "base00";
              cond = lspCond;
            })
            {
              __unkeyed-1.__raw = ''
                function()
                  local clients = vim.lsp.get_clients({ bufnr = 0 })
                  if next(clients) == nil then
                    return "No LSP"
                  end
                  local names = {}
                  for _, client in ipairs(clients) do
                    table.insert(names, client.name)
                  end
                  return table.concat(names, ", ")
                end
              '';
              cond.__raw = lspCond;
              padding = 1;
            }
          ]

          (mkStatusBadge {
            icon = "󰉸 ";
            bg = "base0B";
            fg = "base00";
          })

          {
            __unkeyed-1.__raw = ''
              function()
                return vim.fn.line(".") .. ":" .. vim.fn.col(".")
              end
            '';
            padding = {
              left = 1;
              right = 1;
            };
          }
        ];

        lualine_z.__raw = "{}";
      };

      winbar = {
        lualine_c = [
          {
            __unkeyed-1 = "navic";
            color_correction = "dynamic";
            navic_opts = null;
          }
        ];

        lualine_x = [
          {
            __unkeyed-1 = "filename";
            file_status = true;
            path = 1;
            symbols = {
              modified = "●";
              readonly = "󰌾";
              unnamed = "󰡯";
              newfile = "󰎔";
            };
          }
        ];
      };

      tabline = {
        lualine_a = [
          (mkStatusBadge {
            icon = "󰓩 Tabs";
            bg = "base0D";
            fg = "base00";
            sepBg = "NONE";
            sepFg = "base0D";
            padding = 0;
            separator = {
              left = " ";
              right = " ";
            };
          })
        ];

        lualine_b = [
          {
            __unkeyed-1.__raw = ''
              function()
                local tabs = vim.fn.gettabinfo()
                local current_tab = vim.fn.tabpagenr()
                local parts = {}

                local function to_hex(c)
                  if type(c) == "number" then
                    return string.format("#%06x", c)
                  elseif type(c) == "string" and c:match("^#%x%x%x%x%x%x$") then
                    return c
                  end
                  return nil
                end

                local function hl_bg(name, fallback)
                  local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
                  return to_hex(hl.bg) or fallback
                end

                local function hl_fg(name, fallback)
                  local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
                  return to_hex(hl.fg) or fallback
                end

                local function blend(hex_a, hex_b, t)
                  if not hex_a then return hex_b end
                  if not hex_b then return hex_a end
                  local r1 = tonumber(hex_a:sub(2, 3), 16)
                  local g1 = tonumber(hex_a:sub(4, 5), 16)
                  local b1 = tonumber(hex_a:sub(6, 7), 16)
                  local r2 = tonumber(hex_b:sub(2, 3), 16)
                  local g2 = tonumber(hex_b:sub(4, 5), 16)
                  local b2 = tonumber(hex_b:sub(6, 7), 16)
                  local function clamp(v)
                    return math.max(0, math.min(255, math.floor(v + 0.5)))
                  end
                  return string.format(
                    "#%02x%02x%02x",
                    clamp(r1 + (r2 - r1) * t),
                    clamp(g1 + (g2 - g1) * t),
                    clamp(b1 + (b2 - b1) * t)
                  )
                end

                local base01 = ${builtins.toJSON (if palette ? base01 then "#${palette.base01}" else null)}
                local base02 = ${builtins.toJSON (if palette ? base02 then "#${palette.base02}" else null)}
                local base03 = ${builtins.toJSON (if palette ? base03 then "#${palette.base03}" else null)}
                local accent = ${builtins.toJSON (if palette ? base0D then "#${palette.base0D}" else null)}
                  or hl_bg("lualine_a_normal", "#89b4fa")

                local inactive_base = base01 or hl_bg("CursorLine", "#282828")
                local inactive_bg = blend(inactive_base, base03 or "#585858", 0.25)
                local inactive_fg = hl_fg("Normal", "#cdd6f4")

                local active_base = base02 or inactive_bg
                local active_bg = blend(active_base, accent, 0.32)
                local active_fg = accent

                for idx, tab in ipairs(tabs) do
                  local is_active = (tab.tabnr == current_tab)
                  local winid = tab.windows[1]
                  local bufnr = winid and vim.api.nvim_win_get_buf(winid) or 0
                  local bufname = vim.api.nvim_buf_get_name(bufnr)
                  local name = bufname ~= "" and vim.fn.fnamemodify(bufname, ":t") or "[No Name]"

                  if #name > 30 then
                    name = name:sub(1, 29) .. "…"
                  end

                  local errs = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.ERROR })
                  local warns = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.WARN })
                  local diag = ""
                  if errs > 0 then diag = diag .. " 󰅚 " .. errs end
                  if warns > 0 then diag = diag .. " 󰀪 " .. warns end

                  local is_mod = (bufnr > 0 and vim.bo[bufnr].modified)
                  local close_or_mod = is_mod and " ●" or " 󰅖"
                  local label = " " .. idx .. ":" .. name .. diag .. close_or_mod .. " "

                  local bg = is_active and active_bg or inactive_bg
                  local fg = is_active and active_fg or inactive_fg

                  local body_hl = is_active and "MyTabActive" or "MyTabInactive"
                  local edge_hl = is_active and "MyTabEdgeActive" or "MyTabEdgeInactive"

                  vim.api.nvim_set_hl(0, body_hl, { fg = fg, bg = bg, bold = is_active })
                  vim.api.nvim_set_hl(0, edge_hl, { fg = bg, bg = "NONE" })

                  local click = "%" .. tab.tabnr .. "T"
                  table.insert(
                    parts,
                    click
                      .. "%#" .. edge_hl .. "#"
                      .. "%#" .. body_hl .. "#" .. label
                      .. "%#" .. edge_hl .. "#"
                  )
                end

                return table.concat(parts, " ") .. "%T"
              end
            '';
            padding = 0;
            separator = {
              left = "";
              right = "";
            };
          }
        ];

        lualine_x = [
          {
            __unkeyed-1 = "diagnostics";
            sources = [ "nvim_workspace_diagnostic" ];
            update_in_insert = true;
            symbols = {
              error = "󰅚 ";
              warn = "󰀪 ";
              info = "󰋽 ";
              hint = "󰌶 ";
            };
          }
        ];
      };
    };
  };

  extraConfigLua = ''
    for _, group in ipairs({ "StatusLine", "StatusLineNC", "WinBar", "WinBarNC" }) do
      vim.api.nvim_set_hl(0, group, { bg = "NONE" })
    end
  '';
}
