let
  mkTroubleMap = cmd: desc: icon: {
    inherit desc icon;
    action = "<cmd>Trouble ${cmd}<cr>";
  };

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

    # Keep lazyLoad keys so lz-n triggers plugin loading on first press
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

  maps.n = {
    "<leader>xx" = mkTroubleMap "diagnostics toggle" "Workspace diagnostics" " ";
    "<leader>xb" = mkTroubleMap "diagnostics toggle filter.buf=0" "Buffer diagnostics" "󰈙 ";
    "<leader>xs" = mkTroubleMap "symbols toggle" "Symbols" "󰘧 ";
    "<leader>xr" = mkTroubleMap "lsp_references toggle" "LSP references" "󰌹 ";
    "<leader>xd" = mkTroubleMap "lsp_definitions toggle" "LSP definitions" "󰊕 ";
    "<leader>xl" = mkTroubleMap "loclist toggle" "Location list" "󰉍 ";
    "<leader>xq" = mkTroubleMap "qflist toggle" "Quickfix list" "󰁨 ";

    "]x" = {
      # Jump to the next Trouble entry while skipping group headers
      desc = "Next Trouble item";
      icon = "󰄼 ";
      action = {
        __raw = ''
          function()
            require("trouble").next({ skip_groups = true, jump = true })
          end
        '';
      };
    };
    "[x" = {
      # Jump to the previous Trouble entry while skipping group headers
      desc = "Previous Trouble item";
      icon = "󰄿 ";
      action = {
        __raw = ''
          function()
            require("trouble").prev({ skip_groups = true, jump = true })
          end
        '';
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
}
