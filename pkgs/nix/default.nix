pkgs: {
  package = pkgs.callPackage (
    {
      lib,
      runCommand,
      makeWrapper,
      writers,
      writeText,
      lix,
      nix-output-monitor,
      nh,
      base,
    }:
    let
      config = writeText "nixw-config.json" (
        builtins.toJSON {
          nix = lib.getExe' lix "nix";
          nom = lib.getExe nix-output-monitor;
          nh = lib.getExe nh;
          dotfiles = base.abs.dotfiles;
          dotfiles_ref = base.abs.dotfiles-ref;
          substituters = builtins.attrNames base.binary-cache;
          trusted_keys = builtins.attrValues base.binary-cache;
          clean_defaults = [
            "--keep"
            "5"
            "--keep-since"
            "7d"
          ];
        }
      );

      script = writers.writePython3Bin "nix-script" {
        flakeIgnore = [
          "E501"
          "E265"
          "W503"
          "W504"
        ];
      } ./nix.py;
    in
    runCommand "nixw" { nativeBuildInputs = [ makeWrapper ]; } ''
      mkdir -p $out/bin
      makeWrapper ${script}/bin/nix-script $out/bin/nix \
        --set NIXW_CONFIG ${config}
    ''
  ) { };
}
