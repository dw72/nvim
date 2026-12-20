-- Sorting helpers for the current buffer or the last visual selection.
local M = {}

--- Sort lines: whole buffer in normal mode, selected range in visual mode.
--- NOTE: `:sort u` is case sensitive, so `Apple` and `apple` are both kept.
--- @param opts? { unique?: boolean }
function M.lines(opts)
  opts = opts or {}
  local flags = opts.unique and ' u' or ''
  local mode = vim.fn.mode()
  if mode == 'v' or mode == 'V' or mode == '\22' then
    -- Derive the range from the visual selection: the '<,'> marks are only
    -- updated once visual mode is left, so they are not usable here.
    local first, last = vim.fn.line 'v', vim.fn.line '.'
    if first > last then
      first, last = last, first
    end
    vim.cmd(('%d,%dsort%s'):format(first, last, flags))
  else
    vim.cmd('sort' .. flags)
  end
end

return M
