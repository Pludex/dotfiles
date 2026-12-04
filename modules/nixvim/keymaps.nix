{ lib, ... }:
let
  tabKeys = [
    "1"
    "2"
    "3"
    "4"
    "5"
    "6"
    "7"
    "8"
  ];

  winNums = [
    "1"
    "2"
    "3"
    "4"
  ];

  winIcons = {
    "1" = "󰎤 ";
    "2" = "󰎧 ";
    "3" = "󰎪 ";
    "4" = "󰎭 ";
  };

  mapk =
    action: desc: extra:
    {
      inherit action desc;
      opts = {
        silent = true;
      }
      // (extra.opts or { });
    }
    // lib.optionalAttrs (extra ? icon) { inherit (extra) icon; };

  mapr =
    rawAction: desc: extra:
    {
      action.__raw = rawAction;
      inherit desc;
      opts = {
        silent = true;
      }
      // (extra.opts or { });
    }
    // lib.optionalAttrs (extra ? icon) { inherit (extra) icon; };

  resize = dir: cmd: ''
    function()
      local grow = vim.fn.winnr("${dir}") ~= vim.fn.winnr()
      vim.cmd("${cmd} " .. (grow and "+2" or "-2"))
    end
  '';

  tabMaps = lib.listToAttrs (
    lib.imap1 (i: k: {
      name = "<A-${k}>";
      value = mapk "<CMD>tabnext ${toString i}<CR>" "Go to tab ${toString i}" { };
    }) tabKeys
  );

  winMaps = lib.listToAttrs (
    map (n: {
      name = "<leader>w${n}";
      value = mapk "<cmd>${n}wincmd w<CR>" "Focus window ${n}" {
        icon = winIcons.${n};
      };
    }) winNums
  );
in
{
  maps = {
    n = {
      # Copy / Cut / Paste
      "<C-c>" = mapk ''"+yy'' "Copy current line to system clipboard" { };
      "<C-x>" = mapk ''"+dd'' "Cut current line to system clipboard" { };
      "<C-v>" = mapk ''"+p'' "Paste from system clipboard" { };

      # Black-hole delete / clear highlight
      "x" = {
        action = ''"_x'';
        desc = "Delete char into black hole";
        opts = {
          silent = false;
        };
      };
      "<leader>d" = mapk ''"_d'' "Delete without copying to clipboard" {
        icon = "󰆴 ";
      };
      "<Esc>" = mapk "<cmd>nohlsearch<CR>" "Clear search highlight" { };

      # Undo / redo / buffer / tab
      "<A-e>" = mapk "<CMD>undo<CR>" "Undo changes safely" { };
      "<A-r>" = mapk "<CMD>redo<CR>" "Redo changes safely" { };
      "<A-f>" = mapk "<CMD>bnext<CR>" "Next buffer" { };
      "<A-d>" = mapk "<CMD>bprevious<CR>" "Previous buffer" { };
      "<A-s>" = mapk "<CMD>bdelete<CR>" "Close current buffer/tab" { };
      "<A-a>" = mapk "<CMD>tabnew<CR>" "New tab" { };

      # Windows group & actions
      "<leader>w" = {
        action = null;
        desc = "Windows";
        icon = " ";
      };
      "<leader>w\\" =
        mapk ''<cmd>vsplit<CR><cmd>lua Snacks.picker({ source = "files" })<CR>''
          "Vertical split & find file"
          { icon = " "; };
      "<leader>w_" =
        mapk ''<cmd>split<CR><cmd>lua Snacks.picker({ source = "files" })<CR>''
          "Horizontal split & find file"
          { icon = " "; };

      "<A-h>" = mapk "<cmd>wincmd h<CR>" "Focus window left" { };
      "<A-j>" = mapk "<cmd>wincmd j<CR>" "Focus window down" { };
      "<A-k>" = mapk "<cmd>wincmd k<CR>" "Focus window up" { };
      "<A-l>" = mapk "<cmd>wincmd l<CR>" "Focus window right" { };

      "<A-S-h>" = mapk "<cmd>wincmd H<CR>" "Move window left" { };
      "<A-S-j>" = mapk "<cmd>wincmd J<CR>" "Move window down" { };
      "<A-S-k>" = mapk "<cmd>wincmd K<CR>" "Move window up" { };
      "<A-S-l>" = mapk "<cmd>wincmd L<CR>" "Move window right" { };

      "<C-A-h>" = mapr (resize "h" "vertical resize") "Resize window left" { };
      "<C-A-l>" = mapr (resize "l" "vertical resize") "Resize window right" { };
      "<C-A-j>" = mapr (resize "j" "resize") "Resize window down" { };
      "<C-A-k>" = mapr (resize "k" "resize") "Resize window up" { };
    }
    // tabMaps
    // winMaps;

    v = {
      "<C-c>" = mapk ''"+y'' "Copy selection to system clipboard" { };
      "<C-x>" = mapk ''"+d'' "Cut selection to system clipboard" { };
      "<C-v>" = mapk ''"_d"+P'' "Paste and replace selection" { };
      "x" = {
        action = ''"_x'';
        desc = "Delete char into black hole";
        opts = {
          silent = false;
        };
      };
      "<leader>d" = mapk ''"_d'' "Delete without copying to clipboard" {
        icon = "󰆴 ";
      };
    };

    i = {
      "<C-c>" = mapk ''<C-o>"+yy'' "Copy current line to system clipboard in insert mode" { };
      "<C-x>" = mapk ''<C-o>"+dd'' "Cut current line to system clipboard in insert mode" { };
      "<C-v>" = mapk "<C-r><C-o>+" "Paste from system clipboard in insert mode" { };
      "<C-BS>" = mapk "<C-w>" "Delete inner word with Ctrl+Backspace" { };
    };

    c = {
      "<C-c>" = mapr ''
        function()
          -- Copy current cmdline text directly since visual selection does not exist in cmdline
          vim.fn.setreg("+", vim.fn.getcmdline())
        end
      '' "Copy command line to system clipboard" { };
      "<C-v>" = mapk "<C-r>+" "Paste from system clipboard in command mode" {
        opts = {
          silent = false;
        };
      };
      "<C-BS>" = mapk "<C-w>" "Delete inner word with Ctrl+Backspace" { };
    };

    t = {
      "<C-v>" = mapk ''<C-\><C-n>"+pi'' "Paste from system clipboard in terminal mode" { };
    };
  };
}
