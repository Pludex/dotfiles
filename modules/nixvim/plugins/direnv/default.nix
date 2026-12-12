{
  plugins.direnv = {
    enable = true;

    lazyLoad.settings.cmd = [
      "DirenvExport"
      "DirenvAllow"
      "DirenvDeny"
      "DirenvReload"
      "DirenvEdit"
    ];

    settings = {
      auto = 1;
      silent_load = 1;
      edit_mode = "edit";
    };
  };

  maps.n = {
    "<leader>ue" = null;
    "<leader>uea" = {
      desc = "Allow direnv (.envrc)";
      icon = "󰏗 ";
      action = "<CMD>DirenvAllow<CR>";
      opts.silent = true;
    };
    "<leader>ued" = {
      desc = "Deny direnv (.envrc)";
      icon = "󰌾 ";
      action = "<CMD>DirenvDeny<CR>";
      opts.silent = true;
    };
    "<leader>uee" = {
      desc = "Edit .envrc";
      icon = " ";
      action = "<CMD>DirenvEdit<CR>";
      opts.silent = true;
    };
    "<leader>uer" = {
      desc = "Reload direnv";
      icon = "󰑓 ";
      action = "<CMD>DirenvReload<CR>";
      opts.silent = true;
    };
  };
}

