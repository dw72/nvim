-- [[ Install plugins via the built-in vim.pack plugin manager ]]
-- See `:help vim.pack`
--
-- Plugins are installed into $XDG_DATA_HOME/nvim/site/pack/core/opt/<name>/
-- and tracked in $XDG_CONFIG_HOME/nvim/nvim-pack-lock.json.
--
-- Run `:help vim.pack` for the full reference.  After the first launch any
-- missing plugins are downloaded automatically (confirm = false so startup
-- is not blocked by a prompt).

local add = vim.pack.add

add({
  -- Detect tabstop and shiftwidth automatically
  { src = 'https://github.com/tpope/vim-sleuth' },

  -- Git signs in the gutter
  { src = 'https://github.com/lewis6991/gitsigns.nvim' },

  -- Show pending keybinds
  { src = 'https://github.com/folke/which-key.nvim' },

  -- Fuzzy finder (files, LSP, etc.)
  { src = 'https://github.com/nvim-telescope/telescope.nvim' },
  { src = 'https://github.com/nvim-lua/plenary.nvim' },
  { src = 'https://github.com/nvim-telescope/telescope-fzf-native.nvim' },
  { src = 'https://github.com/nvim-telescope/telescope-ui-select.nvim' },
  { src = 'https://github.com/nvim-tree/nvim-web-devicons' },

  -- Autoformatter
  { src = 'https://github.com/stevearc/conform.nvim' },

  -- Completion (built in plugins/blink.lua; vim.pack has no `build` field)
  { src = 'https://github.com/saghen/blink.cmp' },
  -- blink.cmp v2 requires blink.lib as a separate dependency
  { src = 'https://github.com/saghen/blink.lib' },
  { src = 'https://github.com/L3MON4D3/LuaSnip' },
  { src = 'https://github.com/rafamadriz/friendly-snippets' },
  { src = 'https://github.com/folke/lazydev.nvim' },

  -- Colorscheme
  { src = 'https://github.com/folke/tokyonight.nvim' },

  -- Highlight TODO/FIXME/etc. comments
  { src = 'https://github.com/folke/todo-comments.nvim' },

  -- Collection of small independent modules (ai, surround, statusline, ...)
  { src = 'https://github.com/echasnovski/mini.nvim' },

  -- Highlight, edit, and navigate code
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },

  -- Debug Adapter Protocol
  { src = 'https://github.com/mfussenegger/nvim-dap' },
  { src = 'https://github.com/rcarriga/nvim-dap-ui' },
  { src = 'https://github.com/nvim-neotest/nvim-nio' },
  { src = 'https://github.com/jay-babu/mason-nvim-dap.nvim' },
  { src = 'https://github.com/leoluz/nvim-dap-go' },

  -- Indentation guides
  { src = 'https://github.com/lukas-reineke/indent-blankline.nvim' },

  -- Linting
  { src = 'https://github.com/mfussenegger/nvim-lint' },

  -- Auto-close / auto-rename pairs
  { src = 'https://github.com/windwp/nvim-autopairs' },

  -- File explorer
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim' },
  { src = 'https://github.com/MunifTanjim/nui.nvim' },

  -- LSP server installer (binaries only; configuration is native vim.lsp)
  { src = 'https://github.com/williamboman/mason.nvim' },
  { src = 'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim' },

  -- Color hex code highlighter
  { src = 'https://github.com/catgoose/nvim-colorizer.lua' },

  -- Ansible run from Neovim
  { src = 'https://github.com/mfussenegger/nvim-ansible' },
}, { confirm = false })

-- blink.cmp's Rust fuzzy matcher is compiled per commit, so an update makes
-- the current library stale. Build the new one right away (asynchronously)
-- instead of leaving it for the next startup. See lua/plugins/blink.lua.
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    if vim.uv.os_uname().sysname == 'Windows_NT' then return end
    if ev.data.spec.name ~= 'blink.cmp' or ev.data.kind ~= 'update' then return end

    -- Defer until vim.pack has finished applying the update.
    vim.schedule(function()
      local ok, blink = pcall(require, 'blink.cmp')
      if ok then blink.build() end -- async; notifies on success/failure
    end)
  end,
})
