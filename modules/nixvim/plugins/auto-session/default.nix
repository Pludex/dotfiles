{
  plugins.auto-session = {
    enable = true;

    settings = {
      auto_save_enabled = true;
      auto_restore_enabled = true;

      suppressed_dirs = [
        "/"
        "~/"
        "/tmp"
      ];
    };
  };

  maps.n = {
    "<leader>S" = {
      action = null;
      desc = "Session";
      icon = "󰁯 ";
    };
    "<leader>Ss" = {
      action = "<cmd>SessionSave<CR>";
      desc = "Save current session";
      icon = "󰆓 ";
      opts = {
        silent = true;
      };
    };
    "<leader>Sr" = {
      action = "<cmd>SessionRestore<CR>";
      desc = "Restore current session";
      icon = "󰑓 ";
      opts = {
        silent = true;
      };
    };
    "<leader>Sf" = {
      action = "<cmd>SessionSearch<CR>";
      desc = "Search sessions";
      icon = "󰍉 ";
      opts = {
        silent = true;
      };
    };
    "<leader>Sd" = {
      action = "<cmd>SessionDelete<CR>";
      desc = "Delete current session";
      icon = "󰆴 ";
      opts = {
        silent = true;
      };
    };
  };
}
