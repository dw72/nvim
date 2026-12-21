-- [[ Load & configure each plugin ]]
-- All plugins above were installed + packadded by pack-plugins.lua, so their
-- Lua modules are on the runtimepath and can be required here.
--
-- Non-UI-critical plugins are deferred with vim.schedule so they do not block
-- the first paint on Windows.
--
-- neo-tree.nvim IS required here (not deferred) solely to register its
-- keymaps at startup; the actual require('neo-tree') + setup happens lazily
-- inside the keymap callback in lua/plugins/neo-tree.lua.
-- nvim-dap IS required here (not deferred) solely to register its debug
-- keymaps at startup; the actual require('dap') + setup happens lazily
-- inside load_dap() in lua/plugins/dap.lua.

require("plugins.tokyonight")
require("plugins.neo-tree")
require("plugins.dap")

vim.schedule(function()
	require("plugins.mason") -- set up mason (adds mason/bin to PATH) early
	require("plugins.gitsigns")
	require("plugins.which-key")
	require("plugins.telescope")
	require("plugins.conform")
	require("plugins.blink")
	require("plugins.mini")
	require("plugins.treesitter") -- keep the parser pre-install loop as-is
	require("plugins.indent")
	require("plugins.lint")
	require("plugins.autopairs")
	require("plugins.colorizer")
	require("plugins.nvim-ansible")
	require("plugins.todo-comments")
	require("plugins.lazydev")
end)

-- vim: ts=2 sts=2 sw=2 et
