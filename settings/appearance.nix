{ config, ... }:
{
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
        sizes.terminal = 9;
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

      inherit (config) themes;
      theme = name: config.themes.${name};
      base16Scheme = theme config.appearance.theme;
      polarity = base16Scheme.variant;
    })
  ];
}
