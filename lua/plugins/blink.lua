-- Autocompletion
-- See `:help blink.cmp`

local blink = require("blink.cmp")
local is_windows = vim.uv.os_uname().sysname == "Windows_NT"

-- vim.pack has no `build` spec field (that's lazy.nvim-only), so build the
-- Rust fuzzy matcher here instead. The library is keyed by commit, so a new
-- one is needed after every blink.cmp update. Build it in the background so
-- startup never blocks; until it is ready blink falls back to the Lua matcher,
-- then we hot-swap to the Rust matcher. This is a no-op (and the swap is a
-- no-op) when the library for the current commit already exists.
-- On Windows, use Lua directly to avoid invoking the Rust toolchain at startup.
local needs_build = not is_windows and not blink.library_available()

if needs_build then
	blink.build():map(function()
		local fuzzy = require("blink.cmp.fuzzy")
		if fuzzy.implementation_type == "rust" then
			return
		end

		-- Clear state populated by the Lua implementation before switching:
		-- cached provider haystacks would otherwise skip `set_provider_items`,
		-- and the Lua `init_db` no-op still flips `has_init_db`, which would
		-- prevent the Rust frecency database from being initialized.
		fuzzy.haystacks_by_provider_cache = {}
		fuzzy.has_init_db = false
		fuzzy.set_implementation("rust")

		vim.notify("blink.cmp: Rust fuzzy matcher built and enabled", vim.log.levels.INFO)
	end)
	-- Failures are already reported by blink.cmp; see `:BlinkCmp build-log`.
end

blink.setup({
	-- 'default' (recommended) for mappings similar to built-in completions
	--   <c-y> to accept ([y]es) the completion.
	--    This will auto-import if your LSP supports it.
	--    This will expand snippets if the LSP sent a snippet.
	-- 'super-tab' for tab to accept
	-- 'enter' for enter to accept
	-- 'none' for no mappings
	--
	-- For an understanding of why the 'default' preset is recommended,
	-- you will need to read `:help ins-completion`
	--
	-- No, but seriously. Please read `:help ins-completion`, it is really good!
	--
	-- All presets have the following mappings:
	-- <tab>/<s-tab>: move to right/left of your snippet expansion
	-- <c-space>: Open menu or open docs if already open
	-- <c-n>/<c-p> or <up>/<down>: Select next/previous item
	-- <c-e>: Hide menu
	-- <c-k>: Toggle signature help
	--
	-- See :h blink-cmp-config-keymap for defining your own keymap
	keymap = { preset = "default" },

	appearance = {
		-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
		-- Adjusts spacing to ensure icons are aligned
		nerd_font_variant = "mono",
	},

	completion = {
		-- By default, you may press `<c-space>` to show the documentation.
		-- Optionally, set `auto_show = true` to show the documentation after a delay.
		documentation = { auto_show = false, auto_show_delay_ms = 500 },
	},

	sources = {
		default = { "lsp", "path", "snippets", "lazydev", "buffer" },
		providers = {
			lazydev = { module = "lazydev.integrations.blink", score_offset = 100 },
		},
	},

	snippets = { preset = "luasnip" },

	-- Blink.cmp includes an optional, recommended rust fuzzy matcher,
	-- which automatically downloads a prebuilt binary when enabled.
	--
	-- By default, we use the Lua implementation instead, but you may enable
	-- the rust implementation via `'prefer_rust_with_warning'`
	--
	-- See :h blink-cmp-config-fuzzy for more information
	-- `prefer_rust` rather than `prefer_rust_with_warning`: a missing library is
	-- expected transiently while the background build above is in progress.
	fuzzy = { implementation = is_windows and "lua" or "prefer_rust" },

	-- Shows a signature help window while you type arguments for a function
	signature = { enabled = true },
})

-- vim: ts=2 sts=2 sw=2 et
