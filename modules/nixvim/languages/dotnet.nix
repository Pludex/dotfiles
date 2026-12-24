{
  modules.nixvim.languages.dotnet =
    { pkgs, lib, ... }:
    let
      slnxSchema = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/microsoft/vs-solutionpersistence/main/src/Microsoft.VisualStudio.SolutionPersistence/Serializer/Xml/Slnx.xsd";
        hash = "sha256-i2YRXgu2Rh5f9D7l1wA4dgapfpLg0TsmrIvZWYJI1No=";
      };

      lemminxCatalog = pkgs.writeText "lemminx-slnx-catalog.xml" ''
        <?xml version="1.0" encoding="UTF-8"?>
        <catalog xmlns="urn:oasis:names:tc:entity:xmlns:xml:catalog">
          <uri name="Slnx.xsd" uri="file://${slnxSchema}" />
        </catalog>
      '';
    in
    {
      plugins.lsp.servers = {
        roslyn_ls = {
          enable = true;
          package = pkgs.roslyn-ls;
        };

        fsautocomplete.enable = true;

        msbuild_project_tools_server = {
          enable = true;
          package = pkgs.myPkgs.msbuild-ls;
          cmd = [
            "${pkgs.coreutils}/bin/env"
            "DOTNET_ROOT=${pkgs.dotnet.sdk}"
            "${lib.getExe pkgs.dotnet.sdk}"
            "${pkgs.myPkgs.msbuild-ls}/lib/msbuild-project-tools-server/MSBuildProjectTools.LanguageServer.Host.dll"
          ];
        };

        lemminx = {
          enable = true;
          settings.xml = {
            catalogs = [ "${lemminxCatalog}" ];
            fileAssociations = [
              {
                pattern = "**/*.slnx";
                systemId = "${slnxSchema}";
              }
            ];
          };
        };
      };

      plugins.conform-nvim.settings.formatters_by_ft = {
        cs = [ "csharpier" ];
        fsharp = [ "fantomas" ];
        msbuild = [ "xmllint" ];
        slnx = [ "xmllint" ];
      };

      plugins.treesitter.settings.ensure_installed = [
        "c_sharp"
        "fsharp"
        "xml"
      ];

      plugins.luasnip = {
        enable = true;
        settings.update_events = [
          "TextChanged"
          "TextChangedI"
          "TextChangedP"
        ];
      };

      plugins.blink-cmp.settings.sources.providers.lsp.transform_items.__raw = ''
        function(_, items)
          local snip = require("luasnip").get_active_snip()
          if not (snip and snip.trigger == "dotnet_xml_tag") then
            return items
          end

          for _, item in ipairs(items) do
            local edit = item.textEdit
            local range = edit and (edit.range or edit.insert)
            if item.client_name == "msbuild_project_tools_server" and range then
              local line = vim.api.nvim_buf_get_lines(0, range["end"].line, range["end"].line + 1, false)[1] or ""
              local extra = line:sub(range["end"].character + 1):match("^>?</[^<>]*>")
              if extra then
                range["end"].character = range["end"].character + #extra
              end
            end
          end

          return items
        end
      '';

      filetype = {
        extension = {
          props = "msbuild";
          tasks = "msbuild";
          targets = "msbuild";
          slnx = "slnx";
        };

        pattern = {
          ".*\\..*proj" = "msbuild";
        };
      };

      extraConfigLua = ''
        vim.treesitter.language.register("xml", { "msbuild", "slnx" })

        do
          local ls = require("luasnip")
          local s, i, f, t = ls.snippet, ls.insert_node, ls.function_node, ls.text_node
          local name_pat = "[%w:%-_%.]+"
          local dotnet_xml = { "msbuild", "slnx" }
          local snapshots = {}
          local last_line = {}

          local tag = s("dotnet_xml_tag", {
            t("<"),
            i(1),
            t(">"),
            i(0),
            t("</"),
            f(function(args)
              return args[1][1]:match("^[^%s>/]*")
            end, { 1 }),
            t(">"),
          })

          local function feed(keys)
            vim.api.nvim_feedkeys(vim.keycode(keys), "n", false)
          end

          local function cursor()
            local row, col = unpack(vim.api.nvim_win_get_cursor(0))
            local line = vim.api.nvim_get_current_line()
            return row, col, line:sub(1, col), line:sub(col + 1)
          end

          local function in_tag_snippet()
            local snip = ls.get_active_snip()
            return snip ~= nil and snip.trigger == "dotnet_xml_tag"
          end

          local function in_tag_name_node()
            if not in_tag_snippet() then
              return false
            end
            local ok, node = pcall(function()
              return ls.session.current_nodes[vim.api.nvim_get_current_buf()]
            end)
            return ok and node ~= nil and node.pos == 1
          end

          local function in_literal_node()
            local ok, node = pcall(vim.treesitter.get_node)
            if not ok or not node then
              return false
            end
            local kind = node:type():lower()
            return kind:find("comment") ~= nil
              or kind:find("attvalue") ~= nil
              or kind:find("attribute_value") ~= nil
              or kind:find("cdata") ~= nil
          end

          local function parent_name(row, col)
            local text = table.concat(vim.api.nvim_buf_get_text(0, 0, 0, row, col, {}), "\n")
            text = text:gsub("<!%-%-.-%-%->", ""):gsub("<!%[CDATA%[.-%]%]>", "")
            local stack = {}
            for closing, name, self_closing in text:gmatch("<(/?)(" .. name_pat .. ")[^<>]-(/?)>") do
              if closing == "/" then
                for k = #stack, 1, -1 do
                  if stack[k] == name then
                    for _ = #stack, k, -1 do
                      table.remove(stack)
                    end
                    break
                  end
                end
              elseif self_closing ~= "/" then
                table.insert(stack, name)
              end
            end
            return stack[#stack]
          end

          local function open_tag()
            local _, _, _, after = cursor()
            if after:match("^[%w_]") or in_literal_node() then
              return feed("<")
            end
            ls.snip_expand(tag)
          end

          local function close_bracket()
            local _, _, _, after = cursor()
            if in_tag_snippet() and after:sub(1, 1) == ">" and ls.locally_jumpable(1) then
              return ls.jump(1)
            end
            feed(">")
          end

          local function slash()
            local row, col, before, after = cursor()
            local rest = after:match("^></[^<>]*>(.*)$")
            if not (in_tag_snippet() and rest) then
              return feed("/")
            end

            local new_before
            if before:match("<$") then
              local parent = parent_name(row - 1, col - 1)
              if not parent then
                return feed("/")
              end
              new_before = before:sub(1, -2) .. "</" .. parent .. ">"
            else
              local tag_part = before:match("<[^<>]*$")
              if not tag_part then
                return feed("/")
              end
              local double = select(2, tag_part:gsub('"', ""))
              local single = select(2, tag_part:gsub("'", ""))
              if double % 2 == 1 or single % 2 == 1 then
                return feed("/")
              end
              new_before = (before:gsub("%s+$", "")) .. " />"
            end

            ls.unlink_current()
            vim.api.nvim_set_current_line(new_before .. rest)
            vim.api.nvim_win_set_cursor(0, { row, #new_before })
          end

          local function enter()
            local _, _, before, after = cursor()
            if before:match(">$") and after:match("^</" .. name_pat .. ">") then
              return vim.keycode("<CR><C-o>O")
            end
            local ok, keys = pcall(function()
              return require("nvim-autopairs").autopairs_cr()
            end)
            return ok and keys or vim.keycode("<CR>")
          end

          local function blank(match)
            return (match:gsub("[^\n]", " "))
          end

          local function scan(buf)
            local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
            local starts = {}
            local off = 1
            for r, l in ipairs(lines) do
              starts[r] = off
              off = off + #l + 1
            end

            local masked = table.concat(lines, "\n")
            masked = masked:gsub("<!%-%-.-%-%->", blank)
            masked = masked:gsub("<!%[CDATA%[.-%]%]>", blank)
            masked = masked:gsub("<%?.-%?>", blank)

            local tokens = {}
            local init = 1
            while true do
              local s_, e_, _, closing, name_s, name, name_after, self_closing =
                masked:find("()<(/?)()(" .. name_pat .. ")()[^<>]-(/?)>", init)
              if not s_ then
                break
              end
              table.insert(tokens, {
                name = name,
                name_s = name_s,
                name_e = name_after - 1,
                closing = closing == "/",
                self_closing = self_closing == "/",
              })
              init = e_ + 1
            end

            return tokens, starts
          end

          local function names_of(tokens)
            local names = {}
            for idx, tok in ipairs(tokens) do
              names[idx] = tok.name
            end
            return names
          end

          local function reopen_self_closing(buf)
            local row, col, before, after = cursor()
            local line = before .. after
            local prev = last_line[buf]
            last_line[buf] = { row = row, line = line }

            if not prev or prev.row ~= row or in_tag_snippet() then
              return
            end
            if before .. "/" .. after ~= prev.line then
              return
            end
            if after:sub(1, 1) ~= ">" or after:match("^></") then
              return
            end

            local tag_part = before:match("<" .. name_pat .. "[^<>]*$")
            if not tag_part then
              return
            end
            local double = select(2, tag_part:gsub('"', ""))
            local single = select(2, tag_part:gsub("'", ""))
            if double % 2 == 1 or single % 2 == 1 then
              return
            end

            local name = tag_part:match("^<(" .. name_pat .. ")")
            local trimmed = before:gsub("%s+$", "")
            local new_line = trimmed .. ">" .. "</" .. name .. ">" .. after:sub(2)

            vim.api.nvim_set_current_line(new_line)
            vim.api.nvim_win_set_cursor(0, { row, #trimmed + 1 })
            last_line[buf] = { row = row, line = new_line }
          end

          local function rename_pair(buf)
            local tokens, starts = scan(buf)
            local prev = snapshots[buf]
            snapshots[buf] = names_of(tokens)

            if in_tag_name_node() then
              return
            end
            if not prev or #prev ~= #tokens then
              return
            end

            local row, col = unpack(vim.api.nvim_win_get_cursor(0))
            local cursor_off = starts[row] + col

            local current
            for idx, tok in ipairs(tokens) do
              if cursor_off >= tok.name_s and cursor_off <= tok.name_e + 1 then
                current = idx
                break
              end
            end
            if not current or tokens[current].self_closing then
              return
            end

            local pair = {}
            local stack = {}
            for idx, tok in ipairs(tokens) do
              if not tok.self_closing then
                if tok.closing then
                  local open = table.remove(stack)
                  if open then
                    pair[open] = idx
                    pair[idx] = open
                  end
                else
                  table.insert(stack, idx)
                end
              end
            end

            local other = tokens[pair[current] or 0]
            local name = tokens[current].name
            if not other or other.name == name or prev[current] ~= other.name then
              return
            end

            local orow, ocol
            for r = #starts, 1, -1 do
              if starts[r] <= other.name_s then
                orow, ocol = r - 1, other.name_s - starts[r]
                break
              end
            end

            vim.api.nvim_buf_set_text(buf, orow, ocol, orow, ocol + #other.name, { name })
            snapshots[buf] = names_of(tokens)
            snapshots[buf][pair[current]] = name

            if orow == row - 1 and ocol < col then
              vim.api.nvim_win_set_cursor(0, { row, col + #name - #other.name })
            end
          end

          vim.api.nvim_create_autocmd("FileType", {
            pattern = dotnet_xml,
            callback = function(args)
              local opts = { buffer = args.buf }
              vim.keymap.set("i", "<", open_tag, opts)
              vim.keymap.set("i", ">", close_bracket, opts)
              vim.keymap.set("i", "/", slash, opts)
              vim.keymap.set("i", "<CR>", enter, { buffer = args.buf, expr = true, replace_keycodes = false })

              vim.api.nvim_create_autocmd("InsertEnter", {
                buffer = args.buf,
                callback = function()
                  snapshots[args.buf] = names_of(scan(args.buf))
                  local row = vim.api.nvim_win_get_cursor(0)[1]
                  last_line[args.buf] = { row = row, line = vim.api.nvim_get_current_line() }
                end,
              })

              vim.api.nvim_create_autocmd({ "TextChangedI", "TextChangedP" }, {
                buffer = args.buf,
                callback = function()
                  vim.schedule(function()
                    if vim.api.nvim_buf_is_valid(args.buf) and vim.api.nvim_get_current_buf() == args.buf then
                      reopen_self_closing(args.buf)
                      rename_pair(args.buf)
                    end
                  end)
                end,
              })
            end,
          })

          vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
              local client = vim.lsp.get_client_by_id(args.data.client_id)
              if client and client.name == "msbuild_project_tools_server" then
                client.server_capabilities.documentOnTypeFormattingProvider = nil
              end
            end,
          })
        end
      '';

      extraPackages = [
        pkgs.dotnet-sdk
        pkgs.libxml2
        pkgs.fantomas
        pkgs.csharpier
      ];
    };

  nixpkgs.overlays = [
    (final: prev: {
      dotnet = {
        sdk = prev.dotnet-sdk_11;
        runtime = prev.dotnet-runtime_11;
      };
    })
  ];
}
