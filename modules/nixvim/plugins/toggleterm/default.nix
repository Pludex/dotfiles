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

  plugins.which-key = {
    enable = true;
    settings.spec = [
      {
        __unkeyed-1 = "<leader>t";
        group = "Terminal FX";
        icon = {
          icon = "󰆍";
          color = "cyan";
        };
      }
      {
        __unkeyed-1 = "<leader>tf";
        __unkeyed-2 = "<cmd>ToggleTerm direction=float<cr>";
        desc = "Float terminal";
        icon = {
          icon = "";
          color = "purple";
        };
      }
      {
        __unkeyed-1 = "<leader>th";
        __unkeyed-2 = "<cmd>ToggleTerm size=16 direction=horizontal<cr>";
        desc = "Horizontal drawer";
        icon = {
          icon = "";
          color = "blue";
        };
      }
      {
        __unkeyed-1 = "<leader>tv";
        __unkeyed-2 = "<cmd>ToggleTerm size=65 direction=vertical<cr>";
        desc = "Vertical split";
        icon = {
          icon = "";
          color = "green";
        };
      }
      {
        __unkeyed-1 = "t";
        desc = "Float terminal";
        mode = "n";
        icon = {
          icon = "";
          color = "purple";
        };
      }
      {
        __unkeyed-1 = "<C-t>";
        desc = "Toggle float terminal";
        mode = [
          "n"
          "t"
        ];
      }
    ];
  };

  keymaps = [
    {
      mode = "n";
      key = "t";
      action = "<cmd>ToggleTerm direction=float<cr>";
      options = {
        silent = true;
        desc = "Open float terminal";
      };
    }
    {
      mode = "t";
      key = "<Esc>";
      action = "<C-\\><C-n>";
      options = {
        silent = true;
        desc = "Exit terminal insert mode to normal mode";
      };
    }
  ];
}
