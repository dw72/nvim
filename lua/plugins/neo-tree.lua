-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim
--
-- Lazy-loaded: only required when you press <leader>e or \.

local neo_tree_loaded = false
local function load_neo_tree()
  if neo_tree_loaded then return end
  neo_tree_loaded = true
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
end

vim.keymap.set('n', '<leader>e', function()
  load_neo_tree()
  vim.cmd 'Neotree toggle'
end, { desc = '[E]xplorer toggle', silent = true })

vim.keymap.set('n', '\\', function()
  load_neo_tree()
  vim.cmd 'Neotree reveal'
end, { desc = 'NeoTree reveal', silent = true })

-- vim: ts=2 sts=2 sw=2 et
