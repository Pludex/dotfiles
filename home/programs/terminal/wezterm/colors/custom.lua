local base = require('base')

local p = base.base16Scheme.palette

local function hex(key)
   return '#' .. p[key]
end

local colorscheme = {
   foreground = hex('base05'),
   background = hex('base00'),
   cursor_bg = hex('base06'),
   cursor_border = hex('base06'),
   cursor_fg = hex('base00'),
   selection_bg = hex('base03'),
   selection_fg = hex('base05'),
   ansi = {
      hex('base00'),
      hex('base08'),
      hex('base0B'),
      hex('base0A'),
      hex('base0D'),
      hex('base0E'),
      hex('base0C'),
      hex('base05'),
   },
   brights = {
      hex('base03'),
      hex('base08'),
      hex('base0B'),
      hex('base0A'),
      hex('base0D'),
      hex('base0E'),
      hex('base0C'),
      hex('base07'),
   },
   tab_bar = {
      background = 'rgba(0, 0, 0, 0.4)',
      active_tab = {
         bg_color = hex('base03'),
         fg_color = hex('base05'),
      },
      inactive_tab = {
         bg_color = hex('base01'),
         fg_color = hex('base06'),
      },
      inactive_tab_hover = {
         bg_color = hex('base01'),
         fg_color = hex('base05'),
      },
      new_tab = {
         bg_color = hex('base00'),
         fg_color = hex('base05'),
      },
      new_tab_hover = {
         bg_color = hex('base01'),
         fg_color = hex('base05'),
         italic = true,
      },
   },
   visual_bell = hex('base08'),
   indexed = {
      [16] = hex('base09'),
      [17] = hex('base0F'),
   },
   scrollbar_thumb = hex('base03'),
   split = hex('base03'),
   compose_cursor = hex('base0F'),
}

return colorscheme
