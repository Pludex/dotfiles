{
  plugins.mini.modules.surround = {
    mappings = {
      add = "sa";
      delete = "sd";
      find = "sf";
      find_left = "sF";
      highlight = "sh";
      replace = "sr";
      update_n_lines = "sn";
    };
  };

  maps.n = {
    "sa" = {
      # Owned by mini.surround operator mapping in normal mode
      desc = "Add surrounding";
      icon = "󰐕 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "surround"
        "mappings"
        "add"
      ];
    };
    "sd" = {
      desc = "Delete surrounding";
      icon = "󰍴 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "surround"
        "mappings"
        "delete"
      ];
    };
    "sr" = {
      desc = "Replace surrounding";
      icon = "󰑕 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "surround"
        "mappings"
        "replace"
      ];
    };
    "sf" = {
      desc = "Find surrounding right";
      icon = "󰍉 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "surround"
        "mappings"
        "find"
      ];
    };
    "sF" = {
      desc = "Find surrounding left";
      icon = "󰍉 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "surround"
        "mappings"
        "find_left"
      ];
    };
    "sh" = {
      desc = "Highlight surrounding";
      icon = "󰸱 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "surround"
        "mappings"
        "highlight"
      ];
    };
    "sn" = {
      desc = "Update n_lines surrounding";
      icon = "󰕌 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "surround"
        "mappings"
        "update_n_lines"
      ];
    };
  };

  maps.x = {
    "sa" = {
      # Owned by mini.surround visual selection mapping
      desc = "Add surrounding";
      icon = "󰐕 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "surround"
        "mappings"
        "add"
      ];
    };
  };
}
