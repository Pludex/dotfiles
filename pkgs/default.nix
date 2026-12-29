{ base, ... }:
{
  myPkgs = {
    assets = ./assets;
    audio-manager = ./audio-manager;
    brightness-control = ./brightness-control;
    claude-desktop = ./claude-desktop;
    clipboard = ./clipboard;
    ctdozlite = ./ctdozlite;
    discord-phoenix = ./discord-phoenix;
    hyperbox = ./hyperbox;
    lobehub = ./lobehub;
    msbuild-ls = ./msbuild-ls;
    patchy-cnb = ./patchy-cnb;
    schemes = ./schemes;
    soundcloud = ./soundcloud;
    treesitter-kanata = ./treesitter-kanata;
    vaultwarden-sync = ./vaultwarden-sync;
    vivaldi-sync = ./vivaldi-sync;
    volume-control = ./volume-control;
    warp = ./warp;
    wps = ./wps;
    soundcloud-desktop = ./soundcloud-desktop;
    stream-tube-desktop = ./stream-tube-desktop;
    nix = ./nix;
    icons = ./icons;
    openleetcode = ./openleetcode;
    screenshot = ./screenshot;
    sklauncher = ./sklauncher;
    wallpapers = ./wallpapers;
    screenrecord = ./screenrecord;
    waycal = ./waycal;
  };

  nixpkgs.overlays = [
    (final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (pyFinal: _: {
          omniroute-clients = pyFinal.callPackage ./omniroute-clients { };
        })
      ];

      vimPlugins = prev.vimPlugins // {
        noice-nvim = prev.vimPlugins.noice-nvim.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            "${base.paths.patches}/noice.patch"
          ];
        });
      };
    })
  ];

  perSystem =
    { inputs', config, ... }:
    {
      inputPackages = {
        # waybar = inputs'.waybar.packages.default;
        # walker = inputs'.walker.packages.default;
      };

      ciPackages = {
        # inherit (config.inputPackages) waybar;
        inherit (inputs'.lanzaboote.packages) lzbt stub;
      };
    };
}
