{
  plugins.yazi = {
    enable = true;

    settings = {
      open_for_directories = true;
      floating_window_scaling_factor = 0.88;
      yazi_floating_window_winblend = 0;
      yazi_floating_window_border = "rounded";

      keymaps = {
        open_file_in_vertical_split = "<c-l>";
        open_file_in_horizontal_split = "<c-j>";
        grep_in_directory = "<c-g>";
        replace_in_directory = "<c-r>";
        cycle_open_buffers = "<tab>";
        copy_relative_path = "<c-y>";
        send_to_quickfix_list = "<c-q>";
      };

      hooks.yazi_opened.__raw = ''
        function(_, buf)
          local function map(key, option, value, action)
            vim.keymap.set("t", key, function()
              local old = vim.o[option]
              vim.o[option] = value
              vim.api.nvim_create_autocmd("BufWinEnter", {
                once = true,
                callback = function()
                  vim.schedule(function() vim.o[option] = old end)
                end,
              })
              vim.api.nvim_feedkeys(vim.keycode(action), "mt", false)
            end, { buffer = buf, silent = true })
          end

          map("<c-h>", "splitright", false, "<c-v>")
          map("<c-l>", "splitright", true, "<c-v>")
          map("<c-k>", "splitbelow", false, "<c-x>")
          map("<c-j>", "splitbelow", true, "<c-x>")
        end
      '';
    };
  };

  keymaps = [
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>e";
      action = "<CMD>Yazi<CR>";
      options = {
        desc = "Open Yazi (current file)";
        silent = true;
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>E";
      action = "<CMD>Yazi cwd<CR>";
      options = {
        desc = "Open Yazi (cwd)";
        silent = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>e";
      desc = "Open Yazi (current file)";
      icon = "󰇥 ";
    }
    {
      __unkeyed-1 = "<leader>E";
      desc = "Open Yazi (cwd)";
      icon = "󰉋 ";
    }
  ];

  highlight = {
    YaziFloat = {
      bg = "NONE";
    };
    YaziFloatBorder = {
      bg = "NONE";
    };
  };
}
