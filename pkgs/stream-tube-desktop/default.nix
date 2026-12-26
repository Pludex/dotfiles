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

      # Drop the bundled libva so the system one can load current VA-API drivers
      contents = appimageTools.extract {
        inherit pname version src;
        postExtract = "rm $out/usr/lib/libva*.so*";
      };

      desktopItem = makeDesktopItem {
        name = pname;
        desktopName = "Stream Tube";
        genericName = "YouTube Client";
        comment = "Watch YouTube without ads";
        exec = "streamtube %U";
        icon = pname;
        startupWMClass = pname;
        categories = [
          "AudioVideo"
          "Video"
          "Network"
        ];
        mimeTypes = [ "x-scheme-handler/streamtube" ];
      };
    in
    appimageTools.wrapAppImage {
      inherit pname version;
      src = contents;

      extraPkgs =
        pkgs: with pkgs; [
          cacert
          deno
          ffmpeg-headless
          libva
          yt-dlp
        ];

      profile = ''
        export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
        export SSL_CERT_DIR=/etc/ssl/certs
      '';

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
