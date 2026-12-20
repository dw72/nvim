--[[
=====================================================================
                    NEOVIM NATIVE CONFIGURATION
=====================================================================

A Neovim configuration built on Neovim's own systems (Neovim >= 0.12):

  • Plugin manager : vim.pack        (:help vim.pack)
  • LSP client     : vim.lsp.config  + vim.lsp.enable  (:help lsp)

Use as ~/.config/nvim, or run with:  nvim -u ~/.config/nvim/init.lua
]]--

-- When launched with `nvim -u <this-file>`, Neovim does not automatically put
-- this config directory on 'runtimepath', so its `lua/` modules would not be
-- discoverable via `require`. Add it here (before any `require` calls).
vim.opt.runtimepath:append(vim.fn.expand '<sfile>:p:h')

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Setting options ]]
require 'options'

-- [[ Basic keymaps ]]
require 'keymaps'

-- [[ Install & configure plugins via built-in vim.pack ]]
require 'pack-plugins'
require 'plugins'

-- [[ Configure LSP via built-in vim.lsp.config / vim.lsp.enable ]]
require 'lsp'

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
