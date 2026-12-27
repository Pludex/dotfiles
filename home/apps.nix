{
  inputs,
  base,
  lib,
  ...
}:
let
  zaloPkg =
    pkgs: inputs:
    inputs.zalo-for-linux.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      dwarfs = pkgs.dwarfs.overrideAttrs {
        checkPhase = ''
          runHook preCheck
          ctest -j$NIX_BUILD_CORES -E 'dwarfsextract_format_test\.basic/\((pwb|raw|xar), (false|true)\)'
          runHook postCheck
        '';
      };
    };

  persist = dirs: {
    home.persistence."/persist".directories = map (d: {
      directory = d;
      mode = "0700";
    }) dirs;
  };

  # Merge app config with its persisted directories
  withPersist = dirs: config: lib.recursiveUpdate config (persist dirs);
in
{
  modules.home.apps = {
    bitwarden =
      { pkgs, ... }:
      withPersist [ ".config/Bitwarden" ] {
        home.packages = [ pkgs.stable.bitwarden-desktop ];
      };

    discord =
      { pkgs, ... }:
      withPersist [ ".config/discord" ] {
        home.packages = [ pkgs.discord ];
      };

    discord-phoenix =
      { pkgs, ... }:
      withPersist
        [
          ".local/share/discord-phoenix"
          ".local/state/discord-phoenix"
        ]
        {
          home.packages = [ pkgs.myPkgs.discord-phoenix ];
        };

    obsidian =
      { pkgs, ... }:
      withPersist [ ".config/obsidian" ] {
        programs.obsidian = {
          enable = true;
          package = pkgs.stable.obsidian;
          cli.enable = true;

          defaultSettings = {
            communityPlugins = with pkgs.stable.obsidianPlugins; [
              dataview
              obsidian-git
              obsidian-vimrc-support
            ];

            hotkeys = { };
          };

          vaults.main = {
            enable = true;
            target = "${base.abs.workspaces}/vaults/main";
          };
        };

        stylix.targets.obsidian.enable = true;
      };

    sklauncher =
      { pkgs, ... }:
      withPersist [ ".sklauncher" ] {
        home.packages = with pkgs; [
          myPkgs.sklauncher
        ];
      };

    soundcloud =
      { pkgs, ... }:
      withPersist
        [
          ".config/soundcloud-desktop"
          ".local/share/soundcloud"
          ".local/share/com.soundcloud.desktop"
        ]
        {
          home.packages = [
            pkgs.myPkgs.soundcloud-desktop
          ];
        };

    spotify =
      { pkgs, ... }:
      withPersist [ ".config/spotify" ] {
        home.packages = [
          (pkgs.spotify.overrideAttrs (old: {
            nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
            postFixup = (old.postFixup or "") + ''
              wrapProgram $out/bin/spotify \
                --add-flags "--enable-features=UseOzonePlatform --ozone-platform=wayland --enable-wayland-ime --wayland-text-input-version=3"
            '';
          }))
        ];
      };

    steam =
      { pkgs, ... }:
      withPersist
        [
          ".local/share/Steam"
          ".steam"
        ]
        {
          home.packages = [
            pkgs.steam
          ];
        };

    vivaldi =
      { pkgs, ... }:
      withPersist [ ".config/vivaldi" ] {
        home.packages = with pkgs; [
          vivaldi
          vivaldi-ffmpeg-codecs

          myPkgs.vivaldi-sync
        ];
      };

    wps =
      { pkgs, ... }:
      withPersist
        [
          ".config/Kingsoft"
          ".config/kingsoft"
          ".local/share/Kingsoft"
          ".local/share/wps-sandbox"
        ]
        {
          home.packages = [
            pkgs.myPkgs.wps
          ];
        };

    zalo =
      { inputs, pkgs, ... }:
      lib.recursiveUpdate {
        imports = [ inputs.zalo-for-linux.homeManagerModules.default ];

        programs.zalo = {
          enable = true;
          package = zaloPkg pkgs inputs;
        };
      } (persist [ ".config/ZaloData" ]);

    stream-tube-desktop =
      { pkgs, ... }:
      withPersist [ ".local/share/StreamTube" ] {
        home.packages = [
          pkgs.myPkgs.stream-tube-desktop
        ];
      };

    ctdozlite =
      { pkgs, ... }:
      withPersist [ ".local/share/ctdozlite" ] {
        home.packages = [
          pkgs.myPkgs.ctdozlite
        ];
      };

    freeoffice =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.freeoffice
        ];
      };

    hyperbox =
      { pkgs, ... }:
      withPersist [ ".hyperbox" ] {
        home.packages = [
          pkgs.myPkgs.hyperbox
        ];
      };
  };

  perSystem =
    { pkgs, ... }:
    {
      # ciPackages.zalo = zaloPkg pkgs inputs;
    };
}
