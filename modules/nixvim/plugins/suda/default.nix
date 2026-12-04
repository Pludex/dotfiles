{ pkgs, ... }:
{
  extraPlugins = [
    pkgs.vimPlugins.vim-suda
  ];

  globals = {
    suda_smart_edit = 1;
  };

  maps.n = {
    "<leader>W" = {
      # Ensure vim-suda is loaded via lz.n before invoking SudaWrite
      desc = "Sudo write file";
      icon = "󰌾 ";
      action = {
        __raw = ''
          function()
            pcall(function()
              require("lz.n").trigger_load("vim-suda")
            end)
            vim.cmd("SudaWrite")
          end
        '';
      };
    };
  };
}
