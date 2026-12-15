{
  plugins.gitsigns = {
    enable = true;

    settings = {
      signcolumn = true;
      numhl = false;
      linehl = false;
      word_diff = false;
      attach_to_untracked = true;

      current_line_blame = true;
      current_line_blame_opts = {
        virt_text = true;
        virt_text_pos = "eol";
        delay = 350;
        ignore_whitespace = false;
      };
      current_line_blame_formatter = "  <author>, <author_time:%R> • <summary>";

      signs = {
        add = {
          text = "┃";
        };
        change = {
          text = "┃";
        };
        delete = {
          text = "▁";
        };
        topdelete = {
          text = "▔";
        };
        changedelete = {
          text = "┃";
        };
        untracked = {
          text = "┆";
        };
      };

      signs_staged_enable = true;
      signs_staged = {
        add = {
          text = "┃";
        };
        change = {
          text = "┃";
        };
        delete = {
          text = "▁";
        };
        topdelete = {
          text = "▔";
        };
        changedelete = {
          text = "┃";
        };
      };

      preview_config = {
        border = "rounded";
        style = "minimal";
        relative = "cursor";
        row = 0;
        col = 1;
      };
    };
  };

  maps.n = {
    "]h" = {
      desc = "Next Git hunk";
      icon = "󰒭 ";
      action = "<CMD>Gitsigns next_hunk<CR>";
      opts.silent = true;
    };
    "[h" = {
      desc = "Previous Git hunk";
      icon = "󰒮 ";
      action = "<CMD>Gitsigns prev_hunk<CR>";
      opts.silent = true;
    };
    "<leader>ghp" = {
      desc = "Preview hunk inline";
      icon = " ";
      action = "<CMD>Gitsigns preview_hunk_inline<CR>";
      opts.silent = true;
    };
    "<leader>ghr" = {
      desc = "Reset hunk";
      icon = " ";
      action = "<CMD>Gitsigns reset_hunk<CR>";
      opts.silent = true;
    };
    "<leader>ghs" = {
      desc = "Stage hunk";
      icon = " ";
      action = "<CMD>Gitsigns stage_hunk<CR>";
      opts.silent = true;
    };
    "<leader>gb" = {
      desc = "Blame line popup";
      icon = " ";
      action = "<CMD>Gitsigns blame_line<CR>";
      opts.silent = true;
    };
    "<leader>gdd" = {
      desc = "Diff this file";
      icon = " ";
      action = "<CMD>Gitsigns diffthis<CR>";
      opts.silent = true;
    };
  };

  highlight = {
    GitSignsAdd.bg = "NONE";
    GitSignsChange.bg = "NONE";
    GitSignsDelete.bg = "NONE";
    GitSignsTopdelete.bg = "NONE";
    GitSignsChangedelete.bg = "NONE";
    GitSignsUntracked.bg = "NONE";
    GitSignsCurrentLineBlame = {
      fg = "#6c7086";
      bg = "NONE";
      italic = true;
    };
  };
}
