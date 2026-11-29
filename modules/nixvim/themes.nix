{ base, ... }:
let
  clearBackground = ''
    for _, group in ipairs({ "Normal", "NormalFloat", "NormalNC", "SignColumn", "EndOfBuffer" }) do
      vim.api.nvim_set_hl(0, group, { bg = "none" })
    end
  '';

  nightfox = flavor: {
    colorschemes.nightfox = {
      enable = true;
      inherit flavor;
      settings.options = {
        transparent = true;
        terminal_colors = true;
        dim_inactive = false;
        styles = {
          comments = "italic";
          keywords = "bold";
        };
      };
    };
  };

  catppuccin = flavor: {
    colorschemes.catppuccin = {
      enable = true;
      settings = {
        flavour = flavor;
        transparent_background = true;
        float.transparent = true;
      };
    };
  };

  tokyonight = flavor: {
    colorschemes.tokyonight = {
      enable = true;
      settings = {
        style = flavor;
        transparent = true;
        terminal_colors = true;
        styles = {
          comments.italic = true;
          keywords.italic = true;
          functions.bold = true;
        };
      };
    };
  };

  oxocarbon = background: {
    colorschemes.oxocarbon.enable = true;
    opts.background = background;
    extraConfigLuaPost = clearBackground;
    autoCmd = [
      {
        event = "ColorScheme";
        pattern = "oxocarbon";
        callback = {
          __raw = ''
            function()
              ${clearBackground}
            end
          '';
        };
      }
    ];
  };

  cyberdream =
    {
      variant,
      colors ? { },
    }:
    {
      colorschemes.cyberdream = {
        enable = true;
        settings = {
          inherit variant;
          transparent = true;
          terminal_colors = true;
          italic_comments = true;
          inherit colors;
        };
      };
    };

  mkTheme = name: {
    modules.nixvim.themes = [ name ];
  };
in
{
  modules.nixvim.themes = {
    nightfox = nightfox "nightfox";
    dayfox = nightfox "dayfox";
    dawnfox = nightfox "dawnfox";
    duskfox = nightfox "duskfox";
    nordfox = nightfox "nordfox";
    terafox = nightfox "terafox";
    carbonfox = nightfox "carbonfox";

    catppuccin-latte = catppuccin "latte";
    catppuccin-frappe = catppuccin "frappe";
    catppuccin-macchiato = catppuccin "macchiato";
    catppuccin-mocha = catppuccin "mocha";

    tokyonight-night = tokyonight "night";
    tokyonight-storm = tokyonight "storm";
    tokyonight-moon = tokyonight "moon";
    tokyonight-day = tokyonight "day";

    oxocarbon-dark = oxocarbon "dark";
    oxocarbon-light = oxocarbon "light";

    cyberdream-muted = cyberdream {
      variant = "default";
      colors.dark = {
        red = "#e8796f";
        orange = "#e3a875";
        yellow = "#e3c875";
        green = "#7ee088";
        cyan = "#7ed8e8";
        blue = "#78a8e8";
        purple = "#b07ee8";
        magenta = "#e878d8";
      };
    };
  };

  tools.nixvim.theme = {
    nightfox = mkTheme "nightfox";
    dayfox = mkTheme "dayfox";
    dawnfox = mkTheme "dawnfox";
    duskfox = mkTheme "duskfox";
    nordfox = mkTheme "nordfox";
    terafox = mkTheme "terafox";
    carbonfox = mkTheme "carbonfox";

    catppuccin-latte = mkTheme "catppuccin-latte";
    catppuccin-frappe = mkTheme "catppuccin-frappe";
    catppuccin-macchiato = mkTheme "catppuccin-macchiato";
    catppuccin-mocha = mkTheme "catppuccin-mocha";

    tokyonight-night = mkTheme "tokyonight-night";
    tokyonight-storm = mkTheme "tokyonight-storm";
    tokyonight-moon = mkTheme "tokyonight-moon";
    tokyonight-day = mkTheme "tokyonight-day";

    oxocarbon-dark = mkTheme "oxocarbon-dark";
    oxocarbon-light = mkTheme "oxocarbon-light";

    cyberdream-muted = mkTheme "cyberdream-muted";
  };

  defaults.tools.nixvim.theme = base.base16Scheme.name;
}
