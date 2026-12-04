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

  maps.n = {
    "[i" = {
      # Jump to the top line of the current indentation scope
      desc = "Jump to top of indent scope";
      icon = "󰄿 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "indentscope"
        "mappings"
        "goto_top"
      ];
    };
    "]i" = {
      # Jump to the bottom line of the current indentation scope
      desc = "Jump to bottom of indent scope";
      icon = "󰄼 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "indentscope"
        "mappings"
        "goto_bottom"
      ];
    };
  };

  maps.o = {
    "ii" = {
      # Inner indentation scope textobject for operator-pending mode
      desc = "Inner indent scope";
      icon = "󰉺 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "indentscope"
        "mappings"
        "object_scope"
      ];
    };
    "ai" = {
      # Outer indentation scope textobject including border lines
      desc = "Around indent scope (with border)";
      icon = "󰉺 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "indentscope"
        "mappings"
        "object_scope_with_border"
      ];
    };
  };

  maps.x = {
    "ii" = {
      # Inner indentation scope selection in visual mode
      desc = "Inner indent scope";
      icon = "󰉺 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "indentscope"
        "mappings"
        "object_scope"
      ];
    };
    "ai" = {
      # Outer indentation scope selection including border lines in visual mode
      desc = "Around indent scope (with border)";
      icon = "󰉺 ";
      managedBy = [
        "plugins"
        "mini"
        "modules"
        "indentscope"
        "mappings"
        "object_scope_with_border"
      ];
    };
  };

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
