{ pkgs, ... }: {
  programs.bat = {
    enable = true;

    config = {
      style = "numbers,changes,header,grid,snip";
      pager = "less -FRX --mouse --wheel-lines=3";
      italic-text = "always";
      tabs = "2";
      map-syntax = [
        "*.ino:C++"
        ".env.*:Bourne Again Shell (bash)"
        "*.conf:INI"
        "flake.lock:JSON"
      ];
    };

    # Extra tools that pair well with bat (batdiff, batgrep, batman, etc.)
    extraPackages = with pkgs.bat-extras; [
      batdiff
      batman
      batgrep
      batwatch
    ];
  };

  stylix.targets.bat.enable = true;
}
