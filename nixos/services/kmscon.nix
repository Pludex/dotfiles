{
  base,
  lib,
  pkgs,
  ...
}:
let
  p = base.base16Scheme.palette;

  fontsConf = pkgs.makeFontsConf {
    fontDirectories = [
      base.fonts.monospace.package
    ];
  };

  kmsconWithFonts =
    pkgs.runCommand "kmscon-${pkgs.kmscon.version}"
      {
        nativeBuildInputs = [ pkgs.makeWrapper ];
        meta =
          let
            origMeta = pkgs.kmscon.meta or { };
          in
          lib.recursiveUpdate origMeta {
            mainProgram = "kmscon";
            outputsToInstall = builtins.filter (o: o != "man") (origMeta.outputsToInstall or [ "out" ]);
          };
      }
      ''
        mkdir -p "$out/bin"
        for bin in "${pkgs.kmscon}/bin/"*; do
          name="$(basename "$bin")"
          makeWrapper "$bin" "$out/bin/$name" \
            --set FONTCONFIG_FILE "${fontsConf}"
        done
        for dir in share lib libexec; do
          if [ -e "${pkgs.kmscon}/$dir" ]; then
            ln -s "${pkgs.kmscon}/$dir" "$out/$dir"
          fi
        done
      '';

  hexToRgbCsv =
    hex:
    let
      clean = lib.strings.removePrefix "#" hex;
      r = fromTOML "v = 0x${builtins.substring 0 2 clean}";
      g = fromTOML "v = 0x${builtins.substring 2 2 clean}";
      b = fromTOML "v = 0x${builtins.substring 4 2 clean}";
    in
    "${toString r.v},${toString g.v},${toString b.v}";
in
{
  fonts.packages = [
    base.fonts.monospace.package
  ];

  services.kmscon = {
    enable = true;
    package = kmsconWithFonts;
    config = {
      font-name = base.fonts.monospace.name;
      font-size = 14;
      hwaccel = true;

      palette = "custom";
      palette-background = hexToRgbCsv p.base00;
      palette-foreground = hexToRgbCsv p.base05;
      palette-black = hexToRgbCsv p.base01;
      palette-red = hexToRgbCsv p.base08;
      palette-green = hexToRgbCsv p.base0B;
      palette-yellow = hexToRgbCsv p.base0A;
      palette-blue = hexToRgbCsv p.base0D;
      palette-magenta = hexToRgbCsv p.base0E;
      palette-cyan = hexToRgbCsv p.base09;
      palette-light-grey = hexToRgbCsv p.base06;
      palette-dark-grey = hexToRgbCsv p.base03;
      palette-light-red = hexToRgbCsv p.base0F;
      palette-light-green = hexToRgbCsv p.base0B;
      palette-light-yellow = hexToRgbCsv p.base0A;
      palette-light-blue = hexToRgbCsv p.base0C;
      palette-light-magenta = hexToRgbCsv p.base0E;
      palette-light-cyan = hexToRgbCsv p.base09;
      palette-white = hexToRgbCsv p.base07;
    };
  };
}
