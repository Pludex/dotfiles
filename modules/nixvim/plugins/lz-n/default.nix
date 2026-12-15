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

  maps.n = {
    "<leader>ul" = {
      # Open the lz-n status buffer to inspect loaded and pending lazy plugins
      desc = "Inspect lz-n lazy-loaded plugins";
      icon = "󱐋 ";
      action = "<CMD>LzN<CR>";
      opts.silent = true;
    };
  };
}
