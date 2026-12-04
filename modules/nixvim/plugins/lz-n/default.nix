{
  plugins.lz-n = {
    enable = true;

    # Optional debug and performance telemetry
    settings = {
      load.__raw = ''
        function(name)
          vim.cmd.packadd(name)
        end
      '';
    };
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>pl";
      action = "<CMD>LzN<CR>";
      options = {
        silent = true;
        desc = "Inspect lz-n lazy-loaded plugins";
      };
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>p";
      group = "Plugins / Packages";
      icon = "󰏗 ";
    }
    {
      __unkeyed-1 = "<leader>pl";
      desc = "Inspect lz-n status";
      icon = "󱐋 ";
    }
  ];
}
