{ pkgs, ... }:
{
  extraPlugins = [
    pkgs.vimPlugins.vim-suda
  ];

  globals = {
    suda_smart_edit = 1;
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>W";
      action.__raw = ''
        function()
          pcall(function()
            require("lz.n").trigger_load("vim-suda")
          end)
          vim.cmd("SudaWrite")
        end
      '';
      options = {
        desc = "Sudo write file";
        silent = true;
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>W";
      desc = "Sudo write file";
      icon = "󰌾 ";
    }
  ];
}
