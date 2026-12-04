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

  autoCmd = [
    {
      event = [ "FileType" ];
      pattern = [ "lazygit" ];
      callback.__raw = ''
        function(ev)
          -- Override global terminal <Esc> mapping so lazygit handles <Esc> directly
          vim.keymap.set("t", "<Esc>", "<Esc>", {
            buffer = ev.buf,
            noremap = true,
            silent = true,
            desc = "Pass Esc to LazyGit",
          })
        end
      '';
    }
  ];

  maps.n = {
    "<C-;>" = {
      desc = "LazyGit";
      icon = "󰊢 ";
      action = "<CMD>LazyGit<CR>";
    };
    "<leader>gg" = {
      desc = "LazyGit";
      icon = "󰊢 ";
      action = "<CMD>LazyGit<CR>";
    };
    "<leader>gf" = {
      desc = "Current file history";
      icon = "󰋚 ";
      action = "<CMD>LazyGitFilterCurrentFile<CR>";
    };
    "<leader>gc" = {
      desc = "Project commits";
      icon = " ";
      action = "<CMD>LazyGitFilter<CR>";
    };
  };

  maps.t = {
    "<C-;>" = {
      # Send 'q' into the lazygit terminal buffer to exit cleanly
      desc = "Close LazyGit";
      icon = "󰅖 ";
      action = "q";
    };
  };

  highlight = {
    LazyGitFloat.bg = "NONE";
    LazyGitBorder.bg = "NONE";
  };
}
