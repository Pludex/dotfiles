{
  plugins.mini = {
    enable = true;

    modules.indentscope = {
      symbol = "│";

      draw = {
        delay = 50;
        animation.__raw = ''
          require("mini.indentscope").gen_animation.quadratic({
            easing = "out",
            duration = 140,
            unit = "total",
          })
        '';
        predicate.__raw = ''
          function(scope)
            return not scope.body.is_incomplete
          end
        '';
        priority = 2;
      };

      mappings = {
        object_scope = "ii";
        object_scope_with_border = "ai";
        goto_top = "[i";
        goto_bottom = "]i";
      };

      options = {
        border = "both";
        indent_at_cursor = true;
        n_lines = 10000;
        try_as_border = true;
      };
    };
  };

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "ii";
      desc = "Inner indent scope";
      icon = "󰉺 ";
      mode = [
        "o"
        "x"
      ];
    }
    {
      __unkeyed-1 = "ai";
      desc = "Around indent scope (with border)";
      icon = "󰉺 ";
      mode = [
        "o"
        "x"
      ];
    }
    {
      __unkeyed-1 = "[i";
      desc = "Jump to top of indent scope";
      icon = "󰄿 ";
      mode = "n";
    }
    {
      __unkeyed-1 = "]i";
      desc = "Jump to bottom of indent scope";
      icon = "󰄼 ";
      mode = "n";
    }
  ];

  # Disable indentscope in non-code buffers (dashboards, terminals, popups, file trees)
  autoCmd = [
    {
      event = [ "FileType" ];
      pattern = [
        "help"
        "alpha"
        "dashboard"
        "snacks_dashboard"
        "neo-tree"
        "NvimTree"
        "Trouble"
        "trouble"
        "lazy"
        "mason"
        "notify"
        "noice"
        "terminal"
        "toggleterm"
        "snacks_terminal"
        "snacks_notif"
        "qf"
      ];
      callback.__raw = ''
        function()
          vim.b.miniindentscope_disable = true
        end
      '';
    }
  ];

  highlight = {
    MiniIndentscopeSymbol.link = "Function";
    MiniIndentscopeSymbolOff.link = "Comment";
  };
}
