{
  config,
  lib,
  pkgs,
  ...
}:
let
  hasStylix = config ? stylix && config.stylix.enable;
  c = config.lib.stylix.colors.withHashtag;
  pspgTheme = 16;

  wrappedPgcli = pkgs.symlinkJoin {
    name = "pgcli-wrapped";
    paths = [ pkgs.pgcli ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/pgcli \
        --prefix PATH : ${lib.makeBinPath [ pkgs.pspg ]} \
        --set-default PGCLI_PAGER "${lib.getExe pkgs.pspg} -X -s ${toString pspgTheme} --no-mouse-drag"
    '';
  };
in
{
  programs.pgcli = {
    enable = true;
    package = wrappedPgcli;

    settings = {
      main = {
        smart_completion = true;
        multi_line = true;
        wider_completion_menu = true;
        key_bindings = "emacs";
        enable_pager = true;
        pager = "${lib.getExe pkgs.pspg} -X -s ${toString pspgTheme}";
        syntax_style = if hasStylix then "native" else "monokai";
        less_chatty = false;
        log_level = "INFO";
        editor = config.home.sessionVariables.EDITOR or "nvim";
      };

      alias_dsn = { };
      "named queries" = { };
    };
  };

  xdg.configFile."pspgconf".text = lib.concatStringsSep "\n" (
    [
      "theme=${toString pspgTheme}"
      "no_mouse=false"
      "ignore_case=true"
      "bold_labels=true"
    ]
    ++ lib.optionals hasStylix [
      "# Stylix palette reference: bg=${c.base00} fg=${c.base05} accent=${c.base0D}"
    ]
  );
}
