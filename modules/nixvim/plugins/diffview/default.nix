let
  toggleDiffview = {
    __raw = ''
      function()
        if require("diffview.lib").get_current_view() then
          vim.cmd("DiffviewClose")
        else
          vim.cmd("DiffviewOpen")
        end
      end
    '';
  };

  mkDiffviewMap = desc: icon: action: {
    inherit desc icon action;
    opts.silent = true;
  };
in
{
  plugins.diffview = {
    enable = true;

    lazyLoad.settings = {
      cmd = [
        "DiffviewOpen"
        "DiffviewClose"
        "DiffviewToggleFiles"
        "DiffviewFocusFiles"
        "DiffviewRefresh"
        "DiffviewFileHistory"
      ];

      # Keep lazyLoad keys so lz-n triggers plugin loading on first press
      keys = [
        {
          __unkeyed-1 = "<A-g>";
          __unkeyed-2 = toggleDiffview;
          mode = "n";
          desc = "Toggle Diffview";
          silent = true;
        }
        {
          __unkeyed-1 = "<leader>gv";
          __unkeyed-2 = toggleDiffview;
          mode = "n";
          desc = "Toggle Diffview";
          silent = true;
        }
        {
          __unkeyed-1 = "<leader>gvh";
          __unkeyed-2 = "<CMD>DiffviewFileHistory %<CR>";
          mode = "n";
          desc = "Diffview current file history";
          silent = true;
        }
        {
          __unkeyed-1 = "<leader>gH";
          __unkeyed-2 = "<CMD>DiffviewFileHistory<CR>";
          mode = "n";
          desc = "Diffview repo history";
          silent = true;
        }
      ];
    };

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

  maps.n = {
    "<A-g>" = mkDiffviewMap "Toggle Diffview" " " toggleDiffview;
    "<leader>gv" = mkDiffviewMap "Toggle Diffview" " " toggleDiffview;
    "<leader>gvh" = mkDiffviewMap "Diffview current file history" " " "<CMD>DiffviewFileHistory %<CR>";
    "<leader>gH" = mkDiffviewMap "Diffview repo history" " " "<CMD>DiffviewFileHistory<CR>";
  };

  highlight = {
    DiffviewNormal.bg = "NONE";
    DiffviewFilePanelTitle.bold = true;
    DiffviewFilePanelCounter.bold = true;
  };
}
