{ config, inputs, ... }:
{
  paths = {
    flake = inputs.self;
    secretsEnc = ../secrets;
    desktops = ../desktops;
    commonDesktop = ../desktops/common;
    emacs = ../emacs;
    hosts = ../hosts;
    libx = ../lib;
    modules = ../modules;
    overlays = ../overlays;
    patches = ../patches;
    pkgs = ../pkgs;
    profiles = ../profiles;

    nixos = {
      root = ../nixos;
      apps = ../nixos/apps;
      containers = ../nixos/containers;
      programs = ../nixos/programs;
      services = ../nixos/services;
      virtualisation = ../nixos/virtualisation;
    };

    home = {
      root = ../home;
      apps = ../home/apps;
      develop = ../home/develop;
      ides = ../home/ides;
      programs = ../home/programs;
      services = ../home/services;
    };

    nixvim = {
      root = ../nixvim;
      languages = ../nixvim/languages;
    };

    abs = rec {
      home = "/home/${config.identity.username}";
      hub = "/hub";
      workspaces = "${hub}/workspaces";
      secrets = "${hub}/secrets";
      dotfiles-ref = "${hub}/dotfiles";
      var = "${hub}/var";

      dotfiles = "${workspaces}/dotfiles";
      emacs = "${dotfiles}/emacs";
      dotfilesBot = "${workspaces}/dotfiles-bot";
    };
    rela = {
      pkgs = "pkgs/";
    };
  };

  base.pure = {
    inherit (config.paths) abs;

    # Schema-backed app registry. Legacy definitions still in base.pure.apps
    # are merged in, so hermes keeps working until it is migrated.
    inherit (config) apps;

    group = name: config.groups.${name};
    app = name: config.base.pure.apps.${name} or (throw "app: '${name}' is not defined");
  };

  base.withPkgs = [
    (
      pkgs:
      let
        inherit (pkgs) lib;
        coding-tui = pkgs.writeShellScriptBin "coding-tui" ''
          exec coding --tui "$@"
        '';
      in
      {
        tools = {
          shell = pkgs.fish;
          editor = pkgs.myPkgs.coding;
          browser = pkgs.vivaldi;
          pager = pkgs.bat;
          term = pkgs.ghostty;

          shellAliases = {
            cd = "z";
            cat = "bat";
            less = "bat";
            nano = "coding";
            grep = "grep";
            find = "fd";
            tree = "eza -T";
          };

          envvars = {
            EDITOR = "${lib.getExe coding-tui}";
            VISUAL = "${lib.getExe coding-tui}";
            BROWSER = "vivaldi-work";
          };
        };
      }
    )
  ];

  base.specialArgs = [
    { inherit inputs; }
    (pkgs: {
      sPkgs = pkgs.stable;
      stablePkgs = pkgs.stable;
      inherit (pkgs) myPkgs;
    })
  ];
}
