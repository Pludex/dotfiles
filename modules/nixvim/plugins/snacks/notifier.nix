{ config, ... }:
let
  noiceEnabled = config.plugins.noice.enable or false;
in
{
  plugins.snacks = {
    enable = true;

    settings = {
      notifier = {
        enabled = !noiceEnabled;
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

  # Route vim.notify to snacks.notifier only when noice is not active
  extraConfigLua = ''
    if not (${if noiceEnabled then "true" else "false"}) then
      vim.notify = function(...)
        if package.loaded["noice"] then
          return
        end
        return require("snacks").notifier.notify(...)
      end
    end
  '';

  maps.n = {
    "<leader>un" = {
      # Dismiss all active notification popups
      desc = "Dismiss all notifications";
      icon = "󰎟 ";
      opts.silent = true;
      action.__raw = ''
        function()
          require("snacks").notifier.hide()
        end
      '';
    };
    "<leader>nh" = {
      # Open the scrollable notification history view
      desc = "Notification history";
      icon = "󰋚 ";
      opts.silent = true;
      action.__raw = ''
        function()
          require("snacks").notifier.show_history()
        end
      '';
    };
  };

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
