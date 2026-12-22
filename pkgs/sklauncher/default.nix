pkgs: {
  package = pkgs.callPackage (
    {
      lib,
      appimageTools,
      fetchurl,
      makeDesktopItem,
    }:

    let
      pname = "sklauncher";
      source = lib.importJSON ./source.json;
      inherit (source) version;

      src = fetchurl {
        inherit (source) url;
        hash = source.sha256;
      };

      contents = appimageTools.extract { inherit pname version src; };

      desktopItem = makeDesktopItem {
        name = pname;
        desktopName = "SKlauncher";
        comment = "An alternative Minecraft launcher";
        exec = pname;
        icon = pname;
        categories = [ "Game" ];
        terminal = false;
      };
    in
    appimageTools.wrapType2 {
      inherit pname version src;

      extraPkgs = p: [
        p.alsa-lib
        p.flite
        p.glfw
        p.libGL
        p.libglvnd
        p.libpulseaudio
        p.openal
        p.pciutils
        p.udev
        p.vulkan-loader
        p.xrandr
        p.libX11
        p.libXcursor
        p.libXext
        p.libXi
        p.libXinerama
        p.libXrandr
        p.libXxf86vm
      ];

      extraInstallCommands = ''
        install -Dm444 -t $out/share/applications ${desktopItem}/share/applications/*.desktop

        if [ -d ${contents}/usr/share/icons ]; then
          cp -r ${contents}/usr/share/icons $out/share/
        fi
      '';

      meta = {
        description = "An alternative Minecraft launcher";
        homepage = "https://github.com/sklauncher/binaries";
        license = lib.licenses.unfree;
        sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
        platforms = [ "x86_64-linux" ];
        mainProgram = pname;
      };
    }
  ) { };

  updateScript = ./update.sh;
}
