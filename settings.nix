{
  config,
  inputs,
  ...
}:
let
  base = config.base.pure;
in
{
  # ── Pure configuration (no pkgs dependency) ───────────────
  base.pure = {
    # User & system identity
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
      coding.gid = 1200;
      data.gid = 1201;
      hub.gid = 3000;
      secrets.gid = 3001;
    };

    # Locale & repository metadata
    repoGh = "https://github.com/Pludex/dotfiles";
    timeZone = "Asia/Ho_Chi_Minh";
    locale = "en_US.UTF-8";

    ignores = [
      ".direnv/"
    ];

    # Secrets, keys & binary caches
    age = {
      publicKey = "age1mwp4mujj0cq40sc4yn33el4lxaap86wlrxzhyf73h7ecsm0gx5yqas8pf0";
      # privateKeyPath = "${config.paths.abs.home}/.config/sops/age/keys.txt";
      privateKeyPath = "${config.paths.abs.secrets}/dotfiles.age-key.txt";
      defaultFile = "${config.paths.secretsEnc}/main.enc.yaml";

      ci = {
        publicKey = "age1m077twwycmrey02um3n9pu3qd0ngpg8z8k9jv5y78cpdr485c37sfpayj4";
        privateKeyEnv = "CI_AGE_KEY";
        defaultFile = "${config.paths.secretsEnc}/ci.enc.yaml";
      };
    };

    ssh = {
      pub = builtins.readFile "${config.paths.secrets}/ssh.pub";
      privateKeyPath = "${config.paths.abs.home}/.ssh/id_ed25519";
    };

    cachix = {
      main = {
        name = "pludex";
        publicKeys = [
          "pludex.cachix.org-1:CHPuiCwe8ATtUbq20FRCTt9mCuo5ieTwqSLcpODkL/Q="
        ];
      };

      nixvim = {
        name = "nixvim-pludex";
        publicKeys = [
          "nixvim-pludex.cachix.org-1:J3eXLKSlnee3m/2fdEu8mcUU1ldZbfBk0f82TpzZf24="
        ];
      };
    };

    binary-cache = {
      "https://nix-community.cachix.org" =
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
      "https://pludex.cachix.org" = "pludex.cachix.org-1:CHPuiCwe8ATtUbq20FRCTt9mCuo5ieTwqSLcpODkL/Q=";
      "https://nixvim-pludex.cachix.org" =
        "nixvim-pludex.cachix.org-1:J3eXLKSlnee3m/2fdEu8mcUU1ldZbfBk0f82TpzZf24=";
      "https://hyprland.cachix.org" =
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=";
      "https://niri-epireyn.cachix.org" =
        "niri-epireyn.cachix.org-1:tlVyFN7CtsDT+ZcLPS+ekFWeT1X6X4OqvWqbBMyIzFA=";
      "https://walker.cachix.org" = "walker.cachix.org-1:fG8q+uAaMqhsMxWjwvk0IMb4mFPFLqHjuvfwQxE4oJM=";
      "https://walker-git.cachix.org" =
        "walker-git.cachix.org-1:vmC0ocfPWh0S/vRAQGtChuiZBTAe4wiKDeyyXM0/7pM=";
      "https://doom-emacs-unstraightened.cachix.org" =
        "doom-emacs-unstraightened.cachix.org-1:O5oOlRPnmQEvVaFyuMTmthCEooHbrg54WgSLR07tmg4=";
    };

    # Media players & browser profiles
    players = {
      music = "soundcloud_desktop";
      musicIcon = " ";
      soundcloud = "SoundColud";
      soundcloud-desktop = "soundcloud_desktop";
    };

    vivaldi = {
      profiles = {
        work = {
          nameDir = "Default";
        };
        society = {
          nameDir = "Profile 1";
        };
      };
    };

    # Helpers
    inherit (config.paths) abs;
    group = name: base.groups.${name};
    app = name: base.apps.${name} or (throw "app: '${name}' is not defined");
  };

  # ── Paths (repo sources & host filesystem paths) ──────────
  paths = {
    # Repository directories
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

    # Absolute machine paths
    abs = rec {
      home = "/home/${base.username}";
      hub = "/hub";
      workspaces = "${hub}/workspaces";
      secrets = "${hub}/secrets";
      dotfiles-ref = "${hub}/dotfiles";

      dotfiles = "${workspaces}/dotfiles";
      emacs = "${dotfiles}/emacs";
      dotfilesBot = "${workspaces}/dotfiles-bot";
      # secretsEnc = "${config.paths.abs.dotfilesBot}/secrets";
    };
  };

  # ── Pkgs-dependent tools & environment ───────────────────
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
          # pager = "bat --plain --pager='less -FR'";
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

  # ── Mixed appearance, theme & color schemes ───────────────
  base.mixed = [
    (pkgs: rec {
      # Typography & cursor/icon themes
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

      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Original-Classic";
        size = 22;
      };

      # Compositor opacity & blur settings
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

      # Active scheme & theme definitions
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

        kanagawa-dragon = {
          name = "kanagawa-dragon";
          author = "rebelot, ported by Lenny Lizowzskiy";
          variant = "dark";
          palette = {
            base00 = "181616";
            base01 = "0d0c0c";
            base02 = "2d4f67";
            base03 = "a6a69c";
            base04 = "7fb4ca";
            base05 = "c5c9c5";
            base06 = "938aa9";
            base07 = "c5c9c5";
            base08 = "c4746e";
            base09 = "e46876";
            base0A = "c4b28a";
            base0B = "8a9a7b";
            base0C = "8ea4a2";
            base0D = "8ba4b0";
            base0E = "a292a3";
            base0F = "7aa89f";
          };
        };

        kanagawa-wave = {
          name = "kanagawa-wave";
          author = "rebelot, ported by montdor";
          variant = "dark";
          palette = {
            base00 = "1f1f28";
            base01 = "2a2a37";
            base02 = "223249";
            base03 = "727169";
            base04 = "c8c093";
            base05 = "dcd7ba";
            base06 = "938aa9";
            base07 = "363646";
            base08 = "c34043";
            base09 = "ffa066";
            base0A = "dca561";
            base0B = "98bb6c";
            base0C = "7fb4ca";
            base0D = "7e9cd8";
            base0E = "957fb8";
            base0F = "d27e99";
          };
        };

        neofusion = {
          name = "neofusion";
          author = "diegoulloao";
          variant = "dark";
          palette = {
            base00 = "06101e";
            base01 = "031b26";
            base02 = "06364b";
            base03 = "22536f";
            base04 = "008da3";
            base05 = "66def9";
            base06 = "e2d9c5";
            base07 = "e2d9c5";
            base08 = "fd5e3a";
            base09 = "fa7a61";
            base0A = "e8e5b5";
            base0B = "35b5ff";
            base0C = "66def9";
            base0D = "008da3";
            base0E = "ec30ac";
            base0F = "fc9487";
          };
        };
      };
    })
  ];

  # ── Module specialArgs ────────────────────────────────────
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
