-- Highlight, edit, and navigate code
-- See `:help nvim-treesitter`
--
-- Note: this checkout of nvim-treesitter exposes `nvim-treesitter.config`
-- (singular) rather than `nvim-treesitter.configs`. Its `setup()` only
-- configures the install directory, so we initialize it here, pre-install
-- the core parsers, and enable treesitter indent + highlighting via Neovim
-- core APIs where a parser is available.

local parsers = {
  'bash',
  'c',
  'diff',
  'go',
  'html',
  'javascript',
  'json',
  'jsonc',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'rust',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'yaml',
}

-- Configure the install directory.
require('nvim-treesitter').setup {}

-- Enable treesitter-based indentation in buffers that have a parser.
vim.api.nvim_create_autocmd('FileType', {
  pattern = '*',
  callback = function()
    local ok, parser = pcall(vim.treesitter.get_parser, 0)
    if ok and parser then
      vim.bo.indentexpr = 'v:lua.require("nvim-treesitter").indentexpr()'
    end
  end,
})

-- Enable treesitter highlighting in buffers that have a parser.
vim.api.nvim_create_autocmd('FileType', {
  pattern = '*',
  callback = function()
    local ok, parser = pcall(vim.treesitter.get_parser, 0)
    if ok and parser then
      pcall(vim.treesitter.start, 0)
    end
  end,
})

-- Pre-install any missing parsers (async, non-blocking) on startup.
local install = require 'nvim-treesitter.install'
for _, lang in ipairs(parsers) do
  local ok, path = pcall(install.get_package_path, lang)
  if ok and path and not vim.fn.isdirectory(path) then
    pcall(install.install, { lang })
  end
end

-- vim: ts=2 sts=2 sw=2 et
