{
  base,
  ...
}:
{
  modules.nixos.apps = {
    steam = {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };

      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      environment.persistence."/persist".users.${base.username}.directories = [
        {
          directory = ".local/share/Steam";
          mode = "0700";
        }
        {
          directory = ".steam";
          mode = "0700";
        }
      ];
    };
  };
}
