{
  config,
  lib,
  meta,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkMerge
    concatStringsSep
    attrNames
    ;

  c = config.lib.stylix.colors;
  inherit (meta) desktop;

  clipseLaunchCmd = "kitty --class clipse -o window_padding_width=16 -o background_opacity=0.90 -e clipse";

  desktopConfigs = {
    hyprland = {
      programs.hyprland.settings = {
        binds."Mod+V".dsp.exec_cmd = clipseLaunchCmd;

        rules.win = [
          {
            match.class = "^clipse$";
            float = true;
            size = [
              760
              780
            ];
            center = true;
            pin = true;
            dim_around = true;
            animation = "popin 82%";
            border_size = 2;
            rounding = 12;
            opacity = "0.94 0.90";
            suppress_event = "maximize fullscreen";
          }
        ];
      };
    };

    mango = {
      programs.mango.settings.bind = [
        "SUPER,V,spawn,${clipseLaunchCmd}"
      ];
      wayland.windowManager.mango.settings.windowrule = [
        "isfloating:1,width:760,height:780,appid:clipse"
      ];
    };
  };
in
{
  config = mkMerge [
    {
      services.clipse = {
        enable = true;

        settings = {
          maxHistory = 1000;
          allowDuplicates = false;
          tempDir = "tmp_files";

          keyBindings = {
            save = "s";
            delete = "d";
            select = "enter";

            down = "j";
            up = "k";
            prevPage = "h";
            nextPage = "l";
            top = "g";
            bottom = "G";

            # Support both '/' and 'f' to open filter mode
            filter = "/,f";
            preview = "p";
            togglePin = "P";
            toggleSingleSelect = "space";
            toggleSelectAll = "a";
            clearSelection = "c";
            more = "?";
            quit = "q,esc";
          };

          imageDisplay = {
            type = "kitty";
            scaleX = 16;
            scaleY = 16;
            heightCut = 1;
          };
        };

        theme = {
          UseCustom = true;

          TitleFore = "#${c.base00}";
          TitleBack = "#${c.base0D}";
          TitleInfo = "#${c.base0E}";

          NormalTitle = "#${c.base06}";
          DimmedTitle = "#${c.base03}";
          NormalDesc = "#${c.base05}";
          DimmedDesc = "#${c.base03}";

          SelectedTitle = "#${c.base07}";
          SelectedDesc = "#${c.base0C}";
          SelectedBorder = "#${c.base0E}";
          SelectedDescBorder = "#${c.base0D}";

          StatusMsg = "#${c.base0B}";
          PinIndicatorColor = "#${c.base0A}";

          FilteredMatch = "#${c.base09}";
          FilterPrompt = "#${c.base0E}";
          FilterInfo = "#${c.base0C}";
          FilterText = "#${c.base07}";
          FilterCursor = "#${c.base0D}";

          HelpKey = "#${c.base0D}";
          HelpDesc = "#${c.base04}";
          PageActiveDot = "#${c.base0E}";
          PageInactiveDot = "#${c.base03}";
          DividerDot = "#${c.base0D}";

          PreviewedText = "#${c.base06}";
          PreviewBorder = "#${c.base0D}";
        };
      };

      home.packages = [
        pkgs.wl-clipboard
      ];
    }

    (
      desktopConfigs.${desktop}
        or (throw "modules.home.services.clipse: could not determine desktop '${desktop}', expected one of: ${concatStringsSep ", " (attrNames desktopConfigs)}")
    )
  ];
}
