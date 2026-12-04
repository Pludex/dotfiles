let
  plugin = name: { modules.nixvim.plugins = [ name ]; };
in
{
  modules.nixvim = {
    commons = [
      ./autopairs
      ./conform
      ./gitsigns
      ./lsp
      ./lualine
      ./mini
      ./schemastore
      ./treesitter
      ./web-devicons
      ./which-key
      ./lz-n
    ];

    plugins = {
      auto-save = ./auto-save;
      auto-session = ./auto-session;
      blink-cmp = ./blink-cmp;
      cmp = ./cmp;
      colorizer = ./colorizer;
      diffview = ./diffview;
      direnv = ./direnv;
      grug-far = ./grug-far;
      lazygit = ./lazygit;
      leetcode = ./leetcode;
      lspkind = ./lspkind;
      luasnip = ./luasnip;
      mini-indentscope = ./mini/indentscope.nix;
      navic = ./navic;
      neo-tree = ./neo-tree;
      noice = ./noice;
      obsidian = ./obsidian;
      snacks-dashboard = ./snacks/dashboard.nix;
      snacks-explorer = ./snacks/explorer.nix;
      snacks-image = ./snacks/image.nix;
      snacks-notifier = ./snacks/notifier.nix;
      snacks-picker = ./snacks/picker.nix;
      suda = ./suda;
      surround = ./surround;
      telescope = ./telescope;
      toggleterm = ./toggleterm;
      treesitter-context = ./treesitter-context;
      trouble = ./trouble;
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

    colorizer = {
      colorizer = plugin "colorizer";
    };

    git-diff = {
      diffview = plugin "diffview";
    };

    git-client = {
      lazygit = plugin "lazygit";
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
    colorizer = "colorizer";
    git-diff = "diffview";
    git-client = "lazygit";
    search-replace = "grug-far";
    leetcode = "leetcode";
    sudo-write = "suda";
    terminal = "toggleterm";
    diagnostics = "trouble";
    surround = "surround";
  };
}
