{
  pkgs,
  meta,
  ...
}:
let
  inherit (meta) desktop;
  compositors = {
    hyprland = {
      prettyName = "Hyprland";
      binPath = "/run/current-system/sw/bin/Hyprland";
    };
    mango = {
      prettyName = "MangoWC";
      binPath = "/run/current-system/sw/bin/mango";
    };
  };
  compositor =
    compositors.${desktop}
      or (throw "modules.nixos.services.tuigreet: unable to find the compositor for desktop '${desktop}'");
in
{
  programs.uwsm = {
    enable = true;
    waylandCompositors.${desktop} = compositor // {
      comment = "${compositor.prettyName} managed by UWSM";
    };
  };

  services.greetd = {
    enable = true;

    settings = {
      default_session = {
        user = "greeter";
        command =
          "${pkgs.tuigreet}/bin/tuigreet"
          + " --time"
          + " --remember"
          + " --asterisks"
          + " --sessions /run/current-system/sw/share/wayland-sessions:/etc/xdg/wayland-sessions"
          + " --cmd 'uwsm start ${desktop}'";
      };
    };
  };

  services.logind.settings.Login.HandlePowerKey = "ignore";
}
