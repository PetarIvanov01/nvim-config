local H = dofile 'tests/helpers.lua'
local eq = H.eq

local child = H.new_child()
local T = H.new_set(child)

local function term(name) child.lua(("require('custom.terminal').%s()"):format(name)) end

---Buffers of the terminal panes on the current tab page, left to right.
local function panes()
  return child.lua_get [[(function()
    local result = {}

    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local buf = vim.api.nvim_win_get_buf(win)

      if vim.b[buf].custom_terminal then table.insert(result, buf) end
    end

    return result
  end)()]]
end

local function terminals()
  return child.lua_get [[vim.tbl_filter(function(buf) return vim.b[buf].custom_terminal == true end, vim.api.nvim_list_bufs())]]
end

local function in_terminal() return child.lua_get 'vim.b.custom_terminal == true' end

T['toggle opens a 12-line panel below the editor'] = function()
  child.cmd 'edit init.lua'
  term 'toggle'

  eq(#panes(), 1)
  eq(in_terminal(), true)
  eq(child.api.nvim_win_get_height(0), 12)
  eq(child.bo.buftype, 'terminal')
  eq(child.bo.buflisted, false)
  eq(child.fn.mode(), 'n')
  eq(#child.api.nvim_tabpage_list_wins(0), 2)
end

T['toggle hides a focused panel and brings the same terminal back'] = function()
  term 'toggle'
  local shown = panes()

  term 'toggle'
  eq(panes(), {})
  eq(terminals(), shown)

  term 'toggle'
  eq(panes(), shown)
end

T['toggle steps into a visible panel instead of hiding it'] = function()
  child.cmd 'edit init.lua'
  term 'toggle'
  child.cmd 'wincmd k'
  eq(in_terminal(), false)

  term 'toggle'

  eq(#panes(), 1)
  eq(in_terminal(), true)
end

T['vnew adds a pane and hiding remembers both'] = function()
  term 'toggle'
  term 'vnew'
  local shown = panes()
  eq(#shown, 2)

  term 'toggle'
  eq(panes(), {})

  term 'toggle'
  eq(panes(), shown)
end

T['next and prev cycle the terminals through one pane'] = function()
  term 'toggle'
  local first = child.api.nvim_get_current_buf()
  term 'new'
  local second = child.api.nvim_get_current_buf()

  eq(#panes(), 1)
  eq(first ~= second, true)

  term 'next'
  eq(child.api.nvim_get_current_buf(), first)

  term 'prev'
  eq(child.api.nvim_get_current_buf(), second)
end

T['close protects the last terminal'] = function()
  term 'toggle'
  term 'close'

  eq(#terminals(), 1)
  eq(child.messages():match 'Cannot close the last terminal' ~= nil, true)
end

T['close removes one of two terminals and keeps the pane'] = function()
  term 'toggle'
  term 'new'
  term 'close'

  eq(#terminals(), 1)
  eq(#panes(), 1)
end

T['full shows the terminal on its own tab page and closes it again'] = function()
  child.cmd 'edit init.lua'
  term 'toggle'
  local buf = child.api.nvim_get_current_buf()

  term 'full'
  eq(#child.api.nvim_list_tabpages(), 2)
  eq(#child.api.nvim_tabpage_list_wins(0), 1)
  eq(child.api.nvim_get_current_buf(), buf)

  term 'full'
  eq(#child.api.nvim_list_tabpages(), 1)
end

T['stays out of the buffer list'] = function()
  child.cmd 'edit init.lua'
  term 'toggle'
  term 'new'

  local listed = child.lua_get [[vim.tbl_filter(function(buf) return vim.bo[buf].buflisted and vim.bo[buf].buftype == 'terminal' end, vim.api.nvim_list_bufs())]]

  eq(listed, {})
end

return T
