{ base, pkgs, ... }:
{
  guiFonts = [
    base.fonts.monospace.package
    base.fonts.sansSerif.package
    base.fonts.emoji.package
    pkgs.dejavu_fonts
  ];

  opts = {
    guifont = "${base.fonts.monospace.name}:h${toString base.fonts.sizes.terminal}";
    linespace = 2;

    number = true;
    relativenumber = true;
    modeline = false;
    conceallevel = 2;
    signcolumn = "yes";
    cursorline = true;
    termguicolors = true;

    # Smooth scrolling & context margins
    scrolloff = 8;
    sidescrolloff = 8;
    smoothscroll = true;
    splitright = true;
    splitbelow = true;

    # Indentation & formatting
    shiftwidth = 2;
    tabstop = 2;
    expandtab = true;
    smartindent = true;
    wrap = false;

    # Search
    ignorecase = true;
    smartcase = true;
    hlsearch = true;
    inccommand = "split";

    # System & responsiveness
    clipboard = "unnamedplus";
    undofile = true;
    swapfile = false;
    updatetime = 200;
    timeoutlen = 300;
    confirm = true;
    mouse = "a";
    exrc = true;

    guicursor = "n-v-c:block-blinkwait300-blinkon500-blinkoff500,i-ci-ve:ver25-blinkwait300-blinkon500-blinkoff500,r-cr-o:hor20";

    # Subtle glassmorphism for popups & floats
    winblend = 25;
    pumblend = 20;
    winborder = "rounded";

    fillchars = {
      eob = " ";
      vert = "│";
      horiz = "─";
      diff = "╱";
      fold = " ";
      foldopen = "▾";
      foldclose = "▸";
    };

    title = true;
    titlelen = 120;
    titlestring = "%{fnamemodify(getcwd(), ':t')} • %t %M";
  };

  globals = {
    # Core leaders & UI flags
    mapleader = " ";
    maplocalleader = " ";
    have_nerd_font = true;
    markdown_recommended_style = 0;
    editorconfig = true;

    # Disable unused built-in plugins for faster startup
    loaded_netrw = 1;
    loaded_netrwPlugin = 1;
    loaded_gzip = 1;
    loaded_tar = 1;
    loaded_tarPlugin = 1;
    loaded_zip = 1;
    loaded_zipPlugin = 1;
    loaded_getscript = 1;
    loaded_getscriptPlugin = 1;
    loaded_vimball = 1;
    loaded_vimballPlugin = 1;
    loaded_2html_plugin = 1;
    loaded_matchit = 1;
    loaded_tutor_mode_plugin = 1;

    # Disable unused language providers
    loaded_node_provider = 0;
    loaded_perl_provider = 0;
    loaded_python3_provider = 0;
    loaded_ruby_provider = 0;

    # Neovide window & glassmorphism
    neovide_opacity = 1.0;
    neovide_normal_opacity = 0.85;
    neovide_window_blurred = true;

    neovide_padding_top = 14;
    neovide_padding_bottom = 10;
    neovide_padding_left = 16;
    neovide_padding_right = 16;

    # Floating window shadow & blur
    neovide_floating_shadow = true;
    neovide_floating_z_height = 18;
    neovide_light_angle_degrees = 45;
    neovide_light_radius = 12;
    neovide_floating_blur_amount_x = 3.0;
    neovide_floating_blur_amount_y = 3.0;
    neovide_floating_corner_radius = 0.6;

    # Animations
    neovide_position_animation_length = 0.22;
    neovide_scroll_animation_length = 0.35;
    neovide_scroll_animation_far_lines = 1;

    # Cursor & railgun VFX
    neovide_cursor_animation_length = 0.12;
    neovide_cursor_short_animation_length = 0.04;
    neovide_cursor_trail_size = 0.85;
    neovide_cursor_antialiasing = true;
    neovide_cursor_animate_in_insert_mode = true;
    neovide_cursor_animate_command_line = true;
    neovide_cursor_smooth_blink = true;
    neovide_cursor_unfocused_outline_width = 0.125;

    neovide_cursor_vfx_mode = "railgun";
    neovide_cursor_vfx_opacity = 255.0;
    neovide_cursor_vfx_particle_lifetime = 1.2;
    neovide_cursor_vfx_particle_density = 8.0;
    neovide_cursor_vfx_particle_speed = 14.0;
    neovide_cursor_vfx_particle_phase = 1.5;
    neovide_cursor_vfx_particle_curl = 1.0;

    neovide_progress_bar_enabled = true;

    # Refresh & input
    neovide_refresh_rate = 144;
    neovide_refresh_rate_idle = 5;
    neovide_hide_mouse_when_typing = true;
    neovide_input_ime = true;
    neovide_fullscreen = false;
    neovide_confirm_quit = true;
  };

  maps.n = {
    ";" = {
      desc = "Command mode";
      icon = "󰘳 ";
      action = ":";
    };
    "<A-=>" = {
      desc = "Increase Neovide opacity";
      icon = "󱄠 ";
      action = {
        __raw = ''
          function()
            vim.g.neovide_normal_opacity = math.min(1.0, (vim.g.neovide_normal_opacity or 0.85) + 0.05)
          end
        '';
      };
    };
    "<A-->" = {
      desc = "Decrease Neovide opacity";
      icon = "󱄡 ";
      action = {
        __raw = ''
          function()
            vim.g.neovide_normal_opacity = math.max(0.3, (vim.g.neovide_normal_opacity or 0.85) - 0.05)
          end
        '';
      };
    };
  };
}
