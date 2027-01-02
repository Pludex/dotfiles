{
  desktops.plasma6 = {
    modules = {
      home.extra = [
        ./home.nix
      ];

      nixos.extra = [
        ./nixos.nix
      ];
    };
  };
}
