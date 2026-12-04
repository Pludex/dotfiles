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

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>/";
      desc = "Toggle comment";
      icon = "󰆈 ";
      mode = [
        "n"
        "x"
        "o"
      ];
    }
  ];
}
