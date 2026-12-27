{
  config,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    myPkgs.coding
    myPkgs.leetcode
  ];

  home.persistence."/persist" = {
    directories = [
      {
        directory = ".local/share/coding";
        mode = "0700";
      }
      {
        directory = ".local/state/coding";
        mode = "0700";
      }
    ];
  };

  # programs.neovide = {
  #   enable = true;
  #   settings = {
  #     font.size = config.stylix.fonts.sizes.terminal;
  #     font.normal = config.stylix.fonts.monospace.name;
  #     wayland-app-id = "neovim";
  #   };
  # };
}
