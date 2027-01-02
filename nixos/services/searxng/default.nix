{ config, pkgs, ... }:
{
  services.searx = {
    enable = true;
    package = pkgs.searxng;
    runInUwsgi = false;
    environmentFile = config.sops.secrets."searxng/env".path;
    settings = {
      server = {
        bind_address = "127.0.0.1";
        port = 8888;
        image_proxy = true;
      };
      search.autocomplete = "duckduckgo";
    };
  };

  sops.secrets."searxng/env" = {
    sopsFile = ./main.enc.env;
    format = "dotenv";
    key = "";
  };
}
