{
  plugins.diffview = {
    enable = true;

    settings = {
      enhanced_diff_hl = true;
      use_icons = true;

      view = {
        default = {
          layout = "diff2_horizontal";
          winbar_info = true;
        };
        merge_tool = {
          # Three-way diff layout with base/ancestor panel at the bottom during conflicts
          layout = "diff3_mixed";
          disable_diagnostics = true;
          winbar_info = true;
        };
        file_history = {
          layout = "diff2_horizontal";
          winbar_info = true;
        };
      };

      file_panel = {
        listing_style = "tree";
        tree_options = {
          flatten_dirs = true;
          folder_statuses = "only_folded";
        };
        win_config = {
          position = "left";
          width = 34;
        };
      };

      hooks = {
        diff_buf_read.__raw = ''
          function()
            vim.opt_local.wrap = false
            vim.opt_local.list = false
            vim.opt_local.signcolumn = "no"
          end
        '';
      };
    };
  };

  keymaps = [
    {
      mode = "n";
      key = "<A-g>";
      action.__raw = ''
        function()
          if require("diffview.lib").get_current_view() then
            vim.cmd("DiffviewClose")
          else
            vim.cmd("DiffviewOpen")
          end
        end
      '';
      options = {
        desc = "Toggle Diffview";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gv";
      action.__raw = ''
        function()
          if require("diffview.lib").get_current_view() then
            vim.cmd("DiffviewClose")
          else
            vim.cmd("DiffviewOpen")
          end
        end
      '';
      options = {
        desc = "Toggle Diffview";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gh";
      action = "<CMD>DiffviewFileHistory %<CR>";
      options = {
        desc = "Diffview current file history";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gH";
      action = "<CMD>DiffviewFileHistory<CR>";
      options = {
        desc = "Diffview repo history";
        silent = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>gv";
      desc = "Toggle Diffview";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>gh";
      desc = "Diffview file history";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>gH";
      desc = "Diffview repo history";
      icon = " ";
    }
  ];

  highlight = {
    DiffviewNormal.bg = "NONE";
    DiffviewFilePanelTitle.bold = true;
    DiffviewFilePanelCounter.bold = true;
  };
}
