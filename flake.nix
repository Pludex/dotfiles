{
  description = "Pludex dotfiles";

  nixConfig = {
    extra-substituters = [
      "https://pludex.cachix.org"
      "https://nixvim-pludex.cachix.org"
    ];
    extra-trusted-public-keys = [
      "pludex.cachix.org-1:CHPuiCwe8ATtUbq20FRCTt9mCuo5ieTwqSLcpODkL/Q="
      "nixvim-pludex.cachix.org-1:J3eXLKSlnee3m/2fdEu8mcUU1ldZbfBk0f82TpzZf24="
    ];
  };

  outputs = inputs: ((import ./flake { inherit inputs; }).mkDotfiles { });
  inputs = {
    # core
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/61b7c44c4073f0b827768aff0049561b5110ea5a";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # flake-compat.url = "github:edolstra/flake-compat";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # system
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    chaotic = {
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-virt = {
      url = "github:AshleyYakeley/NixVirt";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/v0.7.0";

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # home

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # theme

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin.url = "github:catppuccin/nix";

    schemes = {
      url = "github:tinted-theming/schemes/a70da1dab18008023cfd55a94053f3b6cab4f86e";
      flake = false;
    };

    wps-fonts = {
      url = "github:ferion11/ttf-wps-fonts";
      flake = false;
    };

    # wm / desktop

    niri = {
      # url = "github:sodiboo/niri-flake";
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-stable.follows = "nixpkgs-stable";
    };

    MangoWM = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland = {
      url = "github:hyprwm/hyprland/v0.57.2";
      # inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins/v0.57.0";
      inputs.nixpkgs.follows = "nixpkgs-stable";
      inputs.hyprland.follows = "hyprland";
    };

    hyprexpo = {
      url = "github:sandwichfarm/hyprexpo/v0.57.1";
      inputs.nixpkgs.follows = "nixpkgs-stable";
      inputs.hyprland.follows = "hyprland";
    };

    hyprsession = {
      url = "github:joshurtree/hyprsession/v0.2.1";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    hyprdrover = {
      url = "github:S-Sigdel/hyprdrover/v1.0.1";
      flake = false;
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # desktop shell / utilities

    waybar = {
      url = "github:Alexays/Waybar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    waycal = {
      url = "github:forrestknight/waycal";
      flake = false;
    };

    nsticky = {
      url = "github:lonerOrz/nsticky";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # walker = {
    #   url = "github:abenz1267/walker";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # terminal / shell

    wezterm-types = {
      url = "github:/DrKJeff16/wezterm-types";
      flake = false;
    };

    ghostty-cursor = {
      url = "github:hced/ghostty-cursor-trails";
      flake = false;
    };

    nushell-highlight = {
      url = "git+https://github.com/cptpiepmatz/nu-plugin-highlight?submodules=1";
      flake = false;
    };

    # editors / ide

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # msbuild-project-tools-server = {
    #   url = "github:/tintoy/msbuild-project-tools-server";
    #   flake = false;
    # };

    emacs-overlays = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-stable.follows = "nixpkgs-stable";
    };

    doom-emacs = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.emacs-overlay.follows = "emacs-overlays";
    };

    vscode-extensions.url = "github:nix-community/nix-vscode-extensions";

    jetbrains-plugins = {
      url = "github:nix-community/nix-jetbrains-plugins";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    neofusion = {
      url = "github:diegoulloao/neofusion.nvim";
      flake = false;
    };

    # browser

    nix-firefox-addons = {
      url = "github:osipog/nix-firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-mods = {
      url = "github:datguypiko/Firefox-Mod-Blur";
      flake = false;
    };

    firefox-mods-2 = {
      url = "github:MrOtherGuy/firefox-csshacks";
      flake = false;
    };

    # apps

    obsidian-extensions = {
      url = "github:karaolidis/nix-obsidian-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sunix = {
      url = "github:gvolpe/sunix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openleetcode = {
      url = "github:mbucko/openleetcode";
      flake = false;
    };

    zalo-for-linux = {
      url = "github:VN-Linux-Family/zalo-for-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # AI
    omniroute = {
      url = "github:diegosouzapw/OmniRoute";
      flake = false;
    };

    hermes-agent = {
      url = "github:NousResearch/hermes-agent/pull/152542/head";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    lobehub = {
      url = "github:lobehub/lobehub";
      flake = false;
    };

    oh-my-hermes = {
      url = "github:rlaope/oh-my-hermes/v4.0.8";
      flake = false;
    };

    hermes-desktop-theme-pack = {
      url = "github:CliffWade/hermes-desktop-theme-pack/v1.3.0";
      flake = false;
    };

    android-remote-control-mcp = {
      url = "github:danielealbano/android-remote-control-mcp";
      flake = false;
    };

    llm-agent = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
