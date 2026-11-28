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
        ;
    };

    initLua = ''
      require("full-border"):setup()
      require("git"):setup()
    '';

    settings.plugin.prepend_fetchers = [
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
    ];
  };

  stylix.targets.yazi.enable = true;
}
