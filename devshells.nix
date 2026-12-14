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
        formatter = pkgs.nixfmt-tree;
        nativeBuildInputs = [
          pkgs.age
          pkgs.sops
        ];
        inputsFrom = [ config.pre-commit.devShell ];
      };

      pre-commit.settings.hooks.treefmt = {
        enable = true;
        packageOverrides.treefmt = config.treefmt.build.wrapper;
      };
    };

  imports = [
    inputs.git-hook.flakeModule
  ];
}
