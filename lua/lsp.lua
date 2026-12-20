-- [[ Language Server Protocol (native) ]]
--
-- This replaces nvim-lspconfig / mason-lspconfig with Neovim's built-in
-- LSP configuration API:
--   • vim.lsp.config(name, cfg)   defines / overrides a server config
--   • vim.lsp.enable(name)        auto-activates it on matching buffers
-- See `:help vim.lsp.config`, `:help vim.lsp.enable`, `:help lsp`

-- ---- Capabilities ----
-- Broadcast completion/snippet capabilities to servers. Prefer blink.cmp's
-- capability table when blink is available, otherwise fall back to the
-- built-in client capabilities.
local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_blink, blink = pcall(require, 'blink.cmp')
if ok_blink and blink.get_lsp_capabilities then
  capabilities = vim.tbl_deep_extend('force', {}, capabilities, blink.get_lsp_capabilities())
end

-- ---- Diagnostics ----
-- See `:help vim.diagnostic.config()`
vim.diagnostic.config {
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN] = '󰀪 ',
      [vim.diagnostic.severity.INFO] = '󰋽 ',
      [vim.diagnostic.severity.HINT] = '󰌶 ',
    },
  } or {},
  virtual_text = {
    source = 'if_many',
    spacing = 2,
    format = function(diagnostic)
      local diagnostic_message = {
        [vim.diagnostic.severity.ERROR] = diagnostic.message,
        [vim.diagnostic.severity.WARN] = diagnostic.message,
        [vim.diagnostic.severity.INFO] = diagnostic.message,
        [vim.diagnostic.severity.HINT] = diagnostic.message,
      }
      return diagnostic_message[diagnostic.severity]
    end,
  },
}

-- ---- Server definitions ----
-- Add any additional override configuration here. Available keys:
--   cmd (table): command used to start the server
--   filetypes (table): filetypes to auto-attach to
--   root_markers (table): files/dirs used to decide the workspace root
--   capabilities (table): override fields in capabilities
--   settings (table): settings sent to the server (server-defined schema)
--   init_options (table): initialization options
local servers = {
  lua_ls = {
    cmd = { 'lua-language-server' },
    filetypes = { 'lua' },
    root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
    settings = {
      Lua = {
        completion = {
          callSnippet = 'Replace',
        },
        -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
        -- diagnostics = { disable = { 'missing-fields' } },
      },
    },
  },

  ansiblels = {
    cmd = { 'ansible-language-server' },
    filetypes = { 'yaml.ansible' },
    root_markers = { '.git' },
  },

  docker_language_server = {
    cmd = { 'docker-langserver' },
    filetypes = { 'dockerfile' },
    root_markers = { '.git', 'Dockerfile' },
  },

  docker_compose_language_service = {
    cmd = { 'docker-compose-language-service' },
    filetypes = { 'yaml.docker-compose' },
    root_markers = { '.git', 'docker-compose.yml', 'docker-compose.yaml', 'compose.yaml', 'compose.yml' },
  },

  pyright = {
    cmd = { 'pyright-langserver', '--stdio' },
    filetypes = { 'python' },
    root_markers = { 'pyproject.toml', 'setup.py', 'setup.cfg', 'requirements.txt', 'Pipfile', 'pyrightconfig.json', '.git' },
  },

  ts_ls = {
    cmd = { 'typescript-language-server', '--stdio' },
    filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
    root_markers = { 'package.json', 'tsconfig.json', 'jsconfig.json', '.git' },
  },

  gopls = {
    cmd = { 'gopls' },
    filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
    root_markers = { 'go.mod', '.git' },
  },

  rust_analyzer = {
    cmd = { 'rust-analyzer' },
    filetypes = { 'rust' },
    root_markers = { 'Cargo.toml', '.git' },
  },

  bashls = {
    cmd = { 'bash-language-server', 'start' },
    filetypes = { 'sh', 'bash' },
    root_markers = { '.git' },
  },

  yamlls = {
    cmd = { 'yaml-language-server', '--stdio' },
    filetypes = { 'yaml' },
    root_markers = { '.git', '.yamllint' },
  },

  jsonls = {
    cmd = { 'vscode-json-language-server', '--stdio' },
    filetypes = { 'json', 'jsonc' },
    root_markers = { '.git', 'package.json' },
  },

}

-- PowerShell Editor Services (Windows only): stdio-based launch via pwsh.
-- Neovim's built-in filetype for .ps1/.psd1/.psm1 is 'ps1', .ps1xml is 'ps1xml'.
if vim.fn.has('win32') == 1 then
  local bundle_path = vim.fn.stdpath 'data' .. '/mason/packages/powershell-editor-services/'
  local log_path = vim.fn.stdpath 'log' .. '/powershell_es.log'
  local session_path = vim.fn.stdpath 'cache' .. '/powershell_es_session.json'
  local nvim_version = vim.version()
  local host_version = string.format('%d.%d.%d', nvim_version.major, nvim_version.minor, nvim_version.patch)

  servers.powershell_es = {
    cmd = {
      'pwsh', '-NoProfile', '-Command',
      bundle_path .. 'Start-EditorServices.ps1',
      '-BundledModulesPath', bundle_path,
      '-LogLevel', 'Normal',
      '-LogPath', log_path,
      '-SessionDetailsPath', session_path,
      '-AdditionalModules', '[]',
      '-HostName', 'Neovim',
      '-HostProfileId', 'neovim',
      '-HostVersion', host_version,
      '-Stdio',
    },
    filetypes = { 'ps1', 'ps1xml' },
    root_markers = { '.git' },
    settings = { powershell = { codeFormatting = { Preset = 'OTBS' } } },
    init_options = {
      enableProfileLoading = false,
    },
  }
end

-- Set capabilities on every server config (merged with any per-server ones)
for name, config in pairs(servers) do
  config.capabilities = vim.tbl_deep_extend('force', {}, capabilities, config.capabilities or {})
  vim.lsp.config(name, config)
  vim.lsp.enable(name)
end

-- Add a root-marker heuristic so ansible playbooks open as yaml.ansible
vim.api.nvim_create_autocmd({ 'BufNewFile', 'BufReadPost', 'BufRead' }, {
  pattern = { '*/ansible/*.yaml', '*/ansible/*.yml', '*.ansible.yaml', '*.ansible.yml' },
  callback = function()
    vim.bo.filetype = 'yaml.ansible'
  end,
})

-- ---- LspAttach keymaps ----
-- Runs once per buffer when an LSP client attaches.
-- See `:help LspAttach`
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('native-lsp-attach', { clear = true }),
  callback = function(event)
    -- Helper to define buffer-local keymaps
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    -- Rename the variable under your cursor.
    map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

    -- Execute a code action.
    map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

    -- Find references for the word under your cursor.
    map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')

    -- Jump to the implementation of the word under your cursor.
    map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

    -- Jump to the definition of the word under your cursor.
    map('grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

    -- Goto Declaration (not Definition)
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    -- Fuzzy find all the symbols in your current document.
    map('gO', require('telescope.builtin').lsp_document_symbols, 'Open Document Symbols')

    -- Fuzzy find all the symbols in your current workspace.
    map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')

    -- Jump to the type of the word under your cursor.
    map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition')

    -- Highlight references of the word under your cursor when it rests there.
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
      local highlight_augroup = vim.api.nvim_create_augroup('native-lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })
    end

    -- Toggle inlay hints if the server supports them
    if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
      map('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
      end, '[T]oggle Inlay [H]ints')
    end
  end,
})

-- vim: ts=2 sts=2 sw=2 et
