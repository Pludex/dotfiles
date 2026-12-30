{
  profiles.live = {
    desktop = "hyprland";
    modules = {
      home = {
        apps = [
          "vivaldi"
        ];

        programs = [
          "fish"
          "starship"
          "zoxide"
          "fzf"
          "fd"
          "ripgrep"
          "eza"
          "bat"
          "btop"
          "direnv"
          "nh"
          "ghostty"
          "statix"
          "nixvim"
        ];

        services = [
          "clipse"
        ];

        develop = [ ];

        packages = [
          "utils"
        ];
      };

      nixos = {
        services = [
          "envfs"
        ];
      };
    };

    features = [ ];
  };
}
