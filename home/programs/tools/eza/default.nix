{
  programs.eza = {
    enable = true;

    icons = "auto";
    colors = "auto";
    git = true;

    extraOptions = [
      "--group-directories-first"
      "--header"
      "--smart-group"
      "--time-style=relative"
      "--hyperlink=auto"
    ];
  };
}
