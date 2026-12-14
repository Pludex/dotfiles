{ inputs, ... }:
{
  perSystem =
    {
      pkgs,
      config,
      ...
    }:
    {
      devShells.default = pkgs.mkShell {
        nativeBuildInputs = [
          pkgs.sops
          pkgs.myPkgs.nix
        ];
        inputsFrom = [ config.pre-commit.devShell ];
      };

      pre-commit.settings.hooks = {
        treefmt = {
          enable = true;
          packageOverrides.treefmt = config.treefmt.build.wrapper;
        };

        statix = {
          enable = true;
        };
      };
    };

  imports = [
    inputs.git-hooks.flakeModule
  ];
}
