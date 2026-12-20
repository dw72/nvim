-- Ansible run playbook/role from Neovim
-- https://github.com/mfussenegger/nvim-ansible
--
-- This plugin exposes `ansible.run()` (no `setup()`). Load the module once so
-- its filetype detection / ftplugin are registered, then map `<leader>ta`.

require('ansible')

vim.keymap.set('n', '<leader>ta', function()
  require('ansible').run()
end, { desc = 'Ansible Run Playbook/Role', silent = true })

-- vim: ts=2 sts=2 sw=2 et
