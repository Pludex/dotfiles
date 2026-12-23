{ base, inputs, ... }:
let
  nightfox = flavor: { pkgs, ... }: {
    colorschemes.nightfox = {
      enable = true;
      package = pkgs.vimPlugins.nightfox-nvim.overrideAttrs (old: {
        nvimSkipModules = (old.nvimSkipModules or [ ]) ++ [ "nightfox.lib.vim.init" ];
      });
      inherit flavor;
      settings.options = {
        transparent = false;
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
        transparent_background = false;
        float.transparent = false;
      };
    };
  };

  tokyonight = flavor: {
    colorschemes.tokyonight = {
      enable = true;
      settings = {
        style = flavor;
        transparent = false;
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
          transparent = false;
          terminal_colors = true;
          italic_comments = true;
          inherit colors;
        };
      };
    };

  kanagawa = variant: {
    colorschemes.kanagawa = {
      enable = true;
      settings = {
        theme = variant;
        background = {
          dark = variant;
          light = variant;
        };
        transparent = false;
        terminalColors = true;
        dimInactive = false;
        commentStyle.italic = true;
        keywordStyle.italic = false;
        statementStyle.bold = true;
        colors.theme.all.ui.bg_gutter = "none";
        overrides = {
          __raw = ''
            function(colors)
              local theme = colors.theme
              return {
                Pmenu = { fg = theme.ui.shade0, bg = theme.ui.bg_p1 },
                PmenuSel = { fg = "NONE", bg = theme.ui.bg_p2 },
              }
            end
          '';
        };
      };
    };
  };

  neofusion =
    { pkgs, ... }:
    {
      extraPlugins = [
        (pkgs.vimUtils.buildVimPlugin {
          name = "neofusion-nvim";
          src = inputs.neofusion;
        })
      ];
      opts.background = "dark";
      extraConfigLua = ''
        require("neofusion").setup({
          terminal_colors = true,
          dim_inactive = false,
          transparent_mode = false,
        })
        vim.cmd.colorscheme("neofusion")
        vim.api.nvim_set_hl(0, "TabLineFill", { bg = "NONE" })
        vim.api.nvim_set_hl(0, "lualine_c_normal", { bg = "NONE" })
      '';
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

    kanagawa-wave = kanagawa "wave";
    kanagawa-dragon = kanagawa "dragon";
    kanagawa-lotus = kanagawa "lotus";

    inherit neofusion;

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

    kanagawa-wave = mkTheme "kanagawa-wave";
    kanagawa-dragon = mkTheme "kanagawa-dragon";
    kanagawa-lotus = mkTheme "kanagawa-lotus";

    neofusion = mkTheme "neofusion";

    cyberdream-muted = mkTheme "cyberdream-muted";
  };

  defaults.tools.nixvim.theme = base.base16Scheme.name;
}
