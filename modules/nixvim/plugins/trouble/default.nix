let
  mkTroubleKey = key: cmd: desc: {
    __unkeyed-1 = key;
    __unkeyed-2 = "<cmd>Trouble ${cmd}<cr>";
    mode = "n";
    silent = true;
    inherit desc;
  };

  floatWin = {
    type = "float";
    relative = "editor";
    border = "rounded";
    position = [
      0.5
      0.5
    ];
    size = {
      width = 0.65;
      height = 0.65;
    };
    zindex = 200;
    wo.winblend = 0;
  };
in
{
  plugins.web-devicons.enable = true;

  plugins.trouble = {
    enable = true;

    lazyLoad.settings = {
      cmd = [ "Trouble" ];

      keys = [
        (mkTroubleKey "<leader>xx" "diagnostics toggle" "Workspace diagnostics")
        (mkTroubleKey "<leader>xb" "diagnostics toggle filter.buf=0" "Buffer diagnostics")
        (mkTroubleKey "<leader>xs" "symbols toggle" "Symbols")
        (mkTroubleKey "<leader>xr" "lsp_references toggle" "LSP references")
        (mkTroubleKey "<leader>xd" "lsp_definitions toggle" "LSP definitions")
        (mkTroubleKey "<leader>xl" "loclist toggle" "Location list")
        (mkTroubleKey "<leader>xq" "qflist toggle" "Quickfix list")

        {
          __unkeyed-1 = "]x";
          __unkeyed-2.__raw = ''
            function()
              require("trouble").next({ skip_groups = true, jump = true })
            end
          '';
          mode = "n";
          desc = "Next Trouble item";
        }
        {
          __unkeyed-1 = "[x";
          __unkeyed-2.__raw = ''
            function()
              require("trouble").prev({ skip_groups = true, jump = true })
            end
          '';
          mode = "n";
          desc = "Previous Trouble item";
        }
      ];
    };

    settings = {
      focus = true;
      auto_close = true;
      auto_preview = true;
      auto_refresh = true;
      follow = true;
      indent_guides = true;
      multiline = true;
      warn_no_results = false;
      open_no_results = true;

      win = floatWin;

      preview = {
        type = "float";
        relative = "editor";
        border = "rounded";
        title = " Preview ";
        title_pos = "center";
        position = [
          0
          (-2)
        ];
        size = {
          width = 0.42;
          height = 0.36;
        };
        zindex = 200;
        wo.winblend = 0;
      };

      modes = {
        symbols = {
          focus = false;
          win = {
            type = "float";
            relative = "editor";
            border = "rounded";
            position = [
              1
              (-2)
            ];
            size = {
              width = 0.32;
              height = 0.85;
            };
            zindex = 200;
            wo.winblend = 0;
          };
        };
      };

      keys = {
        "q" = "close";
        "<esc>" = "close";
        "<cr>" = "jump_close";
        "<2-leftmouse>" = "jump_close";
        "o" = "jump";
        "p" = "preview";
      };
    };
  };

  highlight = {
    TroubleNormal = {
      bg = "NONE";
    };
    TroubleNormalNC = {
      bg = "NONE";
    };
    TroubleIndent = {
      fg = "#6c7086";
      bg = "NONE";
    };
    TroublePos = {
      fg = "#6c7086";
      bg = "NONE";
    };
    TroubleCount = {
      bg = "NONE";
    };
  };

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>x";
      group = "Diagnostics / Trouble";
      icon = "󰒡 ";
    }
    {
      __unkeyed-1 = "<leader>xx";
      desc = "Workspace diagnostics";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>xb";
      desc = "Buffer diagnostics";
      icon = "󰈙 ";
    }
    {
      __unkeyed-1 = "<leader>xs";
      desc = "Symbols";
      icon = "󰘧 ";
    }
    {
      __unkeyed-1 = "<leader>xr";
      desc = "LSP references";
      icon = "󰌹 ";
    }
    {
      __unkeyed-1 = "<leader>xd";
      desc = "LSP definitions";
      icon = "󰊕 ";
    }
    {
      __unkeyed-1 = "<leader>xl";
      desc = "Location list";
      icon = "󰉍 ";
    }
    {
      __unkeyed-1 = "<leader>xq";
      desc = "Quickfix list";
      icon = "󰁨 ";
    }
  ];
}
