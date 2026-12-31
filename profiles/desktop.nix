{
  profiles.desktop = {
    desktop = "hyprland";
    modules = {
      home = {
        apps = [
          "obsidian"
          "sklauncher"
          "soundcloud"
          # "spotify"
          "vivaldi"
          "stream-tube-desktop"
          "ctdozlite"
          # "freeoffice"
          "discord-phoenix"
          "hyperbox"
          "wps"
          # "zalo"
        ];

        programs = [
          "htop"
          "pgcli"
          "powershell"
          "aria2"
          "fastfetch"
          "nushell"
          "quiz-bot"
          "statix"
          "warp"
          "wezterm"
          "zsh"

          "atuin"
          "bash"
          "bat"
          "btop"
          "carapace"
          "cava"
          "delta"
          "direnv"
          # "emacs"
          "eza"
          "fd"
          "fish"
          "fzf"
          "gh"
          "ghostty"
          "kitty"
          "lazygit"
          "mpv"
          # "nh"
          "nix-index"
          "nix-your-shell"
          "nixvim"
          "ripgrep"
          "starship"
          "superfile"
          "yazi"
          "zoxide"
          "vscode"
        ];

        services = [
          "audio-manager"
        ];

        develop = [
          "dotnet"
        ];

        packages = [
          "desktop"
          "nix-dev"
          "utils"
        ];
      };

      nixos = {
        services = [
          "postgresql"
          "envfs"
          "ngrok"
          "vaultwarden"
          "kmscon"
          "searxng"
        ];

        virtualisation = [
          "podman"
        ];

        apps = [
          "steam"
        ];
      };
    };

    features = [
      # "hermes-agent"
      "omniroute"
    ];
  };
}
