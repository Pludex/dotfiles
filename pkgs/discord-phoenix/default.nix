{
  lib,
  stdenvNoCC,
  fetchurl,
  brotli,
  buildFHSEnv,
  makeDesktopItem,
  curl,
  jq,
  nix,
}:
let
  source = lib.importJSON ./sources.json;

  # Matches the Wayland app_id so the taskbar can associate the window.
  appId = "com.discord.libdiscord";

  meta = {
    description = "Discord Phoenix, the Rust rewrite of the Discord desktop client";
    homepage = "https://discord.com/";
    license = lib.licenses.unfree;
    mainProgram = "discord-phoenix";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };

  unwrapped = stdenvNoCC.mkDerivation {
    pname = "discord-phoenix-unwrapped";
    inherit (source) version;
    src = fetchurl { inherit (source) url hash; };

    nativeBuildInputs = [ brotli ];
    dontUnpack = true;
    # Prebuilt CEF payload runs inside the FHS env.
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/opt/discord-phoenix
      brotli -d < $src | tar xf - --strip-components=1 -C $out/opt/discord-phoenix
      runHook postInstall
    '';

    inherit meta;
  };

  # The Phoenix bundle ships no icon, so take it from the classic tarball.
  icon = fetchurl {
    name = "discord-icon.png";
    url = "https://stable.dl2.discordapp.net/distro/app/stable/linux/x64/1.0.175/Discord.tar.gz";
    hash = "sha256-QBYLFYAvJ5hEe4CAcQiEVQe+iGYxKPnRx1kxOeKwXhU=";
    downloadToTemp = true;
    postFetch = ''
      tar xzf $downloadedFile Discord/discord.png -O > $out
    '';
  };

  desktopItem = makeDesktopItem {
    name = appId;
    desktopName = "Discord";
    genericName = "Internet Messenger";
    comment = "Discord Phoenix, the Rust desktop client";
    exec = "discord-phoenix %U";
    icon = appId;
    startupWMClass = appId;
    categories = [
      "Network"
      "InstantMessaging"
    ];
    keywords = [
      "discord"
      "phoenix"
      "chat"
      "voice"
    ];
  };
in
{
  package = buildFHSEnv {
    pname = "discord-phoenix";
    inherit (source) version;

    targetPkgs =
      pkgs: with pkgs; [
        (lib.getLib stdenv.cc.cc)
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        cairo
        cups
        dbus
        expat
        fontconfig
        freetype
        gdk-pixbuf
        glib
        gtk3
        libappindicator
        libdbusmenu
        libdrm
        libgbm
        libglvnd
        libnotify
        libpulseaudio
        libuuid
        libva
        libx11
        libxcb
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxi
        libxkbcommon
        libxrandr
        libxrender
        libxscrnsaver
        libxtst
        nspr
        nss
        pango
        pciutils
        pipewire
        systemdLibs
        vulkan-loader
        wayland
      ];

    runScript = "${unwrapped}/opt/discord-phoenix/bin/discord-phoenix";

    extraInstallCommands = ''
      install -Dm644 ${desktopItem}/share/applications/${appId}.desktop \
        -t $out/share/applications
      install -Dm644 ${icon} $out/share/icons/hicolor/256x256/apps/${appId}.png
    '';

    passthru = { inherit unwrapped; };
    inherit meta;
  };

  updateScript = ./update.sh;
  updateRuntimeInputs = [
    curl
    jq
    nix
  ];
  # Unfree binary: do not redistribute through a binary cache.
  ci.cache = null;
}
