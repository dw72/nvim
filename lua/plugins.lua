-- [[ Load & configure each plugin ]]
-- All plugins above were installed + packadded by pack-plugins.lua, so their
-- Lua modules are on the runtimepath and can be required here.

require 'plugins.tokyonight'
require 'plugins.mason'            -- set up mason (adds mason/bin to PATH) early
require 'plugins.gitsigns'
require 'plugins.which-key'
require 'plugins.telescope'
require 'plugins.conform'
require 'plugins.blink'
require 'plugins.mini'
require 'plugins.treesitter'
require 'plugins.dap'
require 'plugins.indent'
require 'plugins.lint'
require 'plugins.autopairs'
require 'plugins.neo-tree'
require 'plugins.colorizer'
require 'plugins.nvim-ansible'
require 'plugins.todo-comments'
require 'plugins.lazydev'

-- vim: ts=2 sts=2 sw=2 et
