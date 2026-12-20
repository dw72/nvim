-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

require('neo-tree').setup {
  filesystem = {
    hijack_netrw = true,
    window = {
      mappings = {
        ['\\'] = 'close_window',
      },
    },
  },
}

vim.keymap.set('n', '<leader>e', ':Neotree toggle<CR>', { desc = '[E]xplorer toggle', silent = true })
vim.keymap.set('n', '\\', ':Neotree reveal<CR>', { desc = 'NeoTree reveal', silent = true })

-- vim: ts=2 sts=2 sw=2 et
