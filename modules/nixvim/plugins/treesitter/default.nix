{ pkgs, ... }:
{
  plugins.treesitter = {
    enable = true;
    nixGrammars = true;
    grammarPackages = pkgs.vimPlugins.nvim-treesitter.passthru.allGrammars;

    settings = {
      highlight = {
        enable = true;
        additional_vim_regex_highlighting = false;
      };
      indent.enable = true;
      auto_install = false;

      incremental_selection = {
        enable = true;
        keymaps = {
          # Use <C-space> instead of "," so native reverse f/t motion stays intact
          init_selection = "<C-space>";
          node_incremental = "<C-space>";
          # Fixed typo from "<gCR>" to valid Neovim key notation "g<CR>"
          scope_incremental = "g<CR>";
          node_decremental = "<BS>";
        };
      };
    };
  };

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<C-space>";
      desc = "Increment treesitter selection";
      mode = [
        "n"
        "x"
      ];
    }
    {
      __unkeyed-1 = "<BS>";
      desc = "Decrement treesitter selection";
      mode = "x";
    }
    {
      __unkeyed-1 = "g<CR>";
      desc = "Increment treesitter scope";
      mode = "x";
    }
  ];
}
