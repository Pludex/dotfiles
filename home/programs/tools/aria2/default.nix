{ config, ... }:
let
  downloadDir = "${config.home.homeDirectory}/Downloads";
  stateDir = "${config.xdg.stateHome}/aria2";
in
{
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
      input-file = "${stateDir}/aria2.session";
      save-session = "${stateDir}/aria2.session";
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
}
