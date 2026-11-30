{
  plugins.snacks = {
    enable = true;

    settings = {
      notifier = {
        enabled = true;
        timeout = 3000;

        width = {
          min = 36;
          max = 0.4;
        };
        height = {
          min = 1;
          max = 0.6;
        };

        margin = {
          top = 1;
          right = 1;
          bottom = 0;
        };
        padding = true;
        gap = 1;

        sort = [
          "level"
          "added"
        ];

        level.__raw = "vim.log.levels.TRACE";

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
            return vim.fn.getcmdpos() > 0
          end
        '';

        style = "fancy";
        top_down = true;

        date_format = "%R";
        more_format = " ↓ %d lines ";
        refresh = 50;

        filter.__raw = ''
          function(notif)
            return true
          end
        '';
      };

      styles = {
        notification = {
          border = "rounded";
          wo = {
            winblend = 0;
            wrap = true;
          };
        };
        notification_history = {
          border = "rounded";
          width = 0.7;
          height = 0.7;
          wo = {
            winblend = 0;
          };
        };
      };
    };
  };

  extraConfigLua = ''
    vim.notify = require("snacks").notifier.notify
  '';

  keymaps = [
    {
      mode = "n";
      key = "<leader>un";
      action.__raw = ''
        function()
          require("snacks").notifier.hide()
        end
      '';
      options = {
        desc = "Dismiss all notifications";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>nh";
      action.__raw = ''
        function()
          require("snacks").notifier.show_history()
        end
      '';
      options = {
        desc = "Notification history";
        silent = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>u";
      group = "UI / Toggles";
      icon = "󰙵 ";
    }
    {
      __unkeyed-1 = "<leader>un";
      desc = "Dismiss all notifications";
      icon = "󰎟 ";
    }
    {
      __unkeyed-1 = "<leader>n";
      group = "Notifications";
      icon = "󰂚 ";
    }
    {
      __unkeyed-1 = "<leader>nh";
      desc = "Notification history";
      icon = "󰋚 ";
    }
  ];

  highlight = {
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
