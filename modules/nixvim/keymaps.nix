{ lib, ... }:
let
  tabKeys = [
    "q"
    "w"
    "e"
    "r"
    "1"
    "2"
    "3"
    "4"
  ];

  winNums = [
    "1"
    "2"
    "3"
    "4"
  ];

  mapk = key: action: desc: {
    mode = "n";
    inherit key action;
    options = {
      silent = true;
      inherit desc;
    };
  };

  mapr = key: action: desc: {
    mode = "n";
    inherit key;
    action.__raw = action;
    options = {
      silent = true;
      inherit desc;
    };
  };

  resize = dir: cmd: ''
    function()
      local grow = vim.fn.winnr("${dir}") ~= vim.fn.winnr()
      vim.cmd("${cmd} " .. (grow and "+2" or "-2"))
    end
  '';
in
{
  keymaps = [
    {
      mode = "v";
      key = "<C-c>";
      action = "<CMD>lua vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('\"+y', true, false, true), 'n', false)<CR>";
      options = {
        silent = true;
        desc = "Copy selection to system clipboard";
      };
    }

    {
      mode = "n";
      key = "<C-v>";
      action = "<CMD>put +<CR>";
      options = {
        silent = true;
        desc = "Paste from system clipboard";
      };
    }

    {
      mode = "i";
      key = "<C-v>";
      action = "<CMD>lua vim.api.nvim_put({vim.fn.getreg('+')}, 'c', true, true)<CR>";
      options = {
        silent = true;
        desc = "Paste from system clipboard in insert mode";
      };
    }

    {
      mode = "v";
      key = "<C-v>";
      action = "<CMD>lua vim.api.nvim_feedkeys('d', 'x', false); vim.api.nvim_put({vim.fn.getreg('+')}, 'c', true, true)<CR>";
      options = {
        silent = true;
        desc = "Paste and replace selection";
      };
    }

    {
      mode = "v";
      key = "<C-x>";
      action = "<CMD>lua vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('\"+d', true, false, true), 'n', false)<CR>";
      options = {
        silent = true;
        desc = "Cut selection to system clipboard";
      };
    }

    {
      mode = [
        "i"
        "c"
      ];
      key = "<C-BS>";
      action = "<C-w>";
      options = {
        silent = true;
        desc = "Delete inner word with Ctrl+Backspace";
      };
    }

    {
      mode = [
        "n"
        "v"
      ];
      key = "x";
      action = ''"_x'';
      options.desc = "Delete char into black hole";
    }

    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>d";
      action = ''"_d'';
      options = {
        silent = true;
        desc = "Delete without copying to clipboard";
      };
    }

    {
      mode = "n";
      key = "<Esc>";
      action = "<cmd>nohlsearch<CR>";
      options = {
        silent = true;
        desc = "Clear search highlight";
      };
    }

    {
      mode = "n";
      key = "<A-z>";
      action = "<CMD>undo<CR>";
      options = {
        silent = true;
        desc = "Undo changes safely";
      };
    }

    {
      mode = "n";
      key = "<A-x>";
      action = "<CMD>redo<CR>";
      options = {
        silent = true;
        desc = "Redo changes safely";
      };
    }

    {
      mode = "n";
      key = "<A-f>";
      action = "<CMD>bnext<CR>";
      options = {
        silent = true;
        desc = "Next buffer";
      };
    }

    {
      mode = "n";
      key = "<A-d>";
      action = "<CMD>bprevious<CR>";
      options = {
        silent = true;
        desc = "Previous buffer";
      };
    }

    {
      mode = "n";
      key = "<A-s>";
      action = "<CMD>bdelete<CR>";
      options = {
        silent = true;
        desc = "Close current buffer/tab";
      };
    }

    {
      mode = "n";
      key = "<A-a>";
      action = "<CMD>tabnew<CR>";
      options = {
        silent = true;
        desc = "New tab";
      };
    }

    (mapk "<leader>w\\" "<cmd>vsplit<CR><cmd>lua Snacks.picker({ source = \"files\" })<CR>"
      "Vertical split & find file"
    )
    (mapk "<leader>w_" "<cmd>split<CR><cmd>lua Snacks.picker({ source = \"files\" })<CR>"
      "Horizontal split & find file"
    )

    (mapk "<A-h>" "<cmd>wincmd h<CR>" "Focus window left")
    (mapk "<A-j>" "<cmd>wincmd j<CR>" "Focus window down")
    (mapk "<A-k>" "<cmd>wincmd k<CR>" "Focus window up")
    (mapk "<A-l>" "<cmd>wincmd l<CR>" "Focus window right")

    (mapk "<A-S-h>" "<cmd>wincmd H<CR>" "Move window left")
    (mapk "<A-S-j>" "<cmd>wincmd J<CR>" "Move window down")
    (mapk "<A-S-k>" "<cmd>wincmd K<CR>" "Move window up")
    (mapk "<A-S-l>" "<cmd>wincmd L<CR>" "Move window right")

    (mapr "<C-A-h>" (resize "h" "vertical resize") "Resize window left")
    (mapr "<C-A-l>" (resize "l" "vertical resize") "Resize window right")
    (mapr "<C-A-j>" (resize "j" "resize") "Resize window down")
    (mapr "<C-A-k>" (resize "k" "resize") "Resize window up")
  ]
  ++ lib.imap1 (i: k: {
    mode = "n";
    key = "<A-${k}>";
    action = "<CMD>tabnext ${toString i}<CR>";
    options = {
      silent = true;
      desc = "Go to tab ${toString i}";
    };
  }) tabKeys
  ++ map (n: mapk "<leader>w${n}" "<cmd>${n}wincmd w<CR>" "Focus window ${n}") winNums;

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>d";
      desc = "Delete without copying to clipboard";
      icon = "󰆴 ";
      mode = [
        "n"
        "v"
      ];
    }
    {
      __unkeyed-1 = "<leader>w";
      group = "Windows";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>w\\";
      desc = "Vertical split & find file";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>w_";
      desc = "Horizontal split & find file";
      icon = " ";
    }
    {
      __unkeyed-1 = "<leader>w1";
      desc = "Focus window 1";
      icon = "󰎤 ";
    }
    {
      __unkeyed-1 = "<leader>w2";
      desc = "Focus window 2";
      icon = "󰎧 ";
    }
    {
      __unkeyed-1 = "<leader>w3";
      desc = "Focus window 3";
      icon = "󰎪 ";
    }
    {
      __unkeyed-1 = "<leader>w4";
      desc = "Focus window 4";
      icon = "󰎭 ";
    }
  ];
}
