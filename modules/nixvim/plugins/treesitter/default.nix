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

  maps.n = {
    "<C-space>" = {
      # Owned by treesitter incremental_selection.keymaps.init_selection
      desc = "Initialize treesitter selection";
      icon = "󰅴 ";
      managedBy = [
        "plugins"
        "treesitter"
        "settings"
        "incremental_selection"
        "keymaps"
        "init_selection"
      ];
    };
  };

  maps.x = {
    "<C-space>" = {
      # Owned by treesitter incremental_selection.keymaps.node_incremental
      desc = "Increment treesitter selection";
      icon = "󰅴 ";
      managedBy = [
        "plugins"
        "treesitter"
        "settings"
        "incremental_selection"
        "keymaps"
        "node_incremental"
      ];
    };
    "<BS>" = {
      # Owned by treesitter incremental_selection.keymaps.node_decremental
      desc = "Decrement treesitter selection";
      icon = "󰌍 ";
      managedBy = [
        "plugins"
        "treesitter"
        "settings"
        "incremental_selection"
        "keymaps"
        "node_decremental"
      ];
    };
    "g<CR>" = {
      # Owned by treesitter incremental_selection.keymaps.scope_incremental
      desc = "Increment treesitter scope";
      icon = "󰅴 ";
      managedBy = [
        "plugins"
        "treesitter"
        "settings"
        "incremental_selection"
        "keymaps"
        "scope_incremental"
      ];
    };
  };
}
