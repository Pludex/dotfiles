let
  nixosModule =
    {
      pkgs,
      host,
      sPkgs,
      ...
    }:
    {
      programs.hyprland = {
        enable = true;
        package = pkgs.hyprland;
        xwayland.enable = true;
      };

      services.xserver = {
        enable = true;
        videoDrivers = host.gpus;
      };

      hardware.graphics = {
        enable = true;
        package = sPkgs.mesa;
        package32 = sPkgs.pkgsi686Linux.mesa;
      };
    };
in
{
  desktops.hyprland = {
    modules = {
      nixos.extra = [
        nixosModule
      ];

      home.extra = [
        ./core
        ./modules
        ./capture.nix
        ./control.nix
        ./session.nix
        ./wallpaper.nix
      ];
    };

    tools.desktop = {
      launcher = "walker";
      lock-screen = "hyprlock";
      status-bar = "waybar";
      clipboard = "clipse";
      display-manager = "tuigreet";
      logout = "wlogout";
      notification = "swaync";
    };
  };

  nixpkgs.overlays = [
    (
      final: prev:
      let
        inherit (final) inputs base;
      in
      {
        hyprland = inputs.hyprland.packages.${final.stdenv.system}.hyprland;
        xdg-desktop-portal-hyprland =
          inputs.hyprland.packages.${final.stdenv.system}.xdg-desktop-portal-hyprland;

        hyprlandPlugins =
          prev.hyprlandPlugins
          // inputs.hyprland-plugins.packages.${final.stdenv.system}
          // {
            hyprexpo = inputs.hyprexpo.packages.${final.stdenv.system}.default;

            hyprsession = inputs.hyprsession.packages.${final.stdenv.system}.default.overrideAttrs (old: {
              patches = (old.patches or [ ]) ++ [ "${base.paths.patches}/hyprsession-ignore.patch" ];
              meta.mainProgram = "hyprsession";
            });

            hyprdrover = final.callPackage (
              {
                lib,
                rustPlatform,
                makeWrapper,
                libnotify,
              }:

              rustPlatform.buildRustPackage {
                pname = "hyprdrover";
                version = (lib.importTOML "${inputs.hyprdrover}/Cargo.toml").package.version;

                src = inputs.hyprdrover;

                cargoLock.lockFile = "${inputs.hyprdrover}/Cargo.lock";

                nativeBuildInputs = [ makeWrapper ];

                postInstall = ''
                  wrapProgram $out/bin/hyprdrover \
                    --suffix PATH : ${lib.makeBinPath [ libnotify ]}
                '';

                meta = {
                  description = "Lightweight session manager for Hyprland";
                  homepage = "https://github.com/S-Sigdel/hyprdrover";
                  mainProgram = "hyprdrover";
                  platforms = lib.platforms.linux;
                };
              }
            ) { };
          };
      }
    )
  ];
}
