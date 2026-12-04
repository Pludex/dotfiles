{
  plugins.mini.modules.splitjoin = {
    mappings = {
      toggle = "gS";
      split = "";
      join = "";
    };
  };

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "gS";
      desc = "Split or join block/args";
      icon = "󰤼 ";
      mode = "n";
    }
  ];
}
