{ base, ... }:
let
  openPicker = source: {
    __raw = ''
      function()
        require("snacks").picker({ source = "${source}" })
      end
    '';
  };
in
{
  plugins.snacks = {
    enable = true;

    settings.picker = {
      enabled = true;

      prompt = base.glyphs.prompt;

      layout = {
        layout = {
          width = 0.9;
          height = 0.9;
        };

        preset.__raw = ''
          function()
            return vim.o.columns >= 120 and "default" or "vertical"
          end
        '';
      };

      icons = {
        git = {
          enabled = true;
          commit = base.glyphs.git.commit;
          staged = base.glyphs.git.staged;
          added = base.glyphs.git.diff.added;
          modified = base.glyphs.git.diff.modified;
          removed = base.glyphs.git.diff.removed;
          deleted = base.glyphs.git.diff.removed;
          conflict = base.glyphs.git.diff.conflict;
          ignored = base.glyphs.git.diff.ignored;
          untracked = base.glyphs.git.diff.untracked;
          renamed = base.glyphs.git.diff.renamed;
        };

        diagnostics = {
          Error = base.glyphs.level.error;
          Warn = base.glyphs.level.warn;
          Hint = base.glyphs.level.hint;
          Info = base.glyphs.level.info;
        };
      };

      formatters = {
        file = {
          filename_first = true;

          truncate = "center";

          icon_width = 2;
          git_status_hl = true;

          severity = {
            icons = true;
            level = false;
            pos = "left";
          };
        };
      };

      win = {
        input = {
          keys = {
            "<A-a>".__raw = ''{ "cancel", mode = { "i", "n" } }'';
            "<A-w>".__raw = ''{ "cancel", mode = { "i", "n" } }'';
            "<A-s>".__raw = ''{ "bufdelete", mode = { "i", "n" } }'';
          };
        };
        list = {
          keys = {
            "<A-a>".__raw = ''{ "cancel", mode = { "i", "n" } }'';
            "<A-w>".__raw = ''{ "cancel", mode = { "i", "n" } }'';
            "<A-s>".__raw = ''{ "bufdelete", mode = { "i", "n" } }'';
            "s".__raw = ''{ "bufdelete", mode = { "n" } }'';
          };
        };
      };

      sources = {
        files = {
          enabled = true;

          hidden = true;
          ignored = true;
        };

        smart = {
          enabled = true;

          hidden = true;
          ignored = true;
        };

        grep = {
          enabled = true;
          hidden = true;
        };

        git_status = {
          enabled = true;
        };

        diagnostics_buffer = {
          enabled = true;
        };
      };

      exclude = base.ignores;
    };
  };

  maps.n = {
    "<A-a>" = {
      # Fast file finder with Alt+a matching picker cancel shortcut
      desc = "Find files";
      icon = "󰈞 ";
      action = openPicker "files";
    };
    "<A-w>" = {
      # Quick buffer switcher with Alt+w matching picker cancel shortcut
      desc = "List buffers";
      icon = "󰈙 ";
      action = openPicker "buffers";
    };
    "<leader><leader>" = {
      # Blended smart picker combining recent files, buffers, and project files
      desc = "Smart picker";
      icon = "󰥨 ";
      action = openPicker "smart";
    };
    "<leader>fg" = {
      # Live text search across the workspace using ripgrep
      desc = "Grep workspace";
      icon = "󰱽 ";
      action = openPicker "grep";
    };
    "<leader>fr" = {
      # Reopen the most recently used picker state
      desc = "Resume last picker";
      icon = "󰁯 ";
      action = {
        __raw = ''
          function()
            require("snacks").picker.resume()
          end
        '';
      };
    };
    "<leader>gb" = {
      # Inspect modified and untracked files in git_status picker
      desc = "Picker git status";
      icon = "󰊢 ";
      action = openPicker "git_status";
    };
    "<leader>fd" = {
      # Browse diagnostics scoped to the current buffer
      desc = "Buffer diagnostics";
      icon = "󰒡 ";
      action = openPicker "diagnostics_buffer";
    };
    "<leader>fs" = {
      # Jump to symbols inside the current buffer via LSP document_symbols
      desc = "Document symbols";
      icon = "󰠱 ";
      action = openPicker "lsp_symbols";
    };
  };
}
