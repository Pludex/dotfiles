{
  lib,
  base,
  config,
  ...
}:
let
  base16Scheme = base.base16Scheme;
  navicEnabled = config.plugins.navic.enable or false;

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
  branchCond = ''
    function()
      local head = vim.b.gitsigns_head or vim.g.gitsigns_head
      if head and head ~= "" then return true end
      local ok, branch = pcall(vim.fn.system, "git rev-parse --abbrev-ref HEAD 2>/dev/null")
      return ok and vim.v.shell_error == 0 and vim.trim(branch) ~= ""
    end
  '';

  winbarItems =
    lib.optional navicEnabled {
      __unkeyed-1 = "navic";
      color_correction = "dynamic";
      navic_opts = null;
    }
    ++ [
      {
        __unkeyed-1.__raw = ''
          function()
            local name = vim.fn.expand("%:t")
            if name == "" then name = "[No Name]" end
            local icon = ""
            local ok_devicons, devicons = pcall(require, "nvim-web-devicons")
            if ok_devicons and name ~= "[No Name]" then
              local ic = devicons.get_icon(name, vim.fn.expand("%:e"), { default = true })
              if ic then icon = ic .. " " end
            end
            local mod = vim.bo.modified and " " or ""
            local ro = vim.bo.readonly and " 󰌾" or ""
            return " " .. icon .. name .. mod .. ro .. " "
          end
        '';
        padding = {
          left = 1;
          right = 1;
        };
        separator = {
          left = "";
          right = "";
        };
        color = {
          bg = "NONE";
        };
      }
    ];
