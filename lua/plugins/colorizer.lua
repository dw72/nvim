-- Color hex code highlighter (maintained fork of norcalli/nvim-colorizer.lua).
-- The fork's setup() takes a single options table; legacy flat options are gone.
require('colorizer').setup({
  filetypes = { '*' },
  options = {
    parsers = { css = true }, -- names, hex, rgb(), hsl(), oklch() and CSS vars
    display = { mode = 'background' }, -- background, foreground, underline, virtualtext
  },
})

-- vim: ts=2 sts=2 sw=2 et
