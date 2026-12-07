pkgs: {
  package = pkgs.callPackage (
    {
      lib,
      rustPlatform,
      napi-rs-cli,
      nodejs,
    }:
    rustPlatform.buildRustPackage {
      pname = "patchy-cnb";
      version = "0.1.0";

      src = ./.;

      cargoLock.lockFile = ./Cargo.lock;

      nativeBuildInputs = [
        napi-rs-cli
        nodejs
      ];

      buildPhase = ''
        runHook preBuild

        npm run build --offline

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p $out/lib
        cp patchy-cnb.*.node $out/lib/

        runHook postInstall
      '';

      meta = with lib; {
        description = "Stub replacement for claude-native-bindings.node, for use in claude-desktop";
        license = with licenses; [
          mit # or
          asl20
        ];
      };
    }
  ) { };
}
