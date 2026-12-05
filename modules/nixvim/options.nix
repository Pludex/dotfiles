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

    number = true;
    relativenumber = true;
    modeline = false;

    conceallevel = 2;

    signcolumn = "yes";
    cursorline = true;

    shiftwidth = 2;
    tabstop = 2;
    expandtab = true;
    smartindent = true;

    ignorecase = true;
    smartcase = true;

    clipboard = "unnamedplus";
    undofile = true;

    updatetime = 300;
    mouse = "a";
    exrc = true;

    guicursor = "n-v-c:block-blinkwait300-blinkon500-blinkoff500,i-ci-ve:ver25-blinkwait300-blinkon500-blinkoff500,r-cr-o:hor20";

    winblend = 45;
    pumblend = 40;

    fillchars = {
      eob = " ";
      vert = "│";
      horiz = "─";
    };
  };

  globals = {
    mapleader = " ";

    neovide_opacity = 1.0;
    neovide_normal_opacity = 0.82;
    neovide_window_blurred = true;

    neovide_padding_top = 14;
    neovide_padding_bottom = 10;
    neovide_padding_left = 16;
    neovide_padding_right = 16;

    neovide_floating_shadow = true;
    neovide_floating_z_height = 18;
    neovide_light_angle_degrees = 45;
    neovide_light_radius = 12;
    # neovide_floating_blur_amount_x = 6.0;
    # neovide_floating_blur_amount_y = 6.0;
    neovide_floating_blur_amount_x = 2.0;
    neovide_floating_blur_amount_y = 2.0;
    neovide_floating_corner_radius = 0.6;

    neovide_position_animation_length = 0.3;
    neovide_scroll_animation_length = 0.6;
    neovide_scroll_animation_far_lines = 1;

    neovide_cursor_animation_length = 0.2;
    neovide_cursor_short_animation_length = 0.08;
    neovide_cursor_trail_size = 1.0;
    neovide_cursor_antialiasing = true;
    neovide_cursor_animate_in_insert_mode = true;
    neovide_cursor_animate_command_line = true;
    neovide_cursor_smooth_blink = true;
    neovide_cursor_unfocused_outline_width = 0.125;

    # railgun | torpedo | pixiedust | sonicboom | ripple | wireframe
    neovide_cursor_vfx_mode = "railgun";
    neovide_cursor_vfx_opacity = 255.0;
    neovide_cursor_vfx_particle_lifetime = 1.6;
    neovide_cursor_vfx_particle_density = 9.0;
    neovide_cursor_vfx_particle_speed = 14.0;
    neovide_cursor_vfx_particle_phase = 1.5;
    neovide_cursor_vfx_particle_curl = 1.0;

    neovide_progress_bar_enabled = true;

    neovide_refresh_rate = 144;
    neovide_refresh_rate_idle = 5;

    neovide_hide_mouse_when_typing = true;
    neovide_input_ime = true;
    neovide_fullscreen = false;
    neovide_confirm_quit = true;
  };

  maps.n = {
    ";" = {
      # Enter command-line mode quickly from normal mode
      desc = "Command mode";
      icon = "󰘳 ";
      action = ":";
    };
    "<A-=>" = {
      # Increase Neovide background transparency step by step
      desc = "Increase Neovide opacity";
      icon = "󱄠 ";
      action = {
        __raw = ''
          function()
            vim.g.neovide_normal_opacity = math.min(1.0, (vim.g.neovide_normal_opacity or 0.82) + 0.05)
          end
        '';
      };
    };
    "<A-->" = {
      # Decrease Neovide background transparency down to a readable floor
      desc = "Decrease Neovide opacity";
      icon = "󱄡 ";
      action = {
        __raw = ''
          function()
            vim.g.neovide_normal_opacity = math.max(0.3, (vim.g.neovide_normal_opacity or 0.82) - 0.05)
          end
        '';
      };
    };
  };
}
