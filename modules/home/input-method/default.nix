{
  pkgs,
  lib,
  meta,
  ...
}:
{
  config = lib.mkIf meta.isGraphical {
    i18n.inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5.addons = with pkgs; [
        # fcitx5-bamboo
        fcitx5-lotus

        fcitx5-gtk
        # qt6Packages.fcitx5-configtool
      ];
      fcitx5.waylandFrontend = true;
    };

    stylix.targets.fcitx5.enable = false;

    xdg.configFile."fcitx5/config".source = ./fcitx5/config;
    xdg.configFile."fcitx5/profile".source = ./fcitx5/profile;
    xdg.configFile."fcitx5/conf/clipboard.conf".source = ./fcitx5/conf/clipboard.conf;
    xdg.configFile."fcitx5/conf/notifications.conf".source = ./fcitx5/conf/notifications.conf;
    xdg.configFile."fcitx5/conf/keyboard.conf".source = ./fcitx5/conf/keyboard.conf;
    xdg.configFile."fcitx5/conf/lotus.conf".source = ./fcitx5/conf/lotus.conf;
    xdg.configFile."fcitx5/conf/lotus-app-rules.conf".source = ./fcitx5/conf/lotus-app-rules.conf;
    xdg.configFile."fcitx5/conf/lotus-custom-keymap.conf".source =
      ./fcitx5/conf/lotus-custom-keymap.conf;
    xdg.configFile."fcitx5/conf/lotus-macro-table.conf".source = ./fcitx5/conf/lotus-macro-table.conf;
    xdg.configFile."fcitx5/conf/quickphrase.conf".source = ./fcitx5/conf/quickphrase.conf;
    xdg.configFile."fcitx5/conf/unicode.conf".source = ./fcitx5/conf/unicode.conf;

    home.sessionVariables = {
      GTK_IM_MODULE = lib.mkForce "fcitx";
      QT_IM_MODULE = lib.mkForce "fcitx";
      XMODIFIERS = lib.mkForce "@im=fcitx";
      SDL_IM_MODULE = lib.mkForce "fcitx";
      GLFW_IM_MODULE = lib.mkForce "fcitx";
    };

    wayland.windowManager.hyprland.settings = {
      env = [
        {
          _args = [
            "XMODIFIERS"
            "@im=fcitx"
          ];
        }
        {
          _args = [
            "GTK_IM_MODULE"
            "fcitx"
          ];
        }
        {
          _args = [
            "QT_IM_MODULE"
            "fcitx"
          ];
        }
        {
          _args = [
            "SDL_IM_MODULE"
            "fcitx"
          ];
        }
      ];
    };
  };
}
