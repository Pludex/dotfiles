{ config, host, ... }:
{
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.displayManager.sddm.enable = true;

  services.xserver = {
    enable = true;
    videoDrivers = host.gpus;
  };
}