in
{
  opts.showtabline = 2;

  plugins.lualine = {
    enable = true;

    settings = {
      options = {
        theme = "auto";
        icons_enabled = true;
        globalstatus = true;

        component_separators = {
          left = "";
          right = "";
        };
        section_separators = {
          left = "";
          right = "";
        };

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
            "Trouble"
          ];
        };

        refresh = {
          statusline = 250;
          tabline = 250;
          winbar = 500;
        };
      };

      extensions = [
        "quickfix"
        "man"
        "neo-tree"
      ];

      sections = {
        lualine_a = [
          {
            __unkeyed-1 = "mode";
            icon = "";
            padding = {
              left = 1;
              right = 1;
            };
            separator = {
              left = "";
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
                  if type(c) == "number" then
                    return string.format("#%06x", c)
                  elseif type(c) == "string" and c:match("^#%x%x%x%x%x%x$") then
                    return c
                  end
                  return nil
                end
                local hl = function(name)
                  return vim.api.nvim_get_hl(0, { name = name, link = false })
                end

                local b_bg = to_hex(hl("lualine_b_" .. mode).bg) or to_hex(hl("lualine_b_normal").bg)
                local grey = to_hex(hl("Comment").fg) or "#6c7086"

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
            file_status = true;
            newfile_status = true;
            symbols = {
              modified = " ";
              readonly = " 󰌾";
              unnamed = "[No Name]";
              newfile = " 󰎔";
            };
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
            __unkeyed-1 = "diff";
            symbols = {
              added = " ";
              modified = " ";
              removed = " ";
            };
          }
        ];

        lualine_x = [
          {
            __unkeyed-1 = "diagnostics";
            sources = [ "nvim_diagnostic" ];
            symbols = {
              error = " ";
              warn = " ";
              info = " ";
              hint = "󰌵 ";
            };
          }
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
                return "󰑋 @" .. vim.fn.reg_recording()
              end
            '';
            cond.__raw = ''function() return vim.fn.reg_recording() ~= "" end'';
            color = {
              fg = "#f38ba8";
            };
          }

          [
            (mkStatusBadge {
              icon = " ";
              bg = "base0E";
              fg = "base00";
              cond = branchCond;
            })
            {
              __unkeyed-1.__raw = ''
                function()
                  local head = vim.b.gitsigns_head or vim.g.gitsigns_head
                  if not head or head == "" then
                    local ok, branch = pcall(vim.fn.system, "git rev-parse --abbrev-ref HEAD 2>/dev/null")
                    if ok and vim.v.shell_error == 0 then
                      head = vim.trim(branch)
                    end
                  end
                  return head or ""
                end
              '';
              cond.__raw = branchCond;
              padding = 1;
            }
          ]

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
            separator = {
              right = "";
            };
          }
        ];

        lualine_z.__raw = "{}";
      };

      winbar = {
        lualine_c = winbarItems;
        lualine_x = [
          {
            __unkeyed-1 = "filename";
            file_status = true;
            path = 3;
            symbols = {
              modified = " ";
              readonly = " 󰌾";
              unnamed = "[No Name]";
              newfile = " 󰎔";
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

        lualine_c = [
          {
            __unkeyed-1.__raw = ''
              function()
                local tabs = vim.fn.gettabinfo()
                local tabpages = vim.api.nvim_list_tabpages()
                local current_tab = vim.fn.tabpagenr()
                local parts = {}

                local function to_hex(c)
                  if type(c) == "number" and c >= 0 then
                    return string.format("#%06x", c)
                  elseif type(c) == "string" and c:match("^#%x%x%x%x%x%x$") then
                    return c
                  end
                  return nil
                end

                local function hl_bg(name, fallback)
                  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
                  if not ok or not hl then return fallback end
                  return to_hex(hl.bg) or fallback
                end

                local function blend(hex_a, hex_b, t)
                  hex_a = to_hex(hex_a)
                  hex_b = to_hex(hex_b)
                  if not hex_a then return hex_b or "#1e1e2e" end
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

                local function is_editor_buf(bufnr)
                  if not bufnr or bufnr <= 0 or not vim.api.nvim_buf_is_valid(bufnr) then
                    return false
                  end
                  local ft = vim.bo[bufnr].filetype
                  local bt = vim.bo[bufnr].buftype
                  if ft == "neo-tree" or bt == "nofile" or bt == "prompt" then
                    return false
                  end
                  return true
                end

                local function pick_tab_buf(idx, tab, is_active)
                  local wins = tab.windows or {}
                  local cur_win = is_active and vim.api.nvim_get_current_win() or nil
                  local tab_handle = tabpages[idx]
                  local tab_win = (tab_handle and vim.api.nvim_tabpage_is_valid(tab_handle))
                    and vim.api.nvim_tabpage_get_win(tab_handle)
                    or nil

                  local ordered_wins = {}
                  if cur_win and vim.tbl_contains(wins, cur_win) then
                    table.insert(ordered_wins, cur_win)
                  end
                  if tab_win and not vim.tbl_contains(ordered_wins, tab_win) then
                    table.insert(ordered_wins, tab_win)
                  end
                  for _, w in ipairs(wins) do
                    if not vim.tbl_contains(ordered_wins, w) then
                      table.insert(ordered_wins, w)
                    end
                  end

                  for _, w in ipairs(ordered_wins) do
                    if vim.api.nvim_win_is_valid(w) then
                      local cfg = vim.api.nvim_win_get_config(w)
                      if cfg.relative == "" and not vim.w[w].neotree_sidebar then
                        local b = vim.api.nvim_win_get_buf(w)
                        if is_editor_buf(b) then
                          return b
                        end
                      end
                    end
                  end

                  local active_buf = vim.api.nvim_get_current_buf()
                  if is_editor_buf(active_buf) then
                    return active_buf
                  end

                  for _, w in ipairs(ordered_wins) do
                    if vim.api.nvim_win_is_valid(w) then
                      local b = vim.api.nvim_win_get_buf(w)
                      if b > 0 and vim.api.nvim_buf_is_valid(b) then
                        return b
                      end
                    end
                  end

                  return 0
                end

                local base00 = to_hex(${
                  builtins.toJSON (if palette ? base00 then "#${palette.base00}" else null)
                }) or "#11111b"
                local base01 = to_hex(${
                  builtins.toJSON (if palette ? base01 then "#${palette.base01}" else null)
                }) or "#181825"
                local base02 = to_hex(${
                  builtins.toJSON (if palette ? base02 then "#${palette.base02}" else null)
                }) or "#313244"
                local base05 = to_hex(${
                  builtins.toJSON (if palette ? base05 then "#${palette.base05}" else null)
                }) or "#cdd6f4"
                local accent = to_hex(${
                  builtins.toJSON (if palette ? base0D then "#${palette.base0D}" else null)
                })
                  or hl_bg("lualine_a_normal", "#89b4fa")

                local inactive_bg = blend(base00, base01, 0.6)
                local inactive_fg = blend(base05, "#ffffff", 0.35)
                local inactive_edge_fg = blend(inactive_fg, accent, 0.35)

                local active_bg = blend(base02, accent, 0.36)
                local active_fg = accent

                vim.api.nvim_set_hl(0, "MyTabActive", { fg = active_fg, bg = active_bg, bold = true })
                vim.api.nvim_set_hl(0, "MyTabInactive", { fg = inactive_fg, bg = inactive_bg, bold = false })
                vim.api.nvim_set_hl(0, "MyTabEdgeActive", { fg = active_bg, bg = "NONE" })
                vim.api.nvim_set_hl(0, "MyTabEdgeInactive", { fg = inactive_edge_fg, bg = "NONE" })

                for idx, tab in ipairs(tabs) do
                  local is_active = (tab.tabnr == current_tab)
                  local bufnr = pick_tab_buf(idx, tab, is_active)
                  local bufname = (bufnr and bufnr > 0) and vim.api.nvim_buf_get_name(bufnr) or ""
                  local name = bufname ~= "" and vim.fn.fnamemodify(bufname, ":t") or "[No Name]"
                  if name == "" then
                    name = "[No Name]"
                  end

                  if vim.fn.strdisplaywidth(name) > 26 then
                    name = vim.fn.strcharpart(name, 0, 25) .. "…"
                  end

                  local errs = (bufnr and bufnr > 0)
                    and #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.ERROR })
                    or 0
                  local warns = (bufnr and bufnr > 0)
                    and #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.WARN })
                    or 0

                  local diag = ""
                  if errs > 0 then diag = diag .. "  " .. errs end
                  if warns > 0 then diag = diag .. "  " .. warns end

                  local is_mod = (bufnr and bufnr > 0 and vim.bo[bufnr].modified)
                  local state_icon = is_mod and " " or ""
                  local label = (" 󰓩 " .. idx .. " " .. name .. diag .. state_icon .. " "):gsub("%%", "%%%%")

                  local body_hl = is_active and "MyTabActive" or "MyTabInactive"
                  local edge_hl = is_active and "MyTabEdgeActive" or "MyTabEdgeInactive"
                  local left_cap = is_active and "" or ""
                  local right_cap = is_active and "" or ""

                  local click = "%" .. tab.tabnr .. "T"
                  table.insert(
                    parts,
                    click
                      .. "%#" .. edge_hl .. "#" .. left_cap
                      .. "%#" .. body_hl .. "#" .. label
                      .. "%#" .. edge_hl .. "#" .. right_cap
                  )
                end

                if #parts == 0 then
                  return ""
                end

                return table.concat(parts, " 󰇝 ") .. "%T%*"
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
            update_in_insert = false;
            symbols = {
              error = " ";
              warn = " ";
              info = " ";
              hint = "󰌵 ";
            };
          }
        ];
      };
    };
  };

  highlight = {
    TabLineFill.bg = "NONE";
    WinBar.bg = "NONE";
    WinBarNC.bg = "NONE";
  };

  autoCmd = [
    {
      event = [
        "ColorScheme"
        "ModeChanged"
        "InsertLeave"
        "CursorMoved"
        "BufEnter"
        "WinEnter"
        "LspAttach"
      ];
      callback.__raw = ''
        function()
          local function clear_bg(group_name)
            local hl = vim.api.nvim_get_hl(0, { name = group_name, link = false })
            vim.api.nvim_set_hl(0, group_name, {
              fg = hl.fg,
              sp = hl.sp,
              bold = hl.bold,
              italic = hl.italic,
              underline = hl.underline,
              bg = "NONE",
            })
          end

          clear_bg("WinBar")
          clear_bg("WinBarNC")
          clear_bg("TabLineFill")

          for name, _ in pairs(vim.api.nvim_get_hl(0, {})) do
            if type(name) == "string" and (
              name:match("^Navic")
              or name:match("^lualine_c_")
              or name:match("^lualine_x_")
            ) then
              clear_bg(name)
            end
          end

          vim.schedule(function()
            clear_bg("WinBar")
            clear_bg("WinBarNC")
            clear_bg("TabLineFill")
            for name, _ in pairs(vim.api.nvim_get_hl(0, {})) do
              if type(name) == "string" and (
                name:match("^Navic")
                or name:match("^lualine_c_")
                or name:match("^lualine_x_")
              ) then
                clear_bg(name)
              end
            end
          end)
        end
      '';
    }
  ];
}
