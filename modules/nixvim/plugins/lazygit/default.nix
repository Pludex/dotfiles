{ pkgs, ... }:
{
  extraPackages = with pkgs; [ lazygit ];

  plugins.lazygit = {
    enable = true;

    settings = {
      floating_window_winblend = 0;
      floating_window_scaling_factor = 0.88;
      floating_window_border_chars = [
        "╭"
        "─"
        "╮"
        "│"
        "╯"
        "─"
        "╰"
        "│"
      ];
      floating_window_use_plenary = 0;
      use_neovim_remote = 1;
      use_custom_config_file_path = 1;
    };
  };

  maps.n = {
    "<C-;>" = {
      desc = "LazyGit";
      icon = "󰊢 ";
      action = "<CMD>LazyGit<CR>";
      opts.silent = true;
    };
    "<leader>gg" = {
      desc = "LazyGit";
      icon = "󰊢 ";
      action = "<CMD>LazyGit<CR>";
      opts.silent = true;
    };
    "<leader>gf" = {
      desc = "Current file history";
      icon = "󰋚 ";
      action = "<CMD>LazyGitFilterCurrentFile<CR>";
      opts.silent = true;
    };
    "<leader>gc" = {
      desc = "Project commits";
      icon = " ";
      action = "<CMD>LazyGitFilter<CR>";
      opts.silent = true;
    };
  };

  maps.t = {
    "<C-;>" = {
      # Send 'q' into the lazygit terminal buffer to exit cleanly
      desc = "Close LazyGit";
      icon = "󰅖 ";
      action = "q";
      opts.silent = true;
    };
    "<Esc>" = {
      # Pass Esc directly to lazygit when inside a lazygit terminal buffer
      desc = "Pass Esc to LazyGit";
      action.__raw = ''
        function()
          if vim.bo.filetype == "lazygit" then
            return "<Esc>"
          end
          return vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true)
        end
      '';
      opts = {
        expr = true;
        silent = true;
      };
    };
  };

  highlight = {
    LazyGitFloat.bg = "NONE";
    LazyGitBorder.bg = "NONE";
  };
}
