{
  plugins.auto-session = {
    enable = true;

    settings = {
      auto_save = true;
      auto_restore = true;

      suppressed_dirs = [
        "/"
        "~/"
        "/tmp"
      ];

      pre_save_cmds = [
        {
          __raw = ''
            function()
              local skip_ft = {
                "neo-tree",
                "NvimTree",
                "oil",
                "TelescopePrompt",
                "qf",
                "toggleterm",
                "lazy",
                "mason",
                "Trouble",
                "trouble",
                "spectre_panel",
                "undotree",
                "diff",
                "alpha",
                "dashboard",
                "snacks_dashboard",
                "snacks_picker_input",
                "snacks_picker_list",
              }
              for _, win in ipairs(vim.api.nvim_list_wins()) do
                if vim.api.nvim_win_is_valid(win) then
                  local buf = vim.api.nvim_win_get_buf(win)
                  local ft = vim.bo[buf].filetype
                  local bt = vim.bo[buf].buftype
                  if bt ~= "" or vim.tbl_contains(skip_ft, ft) then
                    pcall(vim.api.nvim_win_close, win, false)
                  end
                end
              end
            end
          '';
        }
      ];
    };
  };

  maps.n = {
    "<leader>qs" = {
      action = "<CMD>SessionSave<CR>";
      desc = "Save current session";
      icon = "󰆓 ";
      opts.silent = true;
    };
    "<leader>qr" = {
      action = "<CMD>SessionRestore<CR>";
      desc = "Restore current session";
      icon = "󰑓 ";
      opts.silent = true;
    };
    "<leader>qf" = {
      action = "<CMD>SessionSearch<CR>";
      desc = "Search sessions";
      icon = "󰍉 ";
      opts.silent = true;
    };
    "<leader>qd" = {
      action = "<CMD>SessionDelete<CR>";
      desc = "Delete current session";
      icon = "󰆴 ";
      opts.silent = true;
    };
  };
}
