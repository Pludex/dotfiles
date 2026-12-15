let
  scrollLspDoc = delta: {
    __raw = ''
      function()
        -- Fall back to default scroll key when no floating LSP doc is active
        if not require("noice.lsp").scroll(${toString delta}) then
          return "${if delta > 0 then "<C-f>" else "<C-b>"}"
        end
      end
    '';
  };

  scrollMap = delta: desc: icon: {
    inherit desc icon;
    action = scrollLspDoc delta;
    opts = {
      expr = true;
      silent = true;
    };
  };
in
{
  plugins.nui.enable = true;
  plugins.lz-n.enable = true;

  # Disable nvim-notify so snacks.notifier handles notification popups
  plugins.notify.enable = false;

  plugins.snacks = {
    enable = true;
    settings = {
      notifier = {
        enabled = true;
        timeout = 3200;
        top_down = true;
        margin = {
          top = 1;
          right = 1;
          bottom = 0;
        };
        padding = true;
        gap = 1;
        style = "fancy";
        date_format = "%R";
        more_format = " ↓ %d lines ";
        icons = {
          error = " ";
          warn = " ";
          info = " ";
          hint = "󰌵 ";
          debug = " ";
          trace = "󰏫 ";
        };
        keep.__raw = ''
          function(notif)
            -- Hold active notifications while typing on the command line
            return vim.fn.getcmdpos() > 0
          end
        '';
      };

      styles = {
        notification = {
          border = "rounded";
          wo = {
            winblend = 12;
            wrap = true;
          };
        };
        notification_history = {
          border = "rounded";
          width = 0.72;
          height = 0.72;
          wo = {
            winblend = 12;
          };
        };
      };
    };
  };

  plugins.noice = {
    enable = true;
    # Defer UI takeover until after initial render to avoid startup latency
    # lazyLoad.settings.event = "User NoiceReady";

    settings = {
      cmdline = {
        enabled = true;
        view = "cmdline_popup";
        format = {
          cmdline = {
            pattern = "^:";
            icon = "";
            lang = "vim";
            title = " 󰘳 Command ";
          };
          search_down = {
            kind = "search";
            pattern = "^/";
            icon = " ";
            lang = "regex";
            title = " 󰍉 Search Down ";
          };
          search_up = {
            kind = "search";
            pattern = "^%?";
            icon = " ";
            lang = "regex";
            title = " 󰍉 Search Up ";
          };
          filter = {
            pattern = "^:%s*!";
            icon = " ";
            lang = "bash";
            title = " 󰆍 Shell ";
          };
          lua = {
            pattern = [
              "^:%s*lua%s+"
              "^:%s*lua%s*=%s*"
              "^:%s*=%s*"
            ];
            icon = "";
            lang = "lua";
            title = " 󰢱 Lua ";
          };
          substitute = {
            pattern = "^:%%?s/";
            icon = "󰛔 ";
            lang = "regex";
            title = " 󰑕 Replace ";
          };
          help = {
            pattern = "^:%s*he?l?p?%s+";
            icon = "󰋖";
            title = " 󰘥 Help ";
          };
          input = {
            view = "cmdline_input";
            icon = "󰥻 ";
            title = " 󰌌 Input ";
          };
        };
      };

      messages = {
        enabled = true;
        view = "mini";
        view_error = "notify";
        view_warn = "notify";
        view_history = "split";
        view_search = "virtualtext";
      };

      popupmenu = {
        enabled = true;
        backend = "nui";
        kind_icons = true;
      };

      notify = {
        enabled = true;
        view = "notify";
      };

      lsp = {
        progress = {
          enabled = true;
          view = "mini";
          throttle = 1000 / 30;
          format = [
            {
              "{progress} " = {
                key = "progress.percentage";
                contents = [
                  { "{data.progress.message} " = null; }
                ];
              };
            }
            "({data.progress.percentage}%) "
            {
              "{spinner} " = {
                name = "moon";
              };
            }
            {
              "{data.progress.title} " = {
                hl_group = "NoiceLspProgressTitle";
              };
            }
            {
              "{data.progress.client} " = {
                hl_group = "NoiceLspProgressClient";
              };
            }
          ];
          format_done = [
            {
              "󰄬 " = {
                hl_group = "NoiceLspProgressSpinner";
              };
            }
            {
              "{data.progress.title} " = {
                hl_group = "NoiceLspProgressTitle";
              };
            }
            {
              "{data.progress.client} " = {
                hl_group = "NoiceLspProgressClient";
              };
            }
          ];
        };
        override = {
          "vim.lsp.util.convert_input_to_markdown_lines" = true;
          "vim.lsp.util.stylize_markdown" = true;
          "cmp.entry.get_documentation" = false;
        };
        hover = {
          enabled = true;
          silent = true;
          view = "hover";
        };
        signature = {
          enabled = true;
          auto_open = {
            enabled = true;
            trigger = true;
            luasnip = true;
            throttle = 50;
          };
        };
        message = {
          enabled = true;
          view = "mini";
        };
      };

      presets = {
        bottom_search = false;
        command_palette = true;
        long_message_to_split = true;
        inc_rename = true;
        lsp_doc_border = true;
      };

      routes = [
        {
          # Suppress routine editor status noise so real messages stand out
          filter = {
            event = "msg_show";
            any = [
              { find = "%d+L, %d+B"; }
              { find = "; after #%d+"; }
              { find = "; before #%d+"; }
              { find = "%d fewer lines"; }
              { find = "%d more lines"; }
              { find = "lines yanked"; }
              { find = "Already at newest change"; }
              { find = "Already at oldest change"; }
              { find = "search hit BOTTOM, continuing at TOP"; }
              { find = "search hit TOP, continuing at BOTTOM"; }
            ];
          };
          opts = {
            skip = true;
          };
        }
        {
          filter = {
            event = "notify";
            find = "No information available";
          };
          opts = {
            skip = true;
          };
        }
        {
          # Route macro recording badges into a dedicated pill
          filter = {
            event = "msg_showmode";
          };
          view = "mini";
        }
      ];

      views = {
        cmdline_popup = {
          position = {
            row = "18%";
            col = "50%";
          };
          size = {
            width = 70;
            height = "auto";
          };
          border = {
            style = "rounded";
            padding = [
              0
              1
            ];
          };
          win_options = {
            winblend = 10;
            winhighlight = "Normal:NoiceCmdlinePopup,FloatBorder:NoiceCmdlinePopupBorder,FloatTitle:NoiceCmdlinePopupTitle";
          };
        };

        cmdline_popupmenu = {
          relative = "editor";
          position = {
            row = "23%";
            col = "50%";
          };
          size = {
            width = 70;
            height = 10;
          };
          border = {
            style = "rounded";
            padding = [
              0
              1
            ];
          };
          win_options = {
            winblend = 10;
            winhighlight = "Normal:NoicePopupmenu,FloatBorder:NoicePopupmenuBorder,CursorLine:NoicePopupmenuSelected,PmenuMatch:NoicePopupmenuMatch";
          };
        };

        cmdline_input = {
          position = {
            row = "28%";
            col = "50%";
          };
          size = {
            width = 56;
            height = "auto";
          };
          border = {
            style = "rounded";
            padding = [
              0
              1
            ];
          };
          win_options = {
            winblend = 10;
            winhighlight = "Normal:NoiceCmdlinePopup,FloatBorder:NoiceCmdlinePopupBorder,FloatTitle:NoiceCmdlinePopupTitle";
          };
        };

        mini = {
          align = "message-right";
          timeout = 2600;
          position = {
            row = -2;
            col = "100%";
          };
          border = {
            style = "rounded";
            padding = [
              0
              1
            ];
          };
          win_options = {
            winblend = 14;
            winhighlight = "Normal:NoiceMini,FloatBorder:NoiceMiniBorder";
          };
        };

        hover = {
          border = {
            style = "rounded";
            padding = [
              0
              1
            ];
          };
          position = {
            row = 2;
            col = 2;
          };
          size = {
            max_width = 86;
            max_height = 24;
          };
          win_options = {
            winblend = 10;
            winhighlight = "Normal:NoiceHover,FloatBorder:NoiceHoverBorder";
          };
        };

        split = {
          enter = true;
          size = "35%";
          close = {
            keys = [
              "q"
              "<Esc>"
            ];
          };
        };
      };
    };
  };

  autoCmd = [
    {
      event = [ "VimEnter" ];
      once = true;
      callback.__raw = ''
        function()
          local max_tries = 8
          local retry_delay_ms = 800
          local tries = 0
          local scheduled_retry = false

          local function is_ui_attached()
            for _, ui in ipairs(vim.api.nvim_list_uis()) do
              if ui.ext_cmdline then
                return true
              end
            end
            return false
          end

          local function schedule_retry(delay_ms)
            if scheduled_retry or tries >= max_tries then
              return
            end
            scheduled_retry = true
            vim.defer_fn(function()
              scheduled_retry = false
              if type(_G.attach_noice) == "function" then
                _G.attach_noice()
              end
            end, delay_ms)
          end

          _G.attach_noice = function()
            tries = tries + 1

            vim.api.nvim_exec_autocmds("User", { pattern = "NoiceReady" })

            local ok_lzn, lzn = pcall(require, "lz.n")
            if ok_lzn and type(lzn.trigger_load) == "function" then
              if not pcall(lzn.trigger_load, "noice.nvim") then
                pcall(lzn.trigger_load, "noice")
              end
            end

            local ok_noice, noice = pcall(require, "noice")
            if ok_noice and type(noice.enable) == "function" then
              pcall(noice.enable)
            end

            if not is_ui_attached() then
              schedule_retry(retry_delay_ms)
            end
          end

          schedule_retry(1500)

          vim.api.nvim_create_autocmd("CmdlineEnter", {
            once = true,
            callback = function()
              -- Defer until after entering cmdline so initial command input is not blocked
              vim.api.nvim_create_autocmd({ "CmdlineChanged", "SafeState" }, {
                once = true,
                callback = function()
                  if tries == 0 then
                    schedule_retry(250)
                  end
                end,
              })
            end,
          })
        end
      '';
    }
  ];

  maps.n = {
    "<leader>nl" = {
      desc = "Last message";
      icon = "󰍡 ";
      action = "<CMD>Noice last<CR>";
      opts.silent = true;
    };
    "<leader>ne" = {
      desc = "Noice errors";
      icon = " ";
      action = "<CMD>Noice errors<CR>";
      opts.silent = true;
    };
    "<leader>nh" = {
      desc = "Noice history";
      icon = "󰋚 ";
      action = "<CMD>Noice history<CR>";
      opts.silent = true;
    };
    "<leader>nH" = {
      desc = "Snacks notification history";
      icon = "󰎟 ";
      action.__raw = ''
        function()
          require("snacks").notifier.show_history()
        end
      '';
      opts.silent = true;
    };
    "<leader>nd" = {
      desc = "Dismiss Noice";
      icon = "󰎟 ";
      action = "<CMD>Noice dismiss<CR>";
      opts.silent = true;
    };
    "<leader>na" = {
      desc = "All messages";
      icon = "󰎟 ";
      action = "<CMD>Noice all<CR>";
      opts.silent = true;
    };
    "<leader>un" = {
      desc = "Dismiss all notifications";
      icon = "󰎟 ";
      action.__raw = ''
        function()
          require("snacks").notifier.hide()
        end
      '';
      opts.silent = true;
    };
    "<C-f>" = scrollMap 4 "Scroll forward in LSP doc" "󰁅 ";
    "<C-b>" = scrollMap (-4) "Scroll backward in LSP doc" "󰁝 ";
  };

  maps.i = {
    "<C-f>" = scrollMap 4 "Scroll forward in LSP doc" "󰁅 ";
    "<C-b>" = scrollMap (-4) "Scroll backward in LSP doc" "󰁝 ";
  };

  maps.s = {
    "<C-f>" = scrollMap 4 "Scroll forward in LSP doc" "󰁅 ";
    "<C-b>" = scrollMap (-4) "Scroll backward in LSP doc" "󰁝 ";
  };

  highlight = {
    NoiceCmdlinePopup.bg = "NONE";
    NoiceCmdlinePopupBorder.bg = "NONE";
    NoiceCmdlinePopupTitle = {
      bg = "NONE";
      bold = true;
    };
    NoiceCmdlineIcon.bg = "NONE";

    NoicePopupmenu.bg = "NONE";
    NoicePopupmenuBorder.bg = "NONE";

    NoiceMini.bg = "NONE";
    NoiceMiniBorder = {
      bg = "NONE";
      link = "FloatBorder";
    };

    NoiceHover.bg = "NONE";
    NoiceHoverBorder.bg = "NONE";

    NoicePopup.bg = "NONE";
    NoicePopupBorder.bg = "NONE";
    NoicePopupTitle = {
      bg = "NONE";
      bold = true;
    };

    NoiceLspProgressSpinner.link = "DiagnosticInfo";
    NoiceLspProgressTitle = {
      bold = true;
      link = "Title";
    };
    NoiceLspProgressClient.link = "Comment";

    SnacksNotifierNormal.bg = "NONE";
    SnacksNotifierBorder.bg = "NONE";
    SnacksNotifierTitle.bg = "NONE";
    SnacksNotifierFooter.bg = "NONE";
    SnacksNotifierInfo.bg = "NONE";
    SnacksNotifierWarn.bg = "NONE";
    SnacksNotifierError.bg = "NONE";
    SnacksNotifierDebug.bg = "NONE";
    SnacksNotifierTrace.bg = "NONE";
    SnacksNotifierHistory.bg = "NONE";
    SnacksNotifierHistoryTitle.bg = "NONE";
    SnacksNotifierHistoryDateTime.bg = "NONE";
  };
}
