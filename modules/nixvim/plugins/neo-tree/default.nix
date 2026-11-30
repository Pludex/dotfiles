let
  openSplit = below: {
    __raw = ''
      function(state)
        local old = vim.o.splitbelow
        vim.o.splitbelow = ${if below then "true" else "false"}
        require("neo-tree.sources.common.commands").open_split(state)
        vim.schedule(function() vim.o.splitbelow = old end)
      end
    '';
  };
in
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
              use_image_nvim = true;
            };
          };
          "<C-h>" = "open_leftabove_vs";
          "<C-l>" = "open_rightbelow_vs";
          "<C-j>" = openSplit true;
          "<C-k>" = openSplit false;
        };
      };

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
