-- Colorscheme
require('tokyonight').setup {
  transparent = true,
  styles = {
    comments = { italic = false }, -- Disable italics in comments
    sidebars = 'transparent',
    floats = 'transparent',
  },
}

-- Load the colorscheme here.
vim.cmd.colorscheme 'tokyonight-night'

-- vim: ts=2 sts=2 sw=2 et
