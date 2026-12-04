{
  config,
  lib,
  meta,
  pkgs,
  ...
}:
let
  c = config.lib.stylix.colors;
  inherit (meta) desktop;
in
{
  config = lib.mkMerge [
    {
      services.clipse = {
        enable = true;

        settings = {
          maxHistory = 500;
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

            filter = "f";
            preview = "p";
            togglePin = "P";
            quit = "q,esc";
          };

          imageDisplay = {
            type = "kitty";
            scaleX = 12;
            scaleY = 12;
            heightCut = 2;
          };
        };

        theme = {
          UseCustom = true;

          TitleFore = "#${c.base00}";
          TitleBack = "#${c.base0D}";
          TitleInfo = "#${c.base0E}";

          NormalTitle = "#${c.base06}";
          DimmedTitle = "#${c.base03}";
          NormalDesc = "#${c.base04}";
          DimmedDesc = "#${c.base03}";

          SelectedTitle = "#${c.base07}";
          SelectedDesc = "#${c.base0D}";
          SelectedBorder = "#${c.base0E}";
          SelectedDescBorder = "#${c.base0D}";

          StatusMsg = "#${c.base0B}";
          PinIndicatorColor = "#${c.base0A}";

          FilteredMatch = "#${c.base09}";
          FilterPrompt = "#${c.base0E}";
          FilterInfo = "#${c.base0C}";
          FilterText = "#${c.base06}";
          FilterCursor = "#${c.base0D}";

          HelpKey = "#${c.base0D}";
          HelpDesc = "#${c.base04}";
          PageActiveDot = "#${c.base0E}";
          PageInactiveDot = "#${c.base03}";
          DividerDot = "#${c.base0D}";

          PreviewedText = "#${c.base06}";
          PreviewBorder = "#${c.base0E}";
        };
      };

      home.packages = [
        pkgs.wl-clipboard
      ];
    }

    (
      if (desktop == "hyprland") then
        {
          programs.hyprland.settings = {
            binds."Mod+V".dsp.exec_cmd =
              "kitty --class clipse -o window_padding_width=14 -o background_opacity=0.92 -e clipse";

            rules.win = [
              {
                match.class = "^clipse$";
                float = true;
                size = [
                  680
                  720
                ];
                center = true;
                pin = true;
                dim_around = true;
                animation = "popin 85%";
                border_size = 2;
                suppress_event = "maximize fullscreen";
              }
            ];
          };
        }
      else if (desktop == "mango") then
        {
          programs.mango.settings.bind = [
            "SUPER,V,spawn,kitty --class clipse -o window_padding_width=14 -o background_opacity=0.92 -e clipse"
          ];
          wayland.windowManager.mango.settings.windowrule = [
            "isfloating:1,width:680,height:720,appid:clipse"
          ];
        }
      else
        throw "modules.home.services.clipse: could not determine desktop '${desktop}'"
    )
  ];
}
