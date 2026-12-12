{ pkgs, ... }:
{
  programs.yazi = {
    enable = true;

    plugins = {
      inherit (pkgs.yaziPlugins)
        smart-enter
        full-border
        git
        vcs-files
        starship
        yatline
        yatline-githead
        glow
        rich-preview
        diff
        jump-to-char
        chmod
        toggle-pane
        mount
        ;
    };

    initLua = ''
      require("full-border"):setup({
        type = ui.Border.ROUNDED,
      })
      require("git"):setup()
      require("starship"):setup()

      -- Show symlink targets and active file count in status bar
      Status:children_add(function(self)
        local h = self._current.hovered
        if h and h.link_to then
          return ui.Span("   " .. tostring(h.link_to)):fg("cyan"):bold()
        end
        return ""
      end, 3300, Status.RIGHT)

      Status:children_add(function()
        local count = #cx.active.selected
        if count > 0 then
          return ui.Span(" 󰒆  " .. count .. " "):fg("yellow"):bold()
        end
        return ""
      end, 3400, Status.RIGHT)
    '';

    settings = {
      mgr = {
        ratio = [
          1
          3
          4
        ];
        show_hidden = true;
        sort_by = "natural";
        sort_dir_first = true;
        sort_sensitive = false;
        linemode = "size_and_mtime";
        title_format = "Yazi: {cwd}";
      };

      preview = {
        wrap = "yes";
        tab_size = 2;
        max_width = 1600;
        max_height = 1400;
        image_delay = 15;
        ueberzug_scale = 1;
      };

      plugin = {
        prepend_fetchers = [
          {
            id = "git";
            group = "git";
            url = "*";
            run = "git";
          }
          {
            id = "git";
            group = "git";
            url = "*/";
            run = "git";
          }
        ];

        prepend_previewers = [
          {
            url = "*.md";
            run = "glow";
          }
          {
            url = "*.csv";
            run = "rich-preview";
          }
          {
            url = "*.json";
            run = "rich-preview";
          }
          {
            url = "*.toml";
            run = "rich-preview";
          }
          {
            url = "*.yaml";
            run = "rich-preview";
          }
        ];
      };
    };

    keymap.mgr.prepend_keymap = [
      {
        on = "l";
        run = "plugin smart-enter";
        desc = "Enter directory or open file";
      }
      {
        on = "<Esc>";
        run = "quit";
        desc = "Close yazi";
      }
      {
        on = [
          "g"
          "c"
        ];
        run = "plugin vcs-files";
        desc = "Show Git file changes";
      }
      {
        on = "f";
        run = "plugin jump-to-char";
        desc = "Jump to file by character";
      }
      {
        on = "T";
        run = "plugin toggle-pane min-preview";
        desc = "Maximize or restore preview pane";
      }
      {
        on = "P";
        run = "plugin toggle-pane max-preview";
        desc = "Full-screen preview pane";
      }
      {
        on = [
          "c"
          "m"
        ];
        run = "plugin chmod";
        desc = "Change permissions on selected files";
      }
      {
        on = "<C-d>";
        run = "plugin diff";
        desc = "Diff selected file with hovered file";
      }
      {
        on = "M";
        run = "plugin mount";
        desc = "Mount or unmount drives";
      }
    ];
  };

  stylix.targets.yazi.enable = true;
}
