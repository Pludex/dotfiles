{
  lib,
  appimageTools,
  fetchurl,
  curl,
  jq,
}:
let
  pname = "ctdozlite";
  source = lib.importJSON ./sources.json;
  inherit (source) version;

  src = fetchurl { inherit (source) url sha256; };

  contents = appimageTools.extract { inherit pname version src; };
in
{
  package = appimageTools.wrapType2 {
    inherit pname version src;

    # Libraries are dlopen'ed and tools are spawned at runtime; the AppImage bundles neither.
    extraPkgs =
      pkgs: with pkgs; [
        ffmpeg
        glib
        libcanberra-gtk3
        libglvnd
        libnotify
        libsecret
        libx11
        libxcb
        libxcursor
        libxi
        libxkbcommon
        libxrender
        pulseaudio
        wayland
        xdg-utils
        zenity
      ];

    extraInstallCommands = ''
      install -Dm444 ${contents}/ctdozlite.desktop -t $out/share/applications
      cp -r ${contents}/usr/share/icons $out/share/
    '';

    meta = {
      description = "Lightweight native Zalo client written in Rust";
      homepage = "https://github.com/ctdoteam1110/ctdozlite";
      license = with lib.licenses; [
        mit
        asl20
      ];
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      mainProgram = pname;
    };
  };

  updateScript = ./update.sh;
  updateRuntimeInputs = [
    curl
    jq
  ];
  ci.cache = "main";
}
