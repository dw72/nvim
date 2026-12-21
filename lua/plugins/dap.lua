-- Debug Adapter Protocol
-- See `:help nvim-dap`
--
-- Lazy-loaded: nvim-dap, dapui, mason-nvim-dap and dap-go are only required
-- when you press a debugging shortcut (<F5>, <F1>, <F2>, <F3>, <leader>db,
-- <leader>dB, <F7>). Nothing from this file runs at startup.

local dap_loaded = false
local dap, dapui
local function load_dap()
  if dap_loaded then return dap, dapui end
  dap_loaded = true

  dap = require 'dap'
  dapui = require 'dapui'

  require('mason-nvim-dap').setup {
    -- Makes a best effort to setup the various debuggers with
    -- reasonable debug configurations
    automatic_installation = true,
    -- You can provide additional configuration to the handlers,
    -- see mason-nvim-dap README for more information
    handlers = {},
    -- You'll need to check that you have the required things installed
    ensure_installed = {
      -- Update this to ensure that you have the debuggers for the langs you want
      -- 'delve',
    },
  }

  -- Dap UI setup
  dapui.setup {
    -- Set icons to characters that are more likely to work in every terminal.
    icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
    controls = {
      icons = {
        pause = '⏸',
        play = '▶',
        step_into = '⏎',
        step_over = '⏭',
        step_out = '⏮',
        step_back = 'b',
        run_last = '▶▶',
        terminate = '⏹',
        disconnect = '⏏',
      },
    },
  }

  dap.listeners.after.event_initialized['dapui_config'] = dapui.open
  dap.listeners.before.event_terminated['dapui_config'] = dapui.close
  dap.listeners.before.event_exited['dapui_config'] = dapui.close

  -- Install golang specific config
  require('dap-go').setup {
    delve = {
      -- On Windows delve must be run attached or it crashes.
      detached = vim.fn.has 'win32' == 0,
    },
  }

  return dap, dapui
end

-- Basic debugging keymaps. Each one loads DAP on first press.
local function dap_continue()
  local d = load_dap()
  d.continue()
end
local function dap_step_into()
  local d = load_dap()
  d.step_into()
end
local function dap_step_over()
  local d = load_dap()
  d.step_over()
end
local function dap_step_out()
  local d = load_dap()
  d.step_out()
end
local function dap_toggle_breakpoint()
  local d = load_dap()
  d.toggle_breakpoint()
end
local function dap_set_breakpoint()
  local d = load_dap()
  d.set_breakpoint(vim.fn.input 'Breakpoint condition: ')
end
local function dapui_toggle()
  local _, du = load_dap()
  du.toggle()
end

vim.keymap.set('n', '<F5>', dap_continue, { desc = 'Debug: Start/Continue' })
vim.keymap.set('n', '<F1>', dap_step_into, { desc = 'Debug: Step Into' })
vim.keymap.set('n', '<F2>', dap_step_over, { desc = 'Debug: Step Over' })
vim.keymap.set('n', '<F3>', dap_step_out, { desc = 'Debug: Step Out' })
vim.keymap.set('n', '<leader>db', dap_toggle_breakpoint, { desc = 'Debug: Toggle Breakpoint' })
vim.keymap.set('n', '<leader>dB', dap_set_breakpoint, { desc = 'Debug: Set Breakpoint' })
vim.keymap.set('n', '<F7>', dapui_toggle, { desc = 'Debug: See last session result.' })

-- vim: ts=2 sts=2 sw=2 et
