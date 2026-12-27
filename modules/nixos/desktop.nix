{
  base,
  meta,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf meta.isGraphical (
    lib.mkMerge [
      {
        services.pulseaudio.enable = false;

        services.pipewire = {
          enable = true;
          pulse.enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          wireplumber.enable = true;
          audio.enable = true;
        };

        # Provides pw-jack wrapper without global LD_LIBRARY_PATH injection
        environment.systemPackages = [ pkgs.pipewire.jack ];

        security.rtkit.enable = true;
      }

      {
        hardware.bluetooth = {
          enable = true;
          powerOnBoot = true;
          package = pkgs.bluez;
          settings.General = {
            Enable = "Source,Sink,Media,Socket";
            Experimental = true;
            AutoEnable = true;
          };
        };

        services.blueman.enable = true;
      }

      {
        xdg.portal = {
          enable = true;
          extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
          config.common.default = "*";
        };

        environment.pathsToLink = [
          "/share/applications"
          "/share/xdg-desktop-portal"
          "/share/gsettings-schemas"
          "/share/icons"
          "/share/dbus-1"
        ];

        services.oo7.enable = true;
      }

      (lib.mkIf (!meta.isContainer) {
        environment.persistence."/persist" = {
          directories = [
            {
              directory = "/var/lib/bluetooth";
              mode = "0700";
            }
          ];

          users.${base.username}.directories = [
            # verify the oo7 keyring path on your system
            ".local/share/keyrings"
            ".local/state/wireplumber"
          ];
        };
      })
    ]
  );
}
