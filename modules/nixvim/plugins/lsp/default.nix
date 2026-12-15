let
  mkLspMap =
    subTable: key: desc: icon: extra:
    {
      action = null;
      inherit desc icon;
      managedBy = [
        "plugins"
        "lsp"
        "keymaps"
        subTable
        key
      ];
    }
    // extra;
in
{
  plugins.lsp = {
    enable = true;
    inlayHints = true;

    keymaps = {
      silent = true;

      lspBuf = {
        "gd" = {
          action = "definition";
          desc = "Goto definition";
        };
        "gD" = {
          action = "declaration";
          desc = "Goto declaration";
        };
        "gi" = {
          action = "implementation";
          desc = "Goto implementation";
        };
        # Use "gy" instead of "gt" to keep native Vim next-tab motion intact
        "gy" = {
          action = "type_definition";
          desc = "Goto type definition";
        };
        "gr" = {
          action = "references";
          desc = "Goto references";
        };
        "K" = {
          action = "hover";
          desc = "Hover documentation";
        };
        "<F2>" = {
          action = "rename";
          desc = "Rename symbol";
        };
        "<leader>cr" = {
          action = "rename";
          desc = "Rename symbol";
        };
        "<F4>" = {
          action = "code_action";
          desc = "Code action";
        };
        "<leader>ca" = {
          action = "code_action";
          desc = "Code action";
        };
      };

      diagnostic = {
        "[d" = {
          action = "goto_prev";
          desc = "Prev diagnostic";
        };
        "]d" = {
          action = "goto_next";
          desc = "Next diagnostic";
        };
        "gl" = {
          action = "open_float";
          desc = "Line diagnostics";
        };
      };
    };
  };

  maps.n = {
    "gd" = mkLspMap "lspBuf" "gd" "Goto definition" "󰆦 " { };
    "gD" = mkLspMap "lspBuf" "gD" "Goto declaration" "󰆦 " { };
    "gi" = mkLspMap "lspBuf" "gi" "Goto implementation" "󰡱 " { };
    # Tracked alongside native motions so type-definition lookup stays registered
    "gy" = mkLspMap "lspBuf" "gy" "Goto type definition" "󰜁 " { };
    "gr" = mkLspMap "lspBuf" "gr" "Goto references" "󰈇 " { };
    "K" = mkLspMap "lspBuf" "K" "Hover documentation" "󰋖 " { hidden = true; };
    "<F2>" = mkLspMap "lspBuf" "<F2>" "Rename symbol" "󰑕 " { hidden = true; };
    "<leader>cr" = mkLspMap "lspBuf" "<leader>cr" "Rename symbol" "󰑕 " { };
    "<F4>" = mkLspMap "lspBuf" "<F4>" "Code action" "󰌵 " { hidden = true; };
    "<leader>ca" = mkLspMap "lspBuf" "<leader>ca" "Code action" "󰌵 " { };
    "[d" = mkLspMap "diagnostic" "[d" "Prev diagnostic" "󰒮 " { };
    "]d" = mkLspMap "diagnostic" "]d" "Next diagnostic" "󰒭 " { };
    "gl" = mkLspMap "diagnostic" "gl" "Line diagnostics" "󰍉 " { };
  };
}
