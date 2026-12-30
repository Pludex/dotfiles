{
  inputs,
  base,
  ...
}:

let
  systemDisk = "/dev/disk/by-id/nvme-SAMSUNG_MZVLW128HEGR-000L1_S341NX0J615526";
  dataDisk = "/dev/disk/by-id/nvme-SAMSUNG_MZVLB256HBHQ-000L7_S4ELNX2R532906";

  btrfsOptions = [
    "compress=zstd:3"
    "noatime"
    "discard=async"
  ];
in
{
  imports = [
    inputs.disko.nixosModules.disko
  ];

  disko.devices.disk = {
    nixos = {
      type = "disk";
      device = systemDisk;

      content = {
        type = "gpt";

        partitions = {
          ESP = {
            name = "ESP";
            start = "1M";
            size = "1G";
            type = "EF00";

            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";

              mountOptions = [
                "fmask=0022"
                "dmask=0022"
              ];
            };
          };

          root = {
            size = "100%";

            content = {
              type = "btrfs";

              subvolumes = {
                "@" = {
                  mountpoint = "/";
                  mountOptions = btrfsOptions;
                };

                "@log" = {
                  mountpoint = "/var/log";
                  mountOptions = btrfsOptions;
                };

                "@nix" = {
                  mountpoint = "/nix";
                  mountOptions = btrfsOptions;
                };
              };
            };
          };
        };
      };
    };

    data = {
      type = "disk";
      device = dataDisk;

      content = {
        type = "gpt";

        partitions = {
          data = {
            size = "100%";

            content = {
              type = "btrfs";

              subvolumes = {
                "@hub" = {
                  mountpoint = base.abs.hub;
                  mountOptions = btrfsOptions;
                };

                "@persist" = {
                  mountpoint = "/persist";
                  mountOptions = btrfsOptions;
                };
              };
            };
          };
        };
      };
    };
  };

  fileSystems = {
    "/var/log".neededForBoot = true;
    "/nix".neededForBoot = true;
    "${base.abs.hub}".neededForBoot = true;
    "/persist".neededForBoot = true;
  };
}
