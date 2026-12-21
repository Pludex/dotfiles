{
  plugins.nvim-autopairs = {
    enable = true;
    settings = {
      disable_filetype = [
        "TelescopePrompt"
        "spectre_panel"
        "snacks_picker_input"
      ];
      disable_in_macro = true;
      disable_in_visualblock = false;
      disable_in_replace_mode = true;

      ignored_next_char = {
        __raw = ''[=[[%w%%%'%[%"%.%`%$]]=] '';
      };
      enable_moveright = true;
      enable_afterquote = true;
      enable_check_bracket_line = true;
      enable_bracket_in_quote = true;
      enable_abbr = false;
      break_undo = true;

      check_ts = true;
      ts_config = {
        lua = [ "string" ];
        javascript = [ "template_string" ];
        java = false;
      };

      map_cr = true;
      map_bs = true;
      map_c_h = false;
      map_c_w = false;

      fast_wrap = {
        map = "<M-e>";
        chars = [
          "{"
          "["
          "("
          "\""
          "'"
          "<"
        ];
        pattern = {
          __raw = ''[=[[%'%"%>%]%)%}%,]]=] '';
        };
        offset = 0;
        end_key = "$";
        before_key = "h";
        after_key = "l";
        cursor_pos_before = true;
        avoid_move_to_end = true;
        keys = "qwertyuiopzxcvbnmasdfghjkl";
        manual_position = true;
        use_virt_lines = true;
        highlight = "Search";
        highlight_grey = "Comment";
      };
    };
  };

  maps.i."<M-e>" = {
    action = null;
    desc = "Fast wrap pair";
    icon = "󰅪 ";
    managedBy = [
      "plugins"
      "nvim-autopairs"
      "settings"
      "fast_wrap"
      "map"
    ];
  };
}
