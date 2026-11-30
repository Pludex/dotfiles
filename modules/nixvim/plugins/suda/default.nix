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
      action = "<CMD>SudaWrite<CR>";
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
