{ inputs, base, ... }:
{
  imports = [
    inputs.doom-emacs.homeModule
    base.paths.emacs
  ];

  programs.doom-emacs = {
    enable = true;
  };

  home.persistence."/persist" = {
    directories = [
      {
        directory = ".local/share/doom";
        mode = "0700";
      }
      {
        directory = ".local/state/doom";
        mode = "0700";
      }
    ];
  };
}
