{ config, pkgs, ... }:
let
  downloadDir = "${config.home.homeDirectory}/Downloads";
  stateDir = "${config.xdg.stateHome}/aria2";
  sessionFile = "${stateDir}/aria2.session";
  rpcSecretPath = config.sops.secrets."tokens/aria2".path;

  aria2Start = pkgs.writeShellScript "aria2-start" ''
    ${pkgs.coreutils}/bin/mkdir -p "${stateDir}"
    ${pkgs.coreutils}/bin/touch -a "${sessionFile}"
    secret="$(${pkgs.coreutils}/bin/tr -d '\r\n' < "${rpcSecretPath}")"
    exec ${config.programs.aria2.package}/bin/aria2c \
      --conf-path="${config.xdg.configHome}/aria2/aria2.conf" \
      # --rpc-secret="$secret"
  '';
in
{
  sops.secrets."tokens/aria2" = { };

  programs.aria2 = {
    enable = true;

    settings = {
      dir = downloadDir;
      continue = true;

      # Multi-connection & performance
      max-concurrent-downloads = 5;
      max-connection-per-server = 16;
      min-split-size = "4M";
      split = 16;
      file-allocation = "falloc";
      disk-cache = "64M";

      # Session & state persistence
      input-file = sessionFile;
      save-session = sessionFile;
      save-session-interval = 30;
      auto-save-interval = 30;

      # Retry & timeouts
      max-tries = 5;
      retry-wait = 3;
      connect-timeout = 15;
      timeout = 30;

      # BitTorrent & Magnet optimizations
      enable-dht = true;
      enable-dht6 = true;
      enable-peer-exchange = true;
      bt-enable-lpd = true;
      bt-max-peers = 128;
      bt-request-peer-speed-limit = "500K";
      seed-ratio = 0.0;
      seed-time = 0;

      # RPC server (for browser extensions / TUI frontends)
      enable-rpc = true;
      rpc-listen-all = false;
      rpc-listen-port = 6800;
      rpc-allow-origin-all = true;
    };
  };

  systemd.user.services.aria2 = {
    Unit = {
      Description = "Aria2 download manager daemon";
      After = [
        "network-online.target"
        "sops-nix.service"
      ];
      Wants = [ "network-online.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = "${aria2Start}";
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
