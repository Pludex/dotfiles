{
  plugins.mini.modules.comment = {
    mappings = {
      comment = "<leader>/";
      comment_line = "<leader>/";
      comment_visual = "<leader>/";
      textobject = "<leader>/";
    };

    options = {
      ignore_blank_line = true;
    };
  };

  maps.n = {
    "<leader>/" = {
      # Owned by mini.comment linewise operator/toggle mapping
      desc = "Toggle comment";
      icon = "󰆈 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "comment"
        "mappings"
        "comment_line"
      ];
    };
  };

  maps.x = {
    "<leader>/" = {
      # Owned by mini.comment visual selection mapping
      desc = "Toggle comment";
      icon = "󰆈 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "comment"
        "mappings"
        "comment_visual"
      ];
    };
  };

  maps.o = {
    "<leader>/" = {
      # Owned by mini.comment textobject mapping for operator-pending mode
      desc = "Comment textobject";
      icon = "󰆈 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "comment"
        "mappings"
        "textobject"
      ];
    };
  };
}
