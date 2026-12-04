{
  plugins.toggleterm = {
    enable = true;

    settings = {
      # <A-Space> collides with OS/WM/IME shortcuts; <C-t> works reliably in both normal and terminal modes
      open_mapping = "[[<C-t>]]";
      direction = "float";
      start_in_insert = true;
      persist_size = true;
      shade_terminals = false;
      close_on_exit = true;

      on_open.__raw = ''
        function(term)
          if term.direction == "float" then
            vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", {
              buffer = term.bufnr,
              silent = true,
              desc = "Close float terminal",
            })
          end
        end
      '';

      highlights = {
        Normal = {
          link = "NormalFloat";
        };
        NormalFloat = {
          link = "NormalFloat";
        };
        # Link to FloatTitle so the border stays distinct over semi-transparent backgrounds
        FloatBorder = {
          link = "FloatTitle";
        };
      };

      float_opts = {
        border = "rounded";
        winblend = 12;
        title_pos = "center";
        # Recomputed dynamically on open so resizing or layout shifts keep the float centered
        width.__raw = ''
          function()
            return math.floor(vim.o.columns * 0.82)
          end
        '';
        height.__raw = ''
          function()
            return math.floor(vim.o.lines * 0.78)
          end
        '';
      };
    };
  };

  maps.n = {
    "<C-t>" = {
      # Owned by toggleterm open_mapping option
      desc = "Toggle float terminal";
      icon = "󰆍 ";
      managedBy = [
        "plugins"
        "toggleterm"
        "settings"
        "open_mapping"
      ];
    };
    "t" = {
      # Quick single-key launch for floating terminal in normal mode
      desc = "Float terminal";
      icon = " ";
      action = "<cmd>ToggleTerm direction=float<cr>";
    };
    "<leader>tf" = {
      desc = "Float terminal";
      icon = " ";
      action = "<cmd>ToggleTerm direction=float<cr>";
    };
    "<leader>th" = {
      desc = "Horizontal drawer";
      icon = " ";
      action = "<cmd>ToggleTerm size=16 direction=horizontal<cr>";
    };
    "<leader>tv" = {
      desc = "Vertical split";
      icon = " ";
      action = "<cmd>ToggleTerm size=65 direction=vertical<cr>";
    };
  };

  maps.t = {
    "<C-t>" = {
      # Owned by toggleterm open_mapping option in terminal mode
      desc = "Toggle float terminal";
      icon = "󰆍 ";
      managedBy = [
        "plugins"
        "toggleterm"
        "settings"
        "open_mapping"
      ];
    };
    "<Esc>" = {
      # Return to terminal normal mode instead of passing Esc into the shell
      desc = "Exit terminal insert mode to normal mode";
      icon = "󰌑 ";
      action = "<C-\\><C-n>";
    };
  };
}
