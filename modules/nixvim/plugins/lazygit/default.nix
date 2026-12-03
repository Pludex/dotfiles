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

  keymaps = [
    {
      mode = "n";
      key = "<C-;>";
      action = "<CMD>LazyGit<CR>";
      options = {
        desc = "LazyGit";
        silent = true;
      };
    }
    {
      mode = "t";
      key = "<C-;>";
      action = "q";
      options = {
        desc = "Close LazyGit";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gg";
      action = "<CMD>LazyGit<CR>";
      options = {
        desc = "LazyGit";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gf";
      action = "<CMD>LazyGitFilterCurrentFile<CR>";
      options = {
        desc = "LazyGit current file history";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gc";
      action = "<CMD>LazyGitFilter<CR>";
      options = {
        desc = "LazyGit commits";
        silent = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>g";
      group = "Git";
      icon = "󰊢 ";
    }
    {
      __unkeyed-1 = "<leader>gg";
      desc = "LazyGit";
      icon = "󰊢 ";
    }
    {
      __unkeyed-1 = "<leader>gf";
      desc = "Current file history";
      icon = "󰋚 ";
    }
    {
      __unkeyed-1 = "<leader>gc";
      desc = "Project commits";
      icon = " ";
    }
  ];

  highlight = {
    LazyGitFloat.bg = "NONE";
    LazyGitBorder.bg = "NONE";
  };
}
