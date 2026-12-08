{
  lib,
  base,
  config,
  pkgs,
  ...
}:
let
  tokenPath = config.sops.secrets."tokens/github/gh".path;

  gh = pkgs.symlinkJoin {
    name = "gh";
    paths = [ pkgs.gh ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/gh \
        --run 'export GH_TOKEN="$(cat ${tokenPath})"'
    '';
    meta.mainProgram = "gh";
  };
in
{
  sops.secrets."tokens/github/gh" = { };

  programs.gh = {
    enable = true;
    package = gh;
    settings = {
      version = 1;
      git_protocol = "https";
      editor = lib.getExe base.tools.editor;
      prompt = "enabled";
      prefer_editor_prompt = "disabled";

      color_labels = "disabled";
      accessible_colors = "disabled";
      accessible_prompter = "disabled";
      spinner = "enabled";
    };
  };
}
