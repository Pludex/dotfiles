{
  plugins.neo-tree = {
    enable = true;

    settings = {
      close_if_last_window = true;
      async_directory_scan = "always";
      popup_border_style = "rounded";
      enable_git_status = true;
      enable_diagnostics = true;
      hide_root_node = true;
      retain_hidden_root_indent = true;

      source_selector = {
        winbar = true;
        statusline = false;
        show_scrolled_off_parent_node = false;
        content_layout = "center";
        tabs_layout = "equal";
        separator = "";
        sources = [
          {
            source = "filesystem";
            display_name = " 󰉓 Files ";
          }
          {
            source = "buffers";
            display_name = " 󰈙 Buffers ";
          }
          {
            source = "git_status";
            display_name = " 󰊢 Git ";
          }
        ];
      };

      filesystem = {
        bind_to_cwd = false;
        filtered_items = {
          visible = false;
          hide_dotfiles = false;
          hide_gitignored = false;
          hide_by_name = [
            ".git"
            ".DS_Store"
            "thumbs.db"
            "node_modules"
          ];
        };

        follow_current_file = {
          enabled = true;
          leave_dirs_open = false;
        };

        group_empty_dirs = true;
        hijack_netrw_behavior = "open_default";
        use_libuv_file_watcher = true;
      };

      window = {
        position = "left";
        width = 34;

        mappings = {
          "l" = "open";
          "h" = "close_node";
          "q" = "close_window";
          "<space>" = "none";
          "P" = {
            command = "toggle_preview";
            config = {
              use_float = true;
              # Route image previews through snacks.image instead of image.nvim
              use_snacks_image = true;
            };
          };
          "<C-h>" = "open_leftabove_vs";
          "<C-l>" = "open_rightbelow_vs";
          "<C-j>" = "open_belowright_split";
          "<C-k>" = "open_aboveleft_split";

          # Block window-moving and resizing mappings inside Neo-tree so the sidebar stays pinned
          "<A-S-h>" = "none";
          "<A-S-j>" = "none";
          "<A-S-k>" = "none";
          "<A-S-l>" = "none";
          "<C-A-h>" = "none";
          "<C-A-j>" = "none";
          "<C-A-k>" = "none";
          "<C-A-l>" = "none";
          "<C-w>H" = "none";
          "<C-w>J" = "none";
          "<C-w>K" = "none";
          "<C-w>L" = "none";
          "<C-w>r" = "none";
          "<C-w>R" = "none";
          "<C-w>x" = "none";
        };
      };

      event_handlers = [
        {
          event = "neo_tree_window_after_open";
          handler.__raw = ''
            function(args)
              if args.position == "left" or args.position == "right" then
                vim.wo[args.winid].winfixwidth = true
                -- Prevent normal buffers or buffer-cycling keys (<A-f>/<A-d>) from overwriting the sidebar
                vim.wo[args.winid].winfixbuf = true
              elseif args.position == "top" or args.position == "bottom" then
                vim.wo[args.winid].winfixheight = true
                vim.wo[args.winid].winfixbuf = true
              end
            end
          '';
        }
      ];

      default_component_configs = {
        indent = {
          indent_size = 2;
          padding = 1;
          with_markers = true;
          indent_marker = "│";
          last_indent_marker = "╰";
          with_expanders = true;
          expander_collapsed = "";
          expander_expanded = "";
        };

        icon = {
          folder_closed = "󰉋 ";
          folder_open = "󰝰 ";
          folder_empty = "󰉖 ";
          folder_empty_open = "󰷏 ";
          default = "󰈚 ";
        };

        modified = {
          symbol = " ";
        };

        name = {
          trailing_slash = false;
          use_git_status_colors = true;
        };

        diagnostics = {
          symbols = {
            error = " ";
            warn = " ";
            info = " ";
            hint = "󰌵 ";
            debug = " ";
            trace = "󰏫 ";
          };
        };

        git_status = {
          symbols = {
            added = " ";
            modified = " ";
            deleted = " ";
            renamed = "󰁕 ";
            untracked = " ";
            ignored = " ";
            unstaged = "󰄱 ";
            staged = " ";
            conflict = " ";
          };
        };

        created.enabled = false;
        last_modified.enabled = false;
        type.enabled = false;
        symlink_target.enabled = true;
        container.enable_character_fade = true;
      };

      renderers = {
        directory = [
          { __unkeyed-1 = "indent"; }
          { __unkeyed-1 = "icon"; }
          { __unkeyed-1 = "current_filter"; }
          {
            __unkeyed-1 = "container";
            content = [
              {
                __unkeyed-1 = "name";
                zindex = 10;
              }
              {
                __unkeyed-1 = "diagnostics";
                errors_only = true;
                zindex = 20;
                align = "right";
                hide_when_expanded = true;
              }
              {
                __unkeyed-1 = "git_status";
                zindex = 10;
                align = "right";
                hide_when_expanded = true;
              }
            ];
          }
        ];

        file = [
          { __unkeyed-1 = "indent"; }
          { __unkeyed-1 = "icon"; }
          {
            __unkeyed-1 = "container";
            content = [
              {
                __unkeyed-1 = "name";
                zindex = 10;
              }
              {
                __unkeyed-1 = "symlink_target";
                zindex = 10;
                highlight = "NeoTreeSymbolicLinkTarget";
              }
              {
                __unkeyed-1 = "modified";
                zindex = 20;
                align = "right";
              }
              {
                __unkeyed-1 = "diagnostics";
                zindex = 20;
                align = "right";
              }
              {
                __unkeyed-1 = "git_status";
                zindex = 10;
                align = "right";
              }
            ];
          }
        ];
      };
    };
  };

  autoCmd = [
    {
      # Re-anchor Neo-tree to the far-left edge if another window runs <A-S-h> (wincmd H)
      event = [
        "WinNew"
        "WinEnter"
      ];
      callback.__raw = ''
        function()
          for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.bo[buf].filetype == "neo-tree" and vim.fn.win_screenpos(win)[2] > 1 then
              local cur = vim.api.nvim_get_current_win()
              vim.api.nvim_set_current_win(win)
              vim.cmd("wincmd H")
              vim.api.nvim_win_set_width(win, 34)
              if vim.api.nvim_win_is_valid(cur) then
                vim.api.nvim_set_current_win(cur)
              end
              break
            end
          end
        end
      '';
    }
  ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>fe";
      action = "<CMD>Neotree toggle<CR>";
      options = {
        silent = true;
        desc = "Toggle Neo-tree";
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>f";
      group = "Find / Files";
      icon = "󰈞 ";
    }
    {
      __unkeyed-1 = "<leader>fe";
      desc = "Toggle Neo-tree";
      icon = "󰙅 ";
    }
  ];

  highlight = {
    NeoTreeNormal.bg = "NONE";
    NeoTreeEndOfBuffer.bg = "NONE";
    NeoTreeWinSeparator.bg = "NONE";
    NeoTreeVertSplit.bg = "NONE";
    NeoTreeNormalNC.bg = "NONE";
    NeoTreeTabInactive.bg = "NONE";
    NeoTreeTabSeparatorInactive.bg = "NONE";
  };

  plugins.lualine.settings.extensions = [ "neo-tree" ];
}
