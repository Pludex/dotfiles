{
  plugins.yazi = {
    enable = true;
    settings = {
      open_for_directories = true;
      floating_window_scaling_factor = 0.9;
      yazi_floating_window_winblend = 0;
      keymaps = {
        open_file_in_vertical_split = "<c-l>";
        open_file_in_horizontal_split = "<c-j>";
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
            end, { buffer = buf })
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
      action = "<cmd>Yazi<cr>";
      options.desc = "Open yazi";
    }
  ];

  extraConfigLua = ''
    vim.api.nvim_set_hl(0, "YaziFloat", { bg = "NONE" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE" })
    vim.api.nvim_set_hl(0, "FloatBorder", { bg = "NONE" })
  '';
}
