local H = dofile 'tests/helpers.lua'
local eq = H.eq

local child = H.new_child()
local T = H.new_set(child)

local function remove() return child.lua_get "{ require('custom.buffer').remove() }" end

local function window_count() return #child.api.nvim_tabpage_list_wins(0) end

T['keeps the window and shows the previous buffer'] = function()
  child.cmd 'edit init.lua'
  local first = child.api.nvim_get_current_buf()
  child.cmd 'edit README.md'
  local second = child.api.nvim_get_current_buf()
  child.cmd 'split'

  eq(remove(), { true })

  eq(window_count(), 2)
  eq(child.api.nvim_buf_is_valid(second), false)
  eq(child.api.nvim_get_current_buf(), first)
end

T['leaves an empty buffer after the last file'] = function()
  child.cmd 'edit init.lua'
  local file = child.api.nvim_get_current_buf()
  child.cmd 'split'

  eq(remove(), { true })

  eq(window_count(), 2)
  eq(child.api.nvim_buf_is_valid(file), false)
  eq(child.api.nvim_buf_get_name(0), '')
end

T['refuses a buffer with unsaved changes'] = function()
  child.cmd 'edit init.lua'
  local file = child.api.nvim_get_current_buf()
  child.api.nvim_buf_set_lines(0, 0, 0, false, { 'changed' })

  eq(remove(), { false, 'buffer has unsaved changes' })
  eq(child.api.nvim_buf_is_valid(file), true)
end

T['refuses a terminal'] = function()
  child.lua "require('custom.terminal').new()"

  eq(remove(), { false, 'use <leader>tc to close a terminal' })
end

T['<leader>ba closes every other buffer'] = function()
  child.cmd 'edit init.lua'
  child.cmd 'edit CHEATSHEET.md'
  child.cmd 'edit README.md'

  child.type_keys ' ba'

  local listed = child.lua_get [[vim.tbl_filter(function(buf) return vim.bo[buf].buflisted end, vim.api.nvim_list_bufs())]]

  eq(listed, { child.api.nvim_get_current_buf() })
  eq(vim.fs.basename(child.api.nvim_buf_get_name(0)), 'README.md')
end

return T
