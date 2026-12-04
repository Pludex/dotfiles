{
  plugins.mini.modules.splitjoin = {
    mappings = {
      # Keep single toggle mapping active and disable separate split/join keys
      toggle = "gS";
      split = "";
      join = "";
    };
  };

  maps.n = {
    "gS" = {
      # Owned by mini.splitjoin toggle mapping
      desc = "Split or join block/args";
      icon = "󰤼 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "splitjoin"
        "mappings"
        "toggle"
      ];
    };
  };
}
