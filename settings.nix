{
  config,
  inputs,
  ...
}:
let
  base = config.base.pure;
in
{
  base.pure = {
    # ── Identity ────────────────────────────────────────────
    name = "Pludex";
    username = "pludex";
    uid = 1001;
    gid = 100;

    email = {
      main = "pbc210.dev@gmail.com";
      sub = "baochaupham4096@gmail.com";
    };

    groups = {
      users-host.gid = 1002;
      data.gid = 1201;
      hub.gid = 3000;
      secrets.gid = 3001;
      coding.gid = 1200;
    };
    group = name: base.groups.${name};

    # ── Secrets / keys ──────────────────────────────────────
    age = {
      publicKey = "age1mwp4mujj0cq40sc4yn33el4lxaap86wlrxzhyf73h7ecsm0gx5yqas8pf0";
      # privateKeyPath = "${config.paths.abs.home}/.config/sops/age/keys.txt";
      privateKeyPath = "${config.paths.abs.secrets}/dotfiles.age-key.txt";
      defaultFile = "${config.paths.secretsEnc}/main.enc.yaml";
    };

    ssh = {
      pub = builtins.readFile "${config.paths.secrets}/ssh.pub";
      privateKeyPath = "${config.paths.abs.home}/.ssh/id_ed25519";
    };

    # ── Repo / locale ───────────────────────────────────────
    repoGh = "https://github.com/Pludex/dotfiles";
    timeZone = "Asia/Ho_Chi_Minh";
    locale = "en_US.UTF-8";

    # ── Helpers ─────────────────────────────────────────────
    inherit (config.paths) abs;
    app = name: base.apps.${name} or (throw "app: '${name}' is not defined");

    ignores = [
      ".direnv/"
    ];

    players = {
      music = "soundcloud_desktop";
      musicIcon = " ";
      soundcloud = "SoundColud";
      soundcloud-desktop = "soundcloud_desktop";
    };

    vivaldi = {
      profiles.work = {
        nameDir = "Default";
      };

      profiles.society = {
        nameDir = "Profile 1";
      };
    };
  };

  paths = {
    # ── Top-level dirs ──────────────────────────────────────
    flake = inputs.self;
    secretsEnc = ./secrets;
    desktops = ./desktops;
    commonDesktop = ./desktops/common;
    emacs = ./emacs;
    hosts = ./hosts;
    libx = ./lib;
    modules = ./modules;
    overlays = ./overlays;
    patches = ./patches;
    pkgs = ./pkgs;
    profiles = ./profiles;

    nixos = {
      root = ./nixos;
      apps = ./nixos/apps;
      containers = ./nixos/containers;
      programs = ./nixos/programs;
      services = ./nixos/services;
      virtualisation = ./nixos/virtualisation;
    };

    home = {
      root = ./home;
      apps = ./home/apps;
      develop = ./home/develop;
      ides = ./home/ides;
      programs = ./home/programs;
      services = ./home/services;
    };

    nixvim = {
      root = ./nixvim;
      languages = ./nixvim/languages;
    };

    # ── Absolute paths on the machine ───────────────────────
    abs = rec {
      home = "/home/${base.username}";
      dotfiles = "${workspaces}/dotfiles";
      emacs = "${dotfiles}/emacs";
      dotfilesBot = "${workspaces}/dotfiles-bot";
      # secretsEnc = "${config.paths.abs.dotfilesBot}/secrets";

      hub = "/hub";
      dotfiles-ref = "${hub}/dotfiles";
      workspaces = "${hub}/workspaces";
      secrets = "${hub}/secrets";
    };
  };

  # Needs pkgs everywhere
  base.withPkgs = [
    (
      pkgs:
      let
        inherit (pkgs) lib;
      in
      {
        tools = rec {
          shell = pkgs.fish;
          editor = pkgs.myPkgs.coding;
          browser = pkgs.vivaldi;
          # pager = "bat --plain --pager='less -FR'";
          pager = pkgs.bat;
          term = pkgs.ghostty;

          shellAliases = {
            cd = "z";
            cat = "bat";
            less = lib.getExe pager;
            nano = lib.getExe editor;
            grep = "grep";
            find = "fd";
            tree = "eza -T";
          };

          envvars = {
            EDITOR = "${lib.getExe editor}";
            BROWSER = "${pkgs.vivaldi}/bin/vivaldi-work";
          };
        };
      }
    )
  ];

  # Names, sizes and flags are pkgs-free and also land in pureBase
  base.mixed = [
    (pkgs: rec {
      fonts = {
        serif = {
          package = pkgs.noto-fonts;
          name = "Noto Serif";
        };

        sansSerif = {
          package = pkgs.nerd-fonts.ubuntu-sans;
          name = "UbuntuSans NF";
        };

        monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font";
        };

        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };

        sizes = {
          terminal = 9;
        };
      };

      icons = {
        package = pkgs.papirus-icon-theme;
        dark = "Papirus-Dark";
        light = "Papirus-Light";
      };

      opacity = {
        terminal = 0.5;
        applications = 0.9;
        desktop = 0.9;
        popups = 0.9;
        all = 0.75;
        all-nonfocus = 0.65;
      };

      blur = {
        brightness = 0.4;
        size = 2;
        passes = 3;
        noise = 0.0117;
        vibrancy = 0.1696;
        vibrancy_darkness = 0.0;
      };

      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Original-Classic";
        size = 22;
      };

      base16Scheme = theme "carbonfox";
      polarity = base16Scheme.variant;

      theme = name: themes.${name};
      themes = {
        carbonfox = {
          name = "carbonfox";
          author = "EdenEast";
          variant = "dark";
          palette = {
            base00 = "161616";
            base01 = "252525";
            base02 = "353535";
            base03 = "484848";
            base04 = "7b7c7e";
            base05 = "f2f4f8";
            base06 = "b6b8bb";
            base07 = "e4e4e5";
            base08 = "ee5396";
            base09 = "3ddbd9";
            base0A = "08bdba";
            base0B = "25be6a";
            base0C = "33b1ff";
            base0D = "78a9ff";
            base0E = "be95ff";
            base0F = "ff7eb6";
          };
        };

        oxocarbon-dark = {
          name = "oxocarbon-dark";
          author = "nyoom-engineering";
          variant = "dark";
          palette = {
            base00 = "161616";
            base01 = "2a2a2a";
            base02 = "404040";
            base03 = "5c5c5c";
            base04 = "d5d5d5";
            base05 = "f3f3f3";
            base06 = "ffffff";
            base07 = "ffffff";
            base08 = "ee5396";
            base09 = "3ddbd9";
            base0A = "08bdba";
            base0B = "42be65";
            base0C = "33b1ff";
            base0D = "78a9ff";
            base0E = "be95ff";
            base0F = "ff7eb6";
          };
        };

        cyberdream-muted = {
          name = "cyberdream-muted";
          author = "Scott McKendry";
          variant = "dark";
          palette = {
            base00 = "16181a";
            base01 = "1e2124";
            base02 = "3c4048";
            base03 = "7b8496";
            base04 = "7b8496";
            base05 = "ffffff";
            base06 = "16181a";
            base07 = "ffffff";
            base08 = "e8796f";
            base09 = "e3a875";
            base0A = "e3c875";
            base0B = "7ee088";
            base0C = "7ed8e8";
            base0D = "78a8e8";
            base0E = "b07ee8";
            base0F = "e878d8";
          };
        };
      };
    })
  ];

  base.specialArgs = [
    {
      inherit inputs;
    }

    (pkgs: {
      sPkgs = pkgs.stable;
      stablePkgs = pkgs.stable;
      inherit (pkgs) myPkgs;
    })
  ];
}
