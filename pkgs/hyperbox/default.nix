{
  lib,
  appimageTools,
  fetchurl,
  makeWrapper,
  curl,
  jq,
  gawk,
  diffutils,
}:
let
  pname = "hyperbox";
  source = lib.importJSON ./source.json;
  inherit (source) version;

  contents = appimageTools.extract {
    inherit pname version;
    src = fetchurl { inherit (source) url hash; };
    # Without the Velopack helper the app cannot update itself.
    postExtract = ''
      rm $out/usr/bin/UpdateNix
    '';
  };
in
{
  package = appimageTools.wrapAppImage {
    inherit pname version;
    src = contents;

    extraPkgs =
      pkgs: with pkgs; [
        libGL
        fontconfig
        freetype
        wayland
        libgpg-error
        e2fsprogs
      ];

    nativeBuildInputs = [ makeWrapper ];

    extraInstallCommands = ''
      # Host Qt paths would mix incompatible plugins into the bundled Qt.
      wrapProgram $out/bin/hyperbox \
        --unset QT_PLUGIN_PATH \
        --unset QML_IMPORT_PATH \
        --unset QML2_IMPORT_PATH

      install -Dm644 ${contents}/usr/share/applications/email.hyperbox.Hyperbox.desktop -t $out/share/applications
      install -Dm644 ${contents}/usr/share/metainfo/email.hyperbox.Hyperbox.metainfo.xml -t $out/share/metainfo
      cp -r ${contents}/usr/share/icons $out/share/

      install -d $out/share/dbus-1/services
      printf '[D-BUS Service]\nName=email.hyperbox.Hyperbox\nExec=%s --background\n' \
        $out/bin/hyperbox > $out/share/dbus-1/services/email.hyperbox.Hyperbox.service
    '';

    meta = {
      description = "Fast email client written in Rust";
      homepage = "https://hyperbox.email";
      license = lib.licenses.gpl3Plus;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      mainProgram = "hyperbox";
      platforms = [ "x86_64-linux" ];
    };
  };

  updateScript = ./update.sh;
  updateRuntimeInputs = [
    curl
    jq
    gawk
    diffutils
  ];
  ci.cache = "main";
}
