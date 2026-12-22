pkgs: {
  package = pkgs.callPackage (
    {
      lib,
      appimageTools,
      fetchurl,
      makeDesktopItem,
    }:

    let
      pname = "streamtube";
      source = (lib.importJSON ./input.json).amd64;
      inherit (source) version;

      src = fetchurl {
        inherit (source) url;
        hash = source.sha256;
      };

      contents = appimageTools.extract { inherit pname version src; };

      desktopItem = makeDesktopItem {
        name = pname;
        desktopName = "Stream Tube";
        genericName = "YouTube Client";
        comment = "Watch YouTube without ads";
        exec = "streamtube %U";
        icon = pname;
        categories = [
          "AudioVideo"
          "Video"
          "Network"
        ];
      };
    in
    appimageTools.wrapType2 {
      inherit pname version src;

      extraPkgs =
        pkgs: with pkgs; [
          deno
          ffmpeg
          libva
          libxkbcommon
          vulkan-loader
          wayland
          yt-dlp
        ];

      extraInstallCommands = ''
        mkdir -p $out/share
        cp -r ${desktopItem}/share/applications $out/share/
        cp -r ${contents}/usr/share/icons $out/share/
      '';

      meta = {
        description = "Native YouTube client with SponsorBlock, DeArrow and Return YouTube Dislike";
        homepage = "https://github.com/Avaneesh-Inamdar/Stream-Tube-Desktop";
        license = lib.licenses.mit;
        mainProgram = pname;
        platforms = [ "x86_64-linux" ];
        sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      };
    }
  ) { };

  updateScript = ./update.sh;
}
