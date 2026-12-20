# Architectural considerations

Ideas worth evaluating for this configuration. None are required — the current
setup deliberately stays close to Neovim's built-ins and keeps the plugin
surface small.

| Idea | Why consider it |
|------|-----------------|
| **snacks.nvim** | All-in-one plugin (picker, explorer, notifier, input, statuscolumn, indent, bigfile). Could replace telescope + neo-tree + mini.statusline with fewer moving parts and better performance. |
| **trouble.nvim** | Dedicated diagnostics list; pairs well with the existing LSP diagnostics setup and can replace the current quickfix-based workflow. |
| **Lazy-load non-critical plugins** | Mason, dap, neo-tree, nvim-ansible, and colorizer could load on filetype/command instead of at startup. `vim.pack` supports optional packages with `packadd`. |
| **Startup profiling** | Measure before optimizing: `nvim --startuptime /tmp/startup.log +qa`, then inspect the log to find the slowest modules. |

## Notes

### snacks.nvim

The main trade-off is consolidation vs. flexibility: Telescope and neo-tree are
mature and independently configurable, while snacks offers one dependency and a
single configuration surface. Worth prototyping on a branch rather than
migrating in place.

### Lazy-loading with `vim.pack`

`vim.pack.add()` installs packages under
`$XDG_DATA_HOME/nvim/site/pack/core/opt/`. Packages can be activated on demand
with `packadd`, which means plugin `require` calls must move behind a command or
filetype trigger. The plugins that currently cost the most at startup are the
first candidates.

### Startup profiling

Record a baseline, change one thing at a time, and compare totals:

```bash
nvim --startuptime /tmp/startup.log +qa
```

The first column in the log is the total time in milliseconds; the lines near
the end show the slowest sourced files.

### DAP scope

DAP is configured for Go only (`dap-go`). If Go debugging is not used, dropping
the DAP plugins and their Mason integration removes a meaningful amount of
startup work; otherwise, add debug adapters for the languages actually used.
