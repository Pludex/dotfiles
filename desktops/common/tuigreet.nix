{
  config,
  pkgs,
  meta,
  ...
}:
let
  inherit (meta) desktop;

  compositors = {
    hyprland = {
      prettyName = "Hyprland";
      package = config.programs.hyprland.package;
      executable = "Hyprland";
    };

    mango = {
      prettyName = "MangoWC";
      package = pkgs.mango;
      executable = "mango";
    };
  };

  compositor =
    compositors.${desktop}
      or (throw "modules.nixos.services.tuigreet: unable to find the compositor for desktop '${desktop}'");

in
{
  programs.uwsm = {
    enable = true;

    waylandCompositors.${desktop} = {
      inherit (compositor) prettyName;
      binPath = "${compositor.package}/bin/${compositor.executable}";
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
          + " --cmd '${compositor.package}/bin/${compositor.executable}'";
      };
    };
  };

  services.logind.settings.Login.HandlePowerKey = "ignore";
}
