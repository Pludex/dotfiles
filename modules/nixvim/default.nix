{
  modules.nixvim = {
    commons = [
      ({ pkgs, ... }: {
        extraPlugins = with pkgs.vimPlugins; [
          plenary-nvim
        ];

        extraConfigVim = ''
          unlet $BAT_THEME
        '';
      })

      ./diagnostic.nix
      ./groups-map.nix
      ./keymaps.nix
      ./options.nix
      ./modules/maps.nix
    ];
  };

  imports = [
    ./languages/data.nix
    ./languages/docs.nix
    ./languages/dotnet.nix
    ./languages/scripting.nix
    ./languages/system.nix
    ./languages/web.nix

    ./themes.nix
    ./plugins
  ];
}
