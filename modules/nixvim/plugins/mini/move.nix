{
  plugins.mini.modules.move = {
    mappings = {
      left = "<C-h>";
      right = "<C-l>";
      down = "<C-j>";
      up = "<C-k>";

      line_left = "<C-h>";
      line_right = "<C-l>";
      line_down = "<C-j>";
      line_up = "<C-k>";
    };

    options = {
      reindent_linewise = true;
    };
  };

  maps.n = {
    "<C-h>" = {
      # Owned by mini.move linewise left shift mapping
      desc = "Move left";
      icon = "󰁎 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "move"
        "mappings"
        "line_left"
      ];
    };
    "<C-j>" = {
      # Owned by mini.move linewise down shift mapping
      desc = "Move down";
      icon = "󰁅 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "move"
        "mappings"
        "line_down"
      ];
    };
    "<C-k>" = {
      # Owned by mini.move linewise up shift mapping
      desc = "Move up";
      icon = "󰁝 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "move"
        "mappings"
        "line_up"
      ];
    };
    "<C-l>" = {
      # Owned by mini.move linewise right shift mapping
      desc = "Move right";
      icon = "󰁕 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "move"
        "mappings"
        "line_right"
      ];
    };
  };

  maps.x = {
    "<C-h>" = {
      # Owned by mini.move visual selection left shift mapping
      desc = "Move left";
      icon = "󰁎 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "move"
        "mappings"
        "left"
      ];
    };
    "<C-j>" = {
      # Owned by mini.move visual selection down shift mapping
      desc = "Move down";
      icon = "󰁅 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "move"
        "mappings"
        "down"
      ];
    };
    "<C-k>" = {
      # Owned by mini.move visual selection up shift mapping
      desc = "Move up";
      icon = "󰁝 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "move"
        "mappings"
        "up"
      ];
    };
    "<C-l>" = {
      # Owned by mini.move visual selection right shift mapping
      desc = "Move right";
      icon = "󰁕 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "move"
        "mappings"
        "right"
      ];
    };
  };
}
