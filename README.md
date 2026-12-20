# Neovim native config

A Neovim configuration built on Neovim's **built-in** systems (Neovim >= 0.12).
No third-party plugin manager and no LSP-config framework.

| Concern | Implementation |
|---------|----------------|
| Plugin manager | `vim.pack` (built-in, `:help vim.pack`) |
| LSP configuration | `vim.lsp.config` / `vim.lsp.enable` (built-in, `:help lsp`) |
| LSP server install | Mason (binaries only) + native `vim.lsp.config` |
| Completion | blink.cmp + LuaSnip (Lua fuzzy matcher on Windows; Rust preferred elsewhere) |
| Formatting / linting | conform.nvim / nvim-lint |
| Fuzzy finding | Telescope |
| File explorer | neo-tree.nvim |

## Requirements

- Neovim >= 0.12 (`vim.pack` is not available in older releases)
- Git (used by `vim.pack` to clone plugins)
- Ripgrep, optional — used for `:grep` when available
- PowerShell 7 (`pwsh`), optional — required for PowerShell Editor Services on Windows
- A Nerd Font, optional — set `vim.g.have_nerd_font = false` in `init.lua` to
  disable icons

## Installation

macOS / Linux:

```sh
git clone <repo-url> ~/.config/nvim
nvim
```

Windows (PowerShell):

```powershell
git clone <repo-url> "$env:LOCALAPPDATA\nvim"
nvim
```

Replace `<repo-url>` with the URL of this repository. Neovim loads the config
from its standard config directory. To run it from another location:

macOS / Linux:

```sh
nvim -u ~/.config/nvim/init.lua
```

Windows (PowerShell):

```powershell
nvim -u "$env:LOCALAPPDATA\nvim\init.lua"
```

On first launch, `vim.pack` installs missing plugins without prompting, and
Mason's tool installer installs the configured language servers, formatters,
and linters. Internet access is required for these downloads. Installed plugin
revisions are pinned in `nvim-pack-lock.json`; `<leader>u` opens the update
review buffer, where `:write` applies updates and `:quit` discards them.

Mason installs tools under Neovim's data directory (the value of
`stdpath('data')`), in its `mason/bin` subdirectory. That directory is added to
`PATH` at startup. Open `:Mason` to browse or install tools.

On Windows, the Rust fuzzy matcher is disabled in favor of Blink's Lua
implementation, so a Rust compiler is not needed for completion. Other
platforms prefer the Rust matcher and may build it when its native library is
missing.

## Layout

```
init.lua             -- leader, options, keymaps, plugins, LSP
lua/options.lua      -- editor options
lua/keymaps.lua      -- basic keymaps + autocommands
lua/pack-plugins.lua -- vim.pack.add specs (all plugins)
lua/plugins.lua      -- require + setup each plugin
lua/plugins/*.lua    -- per-plugin configuration
lua/lsp.lua          -- capabilities, diagnostics, server configs, LspAttach keymaps
lua/utils/sort.lua   -- sorting helpers
ROADMAP.md           -- architectural ideas and open questions
```

## Notes

- `nvim-lspconfig`, `mason-lspconfig`, and `lazy.nvim` are intentionally
  omitted — their roles are covered by Neovim's built-in `vim.pack` and
  `vim.lsp` APIs.
- `vim.pack` is still marked experimental upstream, but is usable for daily
  work (`:help vim.pack`).
- PowerShell Editor Services is configured only on Windows, in `lua/lsp.lua`;
  it requires PowerShell 7 (`pwsh`) and the Mason package, which is included in
  the Windows tool-install list.
- Language support currently covers Lua, Python, TypeScript/JavaScript, Go,
  Rust, Bash, YAML, JSON, Docker, and Ansible.
