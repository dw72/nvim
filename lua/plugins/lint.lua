-- Linting
-- See `:help lint`

local lint = require 'lint'
lint.linters_by_ft = {
  markdown = { 'markdownlint' },
  python = { 'ruff' },
  javascript = { 'eslint' },
  typescript = { 'eslint' },
  javascriptreact = { 'eslint' },
  typescriptreact = { 'eslint' },
  sh = { 'shellcheck' },
  bash = { 'shellcheck' },
  yaml = { 'yamllint' },
}

-- Point nvim-lint to Mason-installed markdownlint binary
local mason_bin = vim.fs.joinpath(vim.fn.stdpath('data'), 'mason', 'bin')
local executable_suffix = vim.fn.has('win32') == 1 and '.cmd' or ''
lint.linters.markdownlint = vim.tbl_extend('force', lint.linters.markdownlint, {
  cmd = { vim.fs.joinpath(mason_bin, 'markdownlint' .. executable_suffix) },
})

-- Point nvim-lint to Mason-installed eslint_d binary
lint.linters.eslint = vim.tbl_extend('force', lint.linters.eslint, {
  cmd = { vim.fs.joinpath(mason_bin, 'eslint_d' .. executable_suffix) },
})

-- Create autocommand which carries out the actual linting
-- on the specified events.
local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = lint_augroup,
  callback = function()
    -- Only run the linter in buffers that you can modify in order to
    -- avoid superfluous noise, notably within the handy LSP pop-ups that
    -- describe the hovered symbol using Markdown.
    if vim.opt_local.modifiable:get() then
      lint.try_lint()
    end
  end,
})

-- vim: ts=2 sts=2 sw=2 et
