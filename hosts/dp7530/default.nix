{
  hosts.dp7530 = {
    system = "x86_64-linux";
    gpus = [ "intel" ];
    role = "laptop";

    modules.nixos =
      {
        pkgs,
        lib,
        inputs,
        ...
      }:
      {
        imports = [
          ./hardware-configuration.nix
          inputs.lanzaboote.nixosModules.lanzaboote
        ];

        boot = {
          kernelPackages = pkgs.linuxPackages_zen;
          loader.systemd-boot.enable = lib.mkForce false;

          lanzaboote = {
            enable = true;
            pkiBundle = "/etc/secureboot";
            configurationLimit = 10;
            settings = {
              timeout = 4;
              force-menu = false;
              console-mode = "max";
            };
          };

          consoleLogLevel = 0;

          initrd.kernelModules = [ "i915" ];

          kernelParams = [
            "quiet"
            "splash"
            "loglevel=3"
            "rd.systemd.show_status=auto"
            "rd.udev.log_level=3"
            "udev.log_priority=3"
            "vt.global_cursor_default=0"
          ];

          plymouth = {
            enable = true;
            theme = "unrap";
            themePackages = [
              (pkgs.adi1090x-plymouth-themes.override {
                selected_themes = [ "unrap" ];
              })
            ];
          };

          tmp.useTmpfs = true;

          kernel.sysctl = {
            "vm.swappiness" = 180;
            "vm.page-cluster" = 0;
          };
        };
        powerManagement.cpuFreqGovernor = "performance";

        services = {
          scx-loader = {
            enable = true;
            config = {
              default_sched = "scx_bpfland";
              default_mode = "Auto";
            };
          };

          thermald.enable = true;
        };

        environment.etc."machine-id".text = "056b8e0a52a98ac9c9b871bb90e9b0f3";

        zramSwap = {
          enable = true;
          algorithm = "zstd";
          memoryPercent = 50;
        };
      };
  };
}
