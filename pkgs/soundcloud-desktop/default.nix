pkgs: {
  package = pkgs.callPackage (
    {
      lib,
      stdenv,
      appimageTools,
      fetchurl,
      makeDesktopItem,
      makeWrapper,
      base,
    }:
    let
      pname = "soundcloud-desktop";
      sources = lib.importJSON ./sources.json;
      inherit (sources) version;
      source = sources.${stdenv.hostPlatform.system};

      src = fetchurl { inherit (source) url hash; };

      contents = appimageTools.extract { inherit pname version src; };

      playerName = base.players.${pname};

      desktopItem = makeDesktopItem {
        name = pname;
        desktopName = "SoundCloud";
        comment = "Unofficial SoundCloud desktop client";
        exec = "${pname} %U";
        icon = pname;
        categories = [
          "AudioVideo"
          "Audio"
          "Music"
          "Player"
        ];
        startupWMClass = pname;
      };
    in
    appimageTools.wrapType2 {
      inherit pname version src;

      extraInstallCommands = ''
        install -Dm444 ${desktopItem}/share/applications/*.desktop -t $out/share/applications

        for icon in ${contents}/usr/share/icons/hicolor/*/apps/*.png; do
          [ -e "$icon" ] || continue
          size=$(basename "$(dirname "$(dirname "$icon")")")
          install -Dm444 "$icon" "$out/share/icons/hicolor/$size/apps/${pname}.png"
        done

        source "${makeWrapper}/nix-support/setup-hook"
        wrapProgram $out/bin/${pname} \
          --set PIPEWIRE_PROPS ${lib.escapeShellArg "{ application.name = ${playerName} }"} \
          --set PIPEWIRE_ALSA ${lib.escapeShellArg "{ stream.props = { node.name = ${playerName} application.name = ${playerName} media.name = ${playerName} } }"}
      '';

      meta = {
        description = "Unofficial SoundCloud desktop client";
        homepage = "https://github.com/zxcloli666/SoundCloud-Desktop";
        license = lib.licenses.mit;
        mainProgram = pname;
        platforms = [
          "x86_64-linux"
          "aarch64-linux"
        ];
      };
    }
  ) { inherit (pkgs) base; };

  updateScript = ./update.sh;
  updateRuntimeInputs = [
    pkgs.curl
    pkgs.jq
    pkgs.nix
  ];
}
