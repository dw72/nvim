-- lazydev configures Lua LSP for your Neovim config, runtime and plugins
-- used for completion, annotations and signatures of Neovim APIs
-- See `:help lazydev`

require('lazydev').setup {
  library = {
    -- Load luvit types when the `vim.uv` word is found
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
  },
}

-- vim: ts=2 sts=2 sw=2 et
