let
  plugin = name: { modules.nixvim.plugins = [ name ]; };
in
{
  modules.nixvim = {
    commons = [
      ./lz-n
      ./which-key
      ./web-devicons
      ./mini
      ./snacks
    ];

    plugins = {
      auto-save = ./auto-save;
      auto-session = ./auto-session;
      autopairs = ./autopairs;
      blink-cmp = ./blink-cmp;
      cmp = ./cmp;
      colorizer = ./colorizer;
      conform = ./conform;
      diffview = ./diffview;
      direnv = ./direnv;
      gitsigns = ./gitsigns;
      grug-far = ./grug-far;
      lazygit = ./lazygit;
      leetcode = ./leetcode;
      lsp = ./lsp;
      lspkind = ./lspkind;
      lualine = ./lualine;
      luasnip = ./luasnip;
      mini-ai = ./mini/ai.nix;
      mini-comment = ./mini/comment.nix;
      mini-hipatterns = ./mini/hipatterns.nix;
      mini-indentscope = ./mini/indentscope.nix;
      mini-move = ./mini/move.nix;
      mini-splitjoin = ./mini/splitjoin.nix;
      mini-surround = ./mini/surround.nix;
      navic = ./navic;
      neo-tree = ./neo-tree;
      noice = ./noice;
      obsidian = ./obsidian;
      schemastore = ./schemastore;
      snacks-dashboard = ./snacks/dashboard.nix;
      snacks-explorer = ./snacks/explorer.nix;
      snacks-image = ./snacks/image.nix;
      snacks-notifier = ./snacks/notifier.nix;
      snacks-picker = ./snacks/picker.nix;
      suda = ./suda;
      surround = ./surround;
      telescope = ./telescope;
      toggleterm = ./toggleterm;
      treesitter = ./treesitter;
      treesitter-context = ./treesitter-context;
      trouble = ./trouble;
      ts-autotag = ./ts-autotag;
      yazi = ./yazi;
    };
  };

  # Slot names are prefixed with `nvim-` because they must be unique across all domains
  tools.nixvim = {
    completion = {
      blink-cmp = {
        modules.nixvim.plugins = [
          "blink-cmp"
          "lspkind"
        ];
      };
      cmp = {
        modules.nixvim.plugins = [
          "cmp"
          "lspkind"
        ];
      };
    };

    file-explorer = {
      neo-tree = plugin "neo-tree";
      snacks-explorer = plugin "snacks-explorer";
    };

    file-manager = {
      yazi = plugin "yazi";
    };

    picker = {
      telescope = plugin "telescope";
      snacks-picker = plugin "snacks-picker";
    };

    notifier = {
      noice = plugin "noice";
      snacks-notifier = plugin "snacks-notifier";
    };

    breadcrumbs = {
      navic = plugin "navic";
    };

    sticky-context = {
      treesitter-context = plugin "treesitter-context";
    };

    indent = {
      mini-indentscope = plugin "mini-indentscope";
    };

    dashboard = {
      snacks-dashboard = plugin "snacks-dashboard";
    };

    image = {
      snacks-image = plugin "snacks-image";
    };

    snippets = {
      luasnip = plugin "luasnip";
    };

    auto-save = {
      auto-save = plugin "auto-save";
    };

    session = {
      auto-session = plugin "auto-session";
    };

    env-loader = {
      direnv = plugin "direnv";
    };

    notes = {
      obsidian = plugin "obsidian";
    };

    colorizer = {
      colorizer = plugin "colorizer";
    };

    git-diff = {
      diffview = plugin "diffview";
    };

    git-client = {
      lazygit = plugin "lazygit";
    };

    git-signs = {
      gitsigns = plugin "gitsigns";
    };

    search-replace = {
      grug-far = plugin "grug-far";
    };

    leetcode = {
      leetcode = plugin "leetcode";
    };

    sudo-write = {
      suda = plugin "suda";
    };

    terminal = {
      toggleterm = plugin "toggleterm";
    };

    diagnostics = {
      trouble = plugin "trouble";
    };

    surround = {
      surround = plugin "surround";
      mini-surround = plugin "mini-surround";
    };

    autopairs = {
      autopairs = plugin "autopairs";
    };

    textobjects = {
      mini-ai = plugin "mini-ai";
    };

    comment = {
      mini-comment = plugin "mini-comment";
    };

    move = {
      mini-move = plugin "mini-move";
    };

    splitjoin = {
      mini-splitjoin = plugin "mini-splitjoin";
    };

    highlight-patterns = {
      mini-hipatterns = plugin "mini-hipatterns";
    };

    statusline = {
      lualine = plugin "lualine";
    };

    lsp = {
      lsp = plugin "lsp";
    };

    formatter = {
      conform = plugin "conform";
    };

    schema-store = {
      schemastore = plugin "schemastore";
    };

    treesitter = {
      treesitter = plugin "treesitter";
    };

    autotag = {
      ts-autotag = plugin "ts-autotag";
    };
  };

  defaults.tools.nixvim = {
    completion = "blink-cmp";
    file-explorer = "neo-tree";
    file-manager = "yazi";
    picker = "telescope";
    notifier = "noice";
    breadcrumbs = "navic";
    sticky-context = "treesitter-context";
    indent = "mini-indentscope";
    dashboard = "snacks-dashboard";
    image = "snacks-image";
    snippets = "luasnip";
    auto-save = "auto-save";
    session = "auto-session";
    env-loader = "direnv";
    # notes = "obsidian";
    colorizer = "colorizer";
    git-diff = "diffview";
    git-client = "lazygit";
    git-signs = "gitsigns";
    search-replace = "grug-far";
    # leetcode = "leetcode";
    sudo-write = "suda";
    terminal = "toggleterm";
    diagnostics = "trouble";
    surround = "surround";
    autopairs = "autopairs";
    textobjects = "mini-ai";
    comment = "mini-comment";
    move = "mini-move";
    splitjoin = "mini-splitjoin";
    highlight-patterns = "mini-hipatterns";
    statusline = "lualine";
    lsp = "lsp";
    formatter = "conform";
    schema-store = "schemastore";
    treesitter = "treesitter";
    autotag = "ts-autotag";
  };
}
