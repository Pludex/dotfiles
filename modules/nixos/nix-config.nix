{
  base,
  meta,
  lib,
  ...
}:
let
  inherit (meta) isContainer;
  dotfiles = base.abs.dotfiles-ref;
in
{
  config = lib.mkMerge [
    {
      nix = {
        settings = {
          accept-flake-config = true;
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
