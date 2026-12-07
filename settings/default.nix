{ lib, ... }:
let
  inherit (lib) mkOption types;

  hex = types.strMatching "[0-9a-fA-F]{6}";

  palette = types.submodule {
    options = lib.genAttrs (map (k: "base${k}") [
      "00"
      "01"
      "02"
      "03"
      "04"
      "05"
      "06"
      "07"
      "08"
      "09"
      "0A"
      "0B"
      "0C"
      "0D"
      "0E"
      "0F"
    ]) (_: mkOption { type = hex; });
  };

  theme = types.submodule {
    options = {
      name = mkOption { type = types.str; };
      author = mkOption {
        type = types.str;
        default = "";
      };
      variant = mkOption {
        type = types.enum [
          "dark"
          "light"
        ];
      };
      palette = mkOption { type = palette; };
    };
  };

  group = types.submodule {
    options.gid = mkOption { type = types.ints.unsigned; };
  };

  app = types.submodule {
    options = {
      username = mkOption { type = types.str; };
      uid = mkOption { type = types.ints.unsigned; };
      home = mkOption { type = types.str; };
      data = mkOption { type = types.str; };

      network = {
        bindAddress = mkOption {
          type = types.str;
          default = "127.0.0.1";
        };
        exposure = mkOption {
          type = types.enum [
            "none"
            "loopback"
            "lan"
            "public"
          ];
          default = "loopback";
        };
        ports = mkOption {
          type = types.attrsOf types.port;
          default = { };
        };
      };

      extra = mkOption {
        type = types.lazyAttrsOf types.raw;
        default = { };
      };
    };
  };
in
{
  options = {
    identity = {
      name = mkOption { type = types.str; };
      username = mkOption { type = types.str; };
      uid = mkOption { type = types.ints.unsigned; };
      gid = mkOption { type = types.ints.unsigned; };
      email = {
        main = mkOption { type = types.str; };
        sub = mkOption { type = types.str; };
      };
      timeZone = mkOption {
        type = types.str;
        default = "UTC";
      };
      locale = mkOption {
        type = types.str;
        default = "en_US.UTF-8";
      };
      repoGh = mkOption {
        type = types.str;
        default = "";
      };
    };

    groups = mkOption {
      type = types.attrsOf group;
      default = { };
    };

    apps = mkOption {
      type = types.attrsOf app;
      default = { };
    };

    themes = mkOption {
      type = types.attrsOf theme;
      default = { };
    };

    appearance.theme = mkOption {
      type = types.str;
      default = "carbonfox";
    };
  };

  imports = [
    ./appearance.nix
    ./environment.nix
    ./identity.nix
    ./secrets.nix
    ./themes.nix
  ];
}
