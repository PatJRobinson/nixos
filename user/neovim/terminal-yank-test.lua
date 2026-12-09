-- Run with nvim --headless -u NONE -l terminal-yank-test.lua.
vim.o.scrollback = 100
vim.o.report = 100

local window
local function terminal(text)
  if window then
    vim.api.nvim_win_close(window, true)
  end
  local buffer = vim.api.nvim_create_buf(false, true)
  window = vim.api.nvim_open_win(buffer, true, {
    relative = 'editor', row = 0, col = 0, width = 40, height = 8, style = 'minimal',
  })
  local channel = vim.api.nvim_open_term(buffer, {})
  vim.api.nvim_chan_send(channel, text)
  assert(vim.wait(1000, function()
    return vim.api.nvim_buf_get_lines(0, 0, -1, false)[1] ~= ''
  end), 'terminal output did not arrive')
end

local function yank(keys, expected, register_type)
  vim.cmd.normal({ args = { keys }, bang = true })
  assert(vim.fn.getreg('"') == expected, vim.inspect(vim.fn.getreg('"')))
  assert(vim.fn.getregtype('"') == register_type, vim.fn.getregtype('"'))
end

local full = string.rep('a', 40)
local space = string.rep('b', 39) .. ' '
local text = full .. 'end\r\n' .. space .. 'word\r\n' .. full .. '\r\nlast'
local expected = full .. 'end\n' .. space .. 'word\n' .. full .. '\nlast'

terminal(text)
yank('gg0v5j3ly', expected, 'v')
yank('gg6yy', expected .. '\n', 'V')

-- Exercise the same boundaries once the initial rows have moved to scrollback.
terminal(text .. string.rep('\r\nmore', 20))
yank('gg0v5j3ly', expected, 'v')

-- Widen an active screen and verify reflow still preserves hard newlines.
terminal(text)
vim.api.nvim_win_set_width(window, 60)
assert(vim.wait(1000, function()
  return vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] == full .. 'end'
end), 'terminal did not reflow')
yank('gg0v3j3ly', expected, 'v')

print('Terminal yank tests passed')
