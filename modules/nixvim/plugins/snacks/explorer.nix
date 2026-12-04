{
  plugins.snacks = {
    enable = true;

    settings = {
      explorer = {
        enabled = true;
        replace_netrw = true;
        trash = true;
      };

      picker.sources.explorer = {
        tree = true;
        watch = true;
        follow_file = true;

        # Keep sidebar open when selecting a file so editing stays anchored on the right
        auto_close = false;
        jump.close = false;

        diagnostics = true;
        diagnostics_open = false;
        git_status = true;
        git_untracked = false;

        hidden = true;
        ignored = true;

        formatters = {
          file.filename_only = true;
          severity.pos = "right";
        };

        matcher = {
          sort_empty = false;
          fuzzy = false;
        };

        layout = {
          preset = "sidebar";
          preview = false;
          layout = {
            box = "vertical";
            position = "left";
            width = 42;
            min_width = 32;
            border = "rounded";
            __unkeyed-1 = {
              win = "input";
              height = 1;
              title = " Explorer ";
              border = "single";
            };
            __unkeyed-2 = {
              win = "list";
              border = "none";
            };
          };
        };
      };
    };
  };

  maps.n = {
    "<leader>e" = {
      # Toggle the left-side Snacks explorer sidebar
      desc = "Toggle file explorer";
      icon = "󰙅 ";
      action = {
        __raw = ''
          function()
            require("snacks").explorer()
          end
        '';
      };
    };
    "<leader>ef" = {
      # Focus or reveal the current buffer inside the explorer sidebar
      desc = "Reveal file in explorer";
      icon = "󰉋 ";
      action = {
        __raw = ''
          function()
            require("snacks").explorer.reveal()
          end
        '';
      };
    };
  };

  maps.t = {
    "<leader>e" = {
      # Allow toggling the explorer cleanly when focused in a terminal buffer
      desc = "Toggle file explorer";
      icon = "󰙅 ";
      action = {
        __raw = ''
          function()
            require("snacks").explorer()
          end
        '';
      };
    };
  };
}
