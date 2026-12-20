-- Mason: installs LSP servers, linters, formatters, debug adapters.
-- The actual LSP *configuration* is handled natively by vim.lsp.config in lsp.lua;
-- mason here is only the binary installer.

require('mason').setup()

-- Make sure mason-installed binaries are found on PATH so native
-- vim.lsp.config can exec them (e.g. lua-language-server, ansible-language-server).
local path_separator = vim.fn.has('win32') == 1 and ';' or ':'
local mason_bin = vim.fs.joinpath(vim.fn.stdpath('data'), 'mason', 'bin')
vim.env.PATH = mason_bin .. path_separator .. (vim.env.PATH or '')

local ensure_installed = {
  -- LSP servers
  'lua-language-server',
  'ansible-language-server',
  'dockerfile-language-server',
  'docker-compose-language-service',
  'pyright',
  'typescript-language-server',
  'rust-analyzer',
  'bash-language-server',
  'yaml-language-server',
  'json-lsp',
  -- Formatters / linters / tools
  'stylua', -- Used to format Lua code
  'ruff', -- Python linter + formatter
  'black', -- Python formatter
  'isort', -- Python import sorter
  'prettier', -- JS/TS/YAML/JSON formatter
  'eslint_d', -- JS/TS linter
  'shfmt', -- Shell formatter
  'shellcheck', -- Shell linter
  'yamlfmt', -- YAML formatter
  'yamllint', -- YAML linter
  'markdownlint', -- Used to lint Markdown files
}

-- PowerShell Editor Services only runs on Windows (needs pwsh)
if vim.fn.has('win32') == 1 then
  table.insert(ensure_installed, 'powershell-editor-services')
end

require('mason-tool-installer').setup {
  ensure_installed = ensure_installed,
}

-- docker-compose-language-service is optional; install it manually via :Mason
-- if you need it (its mason package name is not guaranteed).

-- vim: ts=2 sts=2 sw=2 et
