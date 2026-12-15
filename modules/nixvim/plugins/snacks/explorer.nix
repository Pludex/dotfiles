{
  plugins.snacks = {
    enable = true;

    settings = {
      explorer = {
        enabled = true;
        # Avoid competing with neo-tree for netrw directory hijacking
        replace_netrw = false;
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

  autoCmd = [
    {
      # Close Snacks explorer whenever a neo-tree window opens or becomes active
      event = [
        "FileType"
        "WinEnter"
        "WinNew"
      ];
      pattern = [ "neo-tree" ];
      callback.__raw = ''
        function()
          local ok, snacks = pcall(require, "snacks")
          if ok and snacks.picker then
            for _, picker in ipairs(snacks.picker.get({ source = "explorer" })) do
              if picker and not picker.closed then
                picker:close()
              end
            end
          end
        end
      '';
    }
  ];

  maps.n = {
    "<leader>fe" = {
      # Toggle the left-side Snacks explorer sidebar
      desc = "Toggle file explorer";
      icon = "󰙅 ";
      action.__raw = ''
        function()
          require("snacks").explorer()
        end
      '';
      opts.silent = true;
    };
  };

  maps.t = {
    "<leader>fe" = {
      # Allow toggling the explorer cleanly when focused in a terminal buffer
      desc = "Toggle file explorer";
      icon = "󰙅 ";
      action.__raw = ''
        function()
          require("snacks").explorer()
        end
      '';
      opts.silent = true;
    };
  };
}
