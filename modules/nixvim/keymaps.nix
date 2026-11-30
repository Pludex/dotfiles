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
    # Copy to system clipboard
    {
      mode = "v";
      key = "<C-c>";
      action = ''"+y'';
      options = {
        silent = true;
        desc = "Copy selection to system clipboard";
      };
    }
    {
      mode = "n";
      key = "<C-c>";
      action = ''"+yy'';
      options = {
        silent = true;
        desc = "Copy current line to system clipboard";
      };
    }
    {
      mode = "i";
      key = "<C-c>";
      action = ''<C-o>"+yy'';
      options = {
        silent = true;
        desc = "Copy current line to system clipboard in insert mode";
      };
    }
    {
      mode = "c";
      key = "<C-c>";
      action.__raw = ''
        function()
          -- Copy current cmdline text directly since visual selection does not exist in cmdline
          vim.fn.setreg("+", vim.fn.getcmdline())
        end
      '';
      options = {
        silent = true;
        desc = "Copy command line to system clipboard";
      };
    }

    # Cut to system clipboard
    {
      mode = "v";
      key = "<C-x>";
      action = ''"+d'';
      options = {
        silent = true;
        desc = "Cut selection to system clipboard";
      };
    }
    {
      mode = "n";
      key = "<C-x>";
      action = ''"+dd'';
      options = {
        silent = true;
        desc = "Cut current line to system clipboard";
      };
    }
    {
      mode = "i";
      key = "<C-x>";
      action = ''<C-o>"+dd'';
      options = {
        silent = true;
        desc = "Cut current line to system clipboard in insert mode";
      };
    }

    # Paste from system clipboard across all modes
    {
      mode = "n";
      key = "<C-v>";
      action = ''"+p'';
      options = {
        silent = true;
        desc = "Paste from system clipboard";
      };
    }
    {
      mode = "v";
      key = "<C-v>";
      # Black-hole delete before pasting so replaced text does not overwrite unnamed register
      action = ''"_d"+P'';
      options = {
        silent = true;
        desc = "Paste and replace selection";
      };
    }
    {
      mode = "i";
      key = "<C-v>";
      # <C-r><C-o>+ inserts literally without auto-indenting or triggering abbreviations
      action = "<C-r><C-o>+";
      options = {
        silent = true;
        desc = "Paste from system clipboard in insert mode";
      };
    }
    {
      mode = "c";
      key = "<C-v>";
      # Works natively in standard cmdline, search (/), and noice.nvim cmdline_popup
      action = "<C-r>+";
      options = {
        desc = "Paste from system clipboard in command mode";
      };
    }
    {
      mode = "t";
      key = "<C-v>";
      # Exit terminal-job mode briefly to put register '+' into the PTY
      action = ''<C-\><C-n>"+pi'';
      options = {
        silent = true;
        desc = "Paste from system clipboard in terminal mode";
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
      key = "<A-e>";
      action = "<CMD>undo<CR>";
      options = {
        silent = true;
        desc = "Undo changes safely";
      };
    }

    {
      mode = "n";
      key = "<A-r>";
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
