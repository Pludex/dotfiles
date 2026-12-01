{ inputs }:
{
  mkDotfiles =
    _:
    let
      result = inputs.flake-parts.lib.mkFlake { inherit inputs; } {
        imports = [
          ./base.nix
          ./ci.nix
          ./nixos.nix
          ./home.nix
          ./host.nix
          ./nixvim.nix
          ./package.nix
          ./registry.nix

          ../outputs.nix
        ];
      };
    in
    result // { __functor = _self: args: result.mkPkgsFor args; };
}
