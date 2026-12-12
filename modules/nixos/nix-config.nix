{
  base,
  meta,
  lib,
  pkgs,
  ...
}:
let
  inherit (meta) isContainer;
  dotfiles = base.abs.dotfiles-ref;
  binaryCaches = base.binary-cache;
in
{
  config = lib.mkMerge [
    {
      nix = {
        package = pkgs.lix;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          accept-flake-config = true;

          extra-substituters = builtins.attrNames binaryCaches;
          extra-trusted-public-keys = builtins.attrValues binaryCaches;
        };

        registry.nixpkgs.to = lib.mkForce {
          type = "git";
          url = "file://${dotfiles}";
        };
      };
    }

    (lib.mkIf (!isContainer) {
      nix = {
        settings.trusted-users = [ base.username ];

        optimise.automatic = true;

        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 7d";
          randomizedDelaySec = "45min";
        };
      };
    })

    (lib.mkIf isContainer {
      networking.firewall.enable = false;

      systemd = {
        globalEnvironment.NIX_REMOTE = "daemon";
        services.nix-daemon.enable = false;
        sockets.nix-daemon.enable = false;
      };

      programs.git = {
        enable = true;
        config.safe.directory = [ "*" ];
      };
    })
  ];
}
