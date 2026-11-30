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

  keymaps = [
    {
      mode = "n";
      key = "]h";
      action = "<CMD>Gitsigns next_hunk<CR>";
      options = {
        desc = "Next Git hunk";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "[h";
      action = "<CMD>Gitsigns prev_hunk<CR>";
      options = {
        desc = "Prev Git hunk";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gp";
      action = "<CMD>Gitsigns preview_hunk_inline<CR>";
      options = {
        desc = "Preview hunk inline";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gr";
      action = "<CMD>Gitsigns reset_hunk<CR>";
      options = {
        desc = "Reset hunk";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gs";
      action = "<CMD>Gitsigns stage_hunk<CR>";
      options = {
        desc = "Stage hunk";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gb";
      action = "<CMD>Gitsigns blame_line<CR>";
      options = {
        desc = "Blame line popup";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gd";
      action = "<CMD>Gitsigns diffthis<CR>";
      options = {
        desc = "Diff this file";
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
      __unkeyed-1 = "<leader>gp";
      desc = "Preview hunk inline";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>gr";
      desc = "Reset hunk";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>gs";
      desc = "Stage hunk";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>gb";
      desc = "Blame line popup";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>gd";
      desc = "Diff this file";
      icon = " ";
    }
  ];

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
