{ config, ... }:
{
  identity = {
    name = "Pludex";
    username = "pludex";
    uid = 1001;
    gid = 100;
    email = {
      main = "pbc210.dev@gmail.com";
      sub = "baochaupham4096@gmail.com";
    };
    timeZone = "Asia/Ho_Chi_Minh";
    locale = "en_US.UTF-8";
    repoGh = "https://github.com/Pludex/dotfiles";
  };

  groups = {
    users-host.gid = 1002;
    coding.gid = 1200;
    data.gid = 1201;
    hub.gid = 3000;
    secrets.gid = 3001;
    var.gid = 3002;
  };

  base.pure = {
    inherit (config.identity)
      name
      username
      uid
      gid
      timeZone
      locale
      repoGh
      ;
    email = config.identity.email;
    inherit (config) groups;

    ignores = [
      ".direnv/"
    ];

    players = {
      music = "soundcloud_desktop";
      musicIcon = "";
      soundcloud = "SoundColud";
      soundcloud-desktop = "soundcloud_desktop";
    };

    vivaldi.profiles = {
      work.nameDir = "Default";
      society.nameDir = "Profile 1";
    };
  };
}
