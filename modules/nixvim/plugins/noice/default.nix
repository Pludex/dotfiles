{
  plugins.nui.enable = true;
  plugins.lz-n.enable = true;

  # Disable snacks.notifier to avoid overriding vim.notify and notification routes
  plugins.snacks.settings.notifier.enabled = false;

  plugins.notify = {
    enable = true;
    settings = {
      stages = "fade_in_slide_out";
      render = "wrapped-compact";
      timeout = 3200;
      top_down = true;
      max_width.__raw = ''
        function()
          return math.floor(vim.o.columns * 0.36)
        end
      '';
      max_height.__raw = ''
        function()
          return math.floor(vim.o.lines * 0.28)
        end
      '';
      icons = {
        ERROR = " ";
        WARN = " ";
        INFO = " ";
        DEBUG = " ";
        TRACE = "✎ ";
      };
    };
  };

  extraConfigLuaPost = ''
    vim.api.nvim_create_autocmd("UIEnter", {
      once = true,
      callback = function()
        local function ready()
          local uis = vim.api.nvim_list_uis()
          if #uis == 0 then
            return false
          end
          for _, ui in ipairs(uis) do
            if ui.ext_cmdline or ui.ext_messages then
              return false
            end
            if (ui.width or 0) < 1 or (ui.height or 0) < 1 then
              return false
            end
          end
          return vim.o.columns > 1 and vim.o.lines > 1
        end

        local function try(n)
          if ready() then
            -- Extra grace period so the GUI finishes its first layout pass
            vim.defer_fn(function()
              vim.api.nvim_exec_autocmds("User", { pattern = "NoiceReady" })
            end, 500)
          elseif n > 0 then
            vim.defer_fn(function() try(n - 1) end, 100)
          end
        end

        vim.schedule(function() try(50) end)
      end,
    })
  '';

  plugins.noice = {
    enable = true;
    # Defer UI takeover until after initial render to avoid startup latency
    lazyLoad.settings.event = "User NoiceReady";

    settings = {
      cmdline = {
        enabled = true;
        view = "cmdline_popup";
        format = {
          cmdline = {
            pattern = "^:";
            icon = "";
            lang = "vim";
            title = " Command ";
          };
          search_down = {
            kind = "search";
            pattern = "^/";
            icon = " ";
            lang = "regex";
            title = " Search Down ";
          };
          search_up = {
            kind = "search";
            pattern = "^%?";
            icon = " ";
            lang = "regex";
            title = " Search Up ";
          };
          filter = {
            pattern = "^:%s*!";
            icon = " ";
            lang = "bash";
            title = " Shell ";
          };
          lua = {
            pattern = [
              "^:%s*lua%s+"
              "^:%s*lua%s*=%s*"
              "^:%s*=%s*"
            ];
            icon = "";
            lang = "lua";
            title = " Lua ";
          };
          substitute = {
            pattern = "^:%%?s/";
            icon = "󰛔 ";
            lang = "regex";
            title = " Replace ";
          };
          help = {
            pattern = "^:%s*he?l?p?%s+";
            icon = "󰋖";
            title = " Help ";
          };
          input = {
            view = "cmdline_input";
            icon = "󰥻 ";
            title = " Input ";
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
                name = "dots";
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
              "✔ " = {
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
            width = 68;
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
            winblend = 8;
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
            width = 68;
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
            winblend = 8;
            winhighlight = "Normal:NoicePopupmenu,FloatBorder:NoicePopupmenuBorder,CursorLine:NoicePopupmenuSelected,PmenuMatch:NoicePopupmenuMatch";
          };
        };

        cmdline_input = {
          position = {
            row = "28%";
            col = "50%";
          };
          size = {
            width = 54;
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
            winblend = 8;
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
            winblend = 12;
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
            max_width = 84;
            max_height = 24;
          };
          win_options = {
            winblend = 8;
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

  keymaps = [
    {
      mode = "n";
      key = "<leader>nl";
      action = "<CMD>Noice last<CR>";
      options = {
        desc = "Noice last message";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ne";
      action = "<CMD>Noice errors<CR>";
      options = {
        desc = "Noice errors";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>nh";
      action = "<CMD>Noice history<CR>";
      options = {
        desc = "Noice history";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>nd";
      action = "<CMD>Noice dismiss<CR>";
      options = {
        desc = "Noice dismiss";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>na";
      action = "<CMD>Noice all<CR>";
      options = {
        desc = "Noice all messages";
        silent = true;
      };
    }
    {
      mode = [
        "n"
        "i"
        "s"
      ];
      key = "<C-f>";
      action.__raw = ''
        function()
          -- Fall back to default <C-f> when no floating LSP doc is active
          if not require("noice.lsp").scroll(4) then
            return "<C-f>"
          end
        end
      '';
      options = {
        desc = "Scroll forward in LSP doc";
        silent = true;
        expr = true;
      };
    }
    {
      mode = [
        "n"
        "i"
        "s"
      ];
      key = "<C-b>";
      action.__raw = ''
        function()
          if not require("noice.lsp").scroll(-4) then
            return "<C-b>"
          end
        end
      '';
      options = {
        desc = "Scroll backward in LSP doc";
        silent = true;
        expr = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>n";
      group = "Noice UI";
      icon = "󰂚 ";
    }
    {
      __unkeyed-1 = "<leader>nl";
      desc = "Last message";
      icon = "󰍡 ";
    }
    {
      __unkeyed-1 = "<leader>ne";
      desc = "Noice errors";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>nh";
      desc = "Noice history";
      icon = "󰋚 ";
    }
    {
      __unkeyed-1 = "<leader>nd";
      desc = "Dismiss Noice";
      icon = "󰎟 ";
    }
    {
      __unkeyed-1 = "<leader>na";
      desc = "All messages";
      icon = "󰎟 ";
    }
  ];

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

    NotifyBackground.bg = "#000000";
    NotifyERRORBody.bg = "NONE";
    NotifyWARNBody.bg = "NONE";
    NotifyINFOBody.bg = "NONE";
    NotifyDEBUGBody.bg = "NONE";
    NotifyTRACEBody.bg = "NONE";
    NotifyERRORBorder.bg = "NONE";
    NotifyWARNBorder.bg = "NONE";
    NotifyINFOBorder.bg = "NONE";
    NotifyDEBUGBorder.bg = "NONE";
    NotifyTRACEBorder.bg = "NONE";
  };
}
