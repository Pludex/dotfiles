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
            return
          end

          local pos_cmd = ({
            [1] = "wincmd H",
            [2] = "wincmd J",
            [3] = "wincmd K",
            [4] = "wincmd L",
          })[term.id]

          if pos_cmd then
            vim.cmd(pos_cmd)
            if term.id == 1 or term.id == 4 then
              vim.api.nvim_win_set_width(term.window, 65)
            else
              vim.api.nvim_win_set_height(term.window, 16)
            end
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
      action = "<cmd>5ToggleTerm direction=float<cr>";
    };
    "<leader>tf" = {
      desc = "Float terminal";
      icon = " ";
      action = "<cmd>5ToggleTerm direction=float<cr>";
    };
    "<leader>th" = {
      desc = "Terminal left";
      icon = " ";
      action = "<cmd>1ToggleTerm size=65 direction=vertical<cr>";
    };
    "<leader>tj" = {
      desc = "Terminal bottom";
      icon = " ";
      action = "<cmd>2ToggleTerm size=16 direction=horizontal<cr>";
    };
    "<leader>tk" = {
      desc = "Terminal top";
      icon = " ";
      action = "<cmd>3ToggleTerm size=16 direction=horizontal<cr>";
    };
    "<leader>tl" = {
      desc = "Terminal right";
      icon = " ";
      action = "<cmd>4ToggleTerm size=65 direction=vertical<cr>";
    };
    "<leader>ts" = {
      desc = "Send line to terminal 1";
      icon = "󰒊 ";
      action = "<cmd>ToggleTermSendCurrentLine 1<cr>";
    };
  };

  maps.v = {
    "<leader>ts" = {
      desc = "Send selection to terminal 1";
      icon = "󰒊 ";
      action = "<cmd>ToggleTermSendVisualSelection 1<cr>";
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
