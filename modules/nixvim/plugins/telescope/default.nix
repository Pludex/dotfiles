let
  mkSplit = cmd: {
    __raw = ''
      function(prompt_bufnr)
        local actions = require("telescope.actions")
        local state = require("telescope.actions.state")
        local entry = state.get_selected_entry()
        actions.close(prompt_bufnr)
        if not entry then return end

        vim.cmd("${cmd}")
        if entry.bufnr and not (entry.path or entry.filename) then
          vim.api.nvim_set_current_buf(entry.bufnr)
        else
          vim.cmd.edit(vim.fn.fnameescape(entry.path or entry.filename))
        end
        if entry.lnum then
          pcall(vim.api.nvim_win_set_cursor, 0, { entry.lnum, math.max((entry.col or 1) - 1, 0) })
        end
      end
    '';
  };

  splitMappings = {
    "<C-h>" = mkSplit "leftabove vsplit";
    "<C-j>" = mkSplit "rightbelow split";
    "<C-k>" = mkSplit "leftabove split";
    "<C-l>" = mkSplit "rightbelow vsplit";
  };
in
{
  plugins.web-devicons.enable = true;

  plugins.telescope = {
    enable = true;
    settings = {
      defaults = {
        prompt_prefix = "   ";
        selection_caret = "  ";
        entry_prefix = "   ";
        multi_icon = "  ";
        path_display = [ "filename_first" ];
        layout_strategy = "horizontal";
        sorting_strategy = "ascending";
        color_devicons = true;
        dynamic_preview_title = true;
        results_title = false;
        winblend = 0;

        borderchars = [
          "─"
          "│"
          "─"
          "│"
          "╭"
          "╮"
          "╯"
          "╰"
        ];

        file_ignore_patterns = [
          "^.git/"
          "^node_modules/"
          "%.lock"
          "__pycache__"
          "%.sqlite3"
          "%.ipynb"
          "vendor/*"
          "%.jpg"
          "%.jpeg"
          "%.png"
          "%.svg"
          "%.otf"
          "%.ttf"
          "%.webp"
          ".dart_tool/"
          ".github/"
          ".gradle/"
          ".idea/"
          ".settings/"
          ".vscode/"
          "build/"
          "env/"
          "gradle/"
          "node_modules/"
          "target/"
          "%.pdb"
          "%.dll"
          "%.class"
          "%.exe"
          "%.cache"
          "%.ico"
          "%.pdf"
          "%.dylib"
          "%.jar"
          "%.docx"
          "%.met"
          "smalljre_*/*"
          ".vale/"
          "%.burp"
          "%.mp4"
          "%.mkv"
          "%.rar"
          "%.zip"
          "%.7z"
          "%.tar"
          "%.bz2"
          "%.epub"
          "%.flac"
          "%.tar.gz"
        ];

        layout_config = {
          prompt_position = "top";
          width = 0.87;
          height = 0.80;
          preview_cutoff = 120;
          horizontal = {
            preview_width = 0.55;
            results_width = 0.8;
          };
          vertical = {
            mirror = false;
          };
        };

        mappings = {
          n = {
            "q" = "close";
            "<leader>ff" = "close";
            "<leader>fb" = "close";
            "<leader>fg" = "close";
          }
          // splitMappings;

          i = {
            "<C-u>" = false;
            "<C-d>" = "preview_scrolling_down";
            "<C-f>" = "preview_scrolling_up";
            "<C-BS>".__raw = ''
              function(prompt_bufnr)
                vim.api.nvim_feedkeys(
                  vim.api.nvim_replace_termcodes("<C-w>", true, false, true),
                  "i",
                  false
                )
              end
            '';
          }
          // splitMappings;
        };
      };

      pickers = {
        find_files = {
          hidden = true;
          find_command = [
            "rg"
            "--files"
            "--hidden"
            "--glob"
            "!**/.git/*"
          ];
        };

        buffers = {
          theme = "dropdown";
          previewer = false;
          initial_mode = "normal";
          sort_mru = true;
          sort_lastused = true;
          mappings = {
            n = {
              "d" = "delete_buffer";
            };
          };
        };
      };
    };

    extensions = {
      zf-native = {
        enable = true;
        settings = {
          file.enable = true;
          generic.enable = false;
        };
      };

      live-grep-args = {
        enable = true;
        settings.auto_quoting = true;
      };
    };
  };

  maps.n = {
    "<leader>ff" = {
      # Search project files via ripgrep through Telescope
      desc = "Find files";
      icon = "󰈞 ";
      action = "<CMD>Telescope find_files<CR>";
    };
    "<leader>fb" = {
      # Switch across open buffers in a dropdown picker
      desc = "Open buffers";
      icon = "󰈙 ";
      action = "<CMD>Telescope buffers<CR>";
    };
    "<leader>fg" = {
      # Run live grep with argument parsing via live-grep-args extension
      desc = "Live grep (args)";
      icon = "󰱽 ";
      action = {
        __raw = ''
          function()
            require("telescope").extensions.live_grep_args.live_grep_args()
          end
        '';
      };
    };
    "<leader>fr" = {
      # Browse recently opened files from Telescope oldfiles
      desc = "Recent files";
      icon = "󰋚 ";
      action = "<CMD>Telescope oldfiles<CR>";
    };
  };

  highlight = {
    TelescopeNormal.bg = "NONE";
    TelescopeBorder.bg = "NONE";
    TelescopePromptNormal.bg = "NONE";
    TelescopePromptBorder.bg = "NONE";
    TelescopeResultsNormal.bg = "NONE";
    TelescopeResultsBorder.bg = "NONE";
    TelescopePreviewNormal.bg = "NONE";
    TelescopePreviewBorder.bg = "NONE";
  };
}
