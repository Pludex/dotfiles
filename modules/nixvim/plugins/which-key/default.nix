{
  plugins.which-key = {
    enable = true;

    settings = {
      preset = "modern";
      # Increase delay so the popup waits longer before appearing
      delay = 500;
      notify = true;

      win = {
        border = "rounded";
        row = -2;
        padding = [
          1
          2
        ];
        title = true;
        title_pos = "center";
        wo = {
          winblend = 0;
        };
      };

      layout = {
        width = {
          min = 20;
          max = 50;
        };
        spacing = 3;
      };

      icons = {
        breadcrumb = "»";
        separator = "➜";
        group = "+";
        ellipsis = "…";
        mappings = true;
        colors = true;
        rules = [
          {
            plugin = "neo-tree.nvim";
            icon = "󰙅 ";
            color = "cyan";
          }
          {
            plugin = "telescope.nvim";
            icon = " ";
            color = "blue";
          }
          {
            pattern = "find";
            icon = " ";
            color = "green";
          }
          {
            pattern = "grep";
            icon = "󰱽 ";
            color = "orange";
          }
          {
            pattern = "buffer";
            icon = "󰈙 ";
            color = "purple";
          }
          {
            pattern = "recent";
            icon = "󰋚 ";
            color = "yellow";
          }
        ];
      };

      spec = [
        {
          __unkeyed-1 = "<leader>f";
          group = "Find / Files";
          icon = " ";
        }
        {
          __unkeyed-1 = "<leader>?";
          desc = "Show all keymaps";
          icon = "󰋖 ";
        }
      ];
    };
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>?";
      action.__raw = ''
        function()
          -- Show both buffer-local and global mappings in the which-key popup
          require("which-key").show({ global = true })
        end
      '';
      options = {
        silent = true;
        desc = "Show all keymaps";
      };
    }
  ];

  highlight = {
    WhichKeyNormal.bg = "NONE";
    WhichKeyBorder.bg = "NONE";
    WhichKeyTitle.bg = "NONE";
  };
}
