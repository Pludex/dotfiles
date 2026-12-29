{
  base,
  config,
  meta,
  lib,
  ...
}:
let
  inherit (meta) isContainer;
  inherit (config) app;
  coding = base.group "coding";
  users-host = base.group "users-host";
  data = base.group "data";
in
{
  config = lib.mkMerge [
    (lib.mkIf (!isContainer) {
      users.mutableUsers = false;

      users.users.${base.username} = {
        isNormalUser = true;
        description = base.name;
        group = "users";
        extraGroups = [
          "coding"
          "wheel"
          "networkmanager"
          "data"
        ];
        shell = base.tools.shell;
        home = base.abs.home;
        hashedPasswordFile = config.sops.secrets."hashedPassword".path;
        inherit (base) uid;
      };

      users.users.root = {
        hashedPasswordFile = config.sops.secrets."hashedRootPassword".path;
      };

      users.groups = {
        coding = { inherit (coding) gid; };
        users-host = { inherit (users-host) gid; };
        data = { inherit (data) gid; };
      };

      sops.secrets."hashedPassword" = {
        neededForUsers = true;
      };

      sops.secrets."hashedRootPassword" = {
        neededForUsers = true;
      };
    })

    (lib.mkIf isContainer {
      users = {
        mutableUsers = false;
        allowNoPasswordLogin = true;
        users.${app.username} = {
          isSystemUser = true;
          inherit (app) uid;
          group = app.username;
          inherit (app) home;
          createHome = true;
          linger = true;
          shell = base.tools.shell;
        };

        groups.${app.username}.gid = app.uid;
      };
    })
  ];
}
