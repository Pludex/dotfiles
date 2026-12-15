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
      # Bind <Esc> only inside a lazygit buffer so it exits LazyGit immediately
      event = [
        "TermOpen"
        "FileType"
        "BufEnter"
      ];
      callback.__raw = ''
        function(args)
          local buf = args.buf
          if not vim.api.nvim_buf_is_valid(buf) then
            return
          end
          local name = vim.api.nvim_buf_get_name(buf)
          if vim.bo[buf].filetype == "lazygit" or name:match("lazygit") then
            vim.keymap.set("t", "<Esc>", "<cmd>close<cr>", {
              buffer = buf,
              silent = true,
              desc = "Exit LazyGit immediately",
            })
          end
        end
      '';
    }
  ];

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
    "<leader>gL" = {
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
  };

  highlight = {
    LazyGitFloat.bg = "NONE";
    LazyGitBorder.bg = "NONE";
  };
}
