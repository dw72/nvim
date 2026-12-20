# Lazy-loading Plan for Neovim Configuration

## Overview

Lazy-load non-critical plugins using `vim.pack`'s `opt = true` feature. Plugins marked optional are installed at startup but not loaded until explicitly activated with `vim.cmd.packadd('<name>')`. All `require` calls move from `plugins.lua` into lazy wrappers triggered by filetype, command, keymap, or autocmd.

---

## Phase 1: Mark plugins as optional in `pack-plugins.lua`

Change `{ src = '...' }` to `{ src = '...', opt = true }` for non-critical plugins.

### Keep eager (loaded at startup)
| Plugin | Reason |
|---|---|
| `tokyonight` (colorscheme) | Core UI |
| `blink.cmp` + `blink.lib` (completion) | Core feature |
| `nvim-treesitter` (syntax highlighting) | Core editing support |
| `vim-sleuth` (auto-detect tabstop/shiftwidth) | Autoconfig |
| `lua_ls` / `lsp.lua` native config | LSP backbone |
| `options.lua`, `keymaps.lua` | Foundational setup |

### Mark `opt = true` (lazy-load)
| Plugin |
|---|
| `mason` + `mason-tool-installer` |
| `gitsigns` |
| `which-key` |
| `telescope.nvim` + `plenary.nvim` + `fzf-native.nvim` + `telescope-ui-select.nvim` + `nvim-web-devicons` |
| `conform.nvim` |
| `mini.nvim` |
| `indent-blankline.nvim` |
| `nvim-lint` |
| `nvim-autopairs` |
| `neo-tree.nvim` + `nui.nvim` |
| `colorizer.lua` |
| `nvim-ansible` |
| `todo-comments.nvim` |
| `lazydev.nvim` |
| DAP stack: `nvim-dap`, `nvim-dap-ui`, `nvim-nio`, `mason-nvim-dap`, `nvim-dap-go` |

---

## Phase 2: Move `require` calls into lazy wrappers

Each plugin gets a wrapper that:
1. Calls `vim.cmd.packadd('<name>')`
2. Then `require`s and sets up the plugin

### Trigger map

| Plugin | Trigger | Wrapper location |
|---|---|---|
| `mason` | `:Mason` command | `vim.api.nvim_create_user_command('Mason', ...)` |
| `gitsigns` | `BufReadPost` | autocommand in `keymaps.lua` |
| `which-key` | `VimEnter` + first key | setup on demand |
| `telescope` | `<leader>f` keymaps | keymap calls `packadd` then `require` |
| `conform` | `:Format` / `BufWritePre` | command + format-on-save autocmd |
| `mini.nvim` | on first use | wrappers per module |
| `indent-blankline` | `BufReadPost` | autocommand |
| `nvim-lint` | `BufWritePost` / `BufReadPost` | autocommand |
| `nvim-autopairs` | `InsertEnter` | autocommand |
| `neo-tree` | `<leader>e`, `\\` keymaps | keymap calls `packadd` then `:Neotree toggle` |
| `colorizer` | `BufReadPost` | autocommand |
| `nvim-ansible` | `FileType yaml.ansible` / `<leader>ta` | autocmd + keymap |
| `todo-comments` | `BufReadPost` | autocommand |
| `lazydev` | `FileType lua` | autocommand |
| DAP stack | `<F5>`, `<leader>db`, etc. | keymaps call `packadd` then `require('dap')...` |

---

## Phase 3: Cross-dependency handling

- **mason** must load before `mason-tool-installer` and `mason-nvim-dap` — wrap those requires after mason's packadd.
- **telescope** depends on **plenary** and **fzf-native** — packadd all three in telescope wrapper.
- **neo-tree** depends on **nui.nvim** and **web-devicons** — packadd all three.
- **blink.cmp** already has `PackChanged` autocmd for `blink.build()` — keep intact.

---

## Phase 4: Keymap updates

Keymaps that call `require('plugin')...` directly need to first `packadd` the plugin, then call the function. Example pattern:

```lua
vim.keymap.set('n', '<leader>e', function()
  vim.cmd.packadd('neo-tree.nvim')
  require('neo-tree').toggle()
end, { desc = '[E]xplorer toggle', silent = true })
```

Wrap in `pcall` or guard to avoid re-packadd errors on subsequent triggers.

---

## Phase 5: Validation

1. Run `nvim --startuptime /tmp/before.log +qa` and `nvim --startuptime /tmp/after.log +qa` to compare startup times.
2. Verify each lazy plugin works via its trigger (`<leader>e`, `<F5>`, `:Mason`, etc.).
3. Confirm `vim.pack.update()` still works for opt packages.

---

## Next Steps

1. **Confirm** this plan
2. Run Phase 1: Mark plugins `opt = true` in `pack-plugins.lua`
3. Run Phase 2: Move `require` calls into lazy wrappers
4. Run Phase 3-5 incrementally, testing after each phase