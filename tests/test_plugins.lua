local H = dofile 'tests/helpers.lua'
local eq = H.eq

local child = H.new_child()
local T = H.new_set(child)

T['grug-far stays unloaded until its command runs'] = function()
  eq(child.lua_get "package.loaded['grug-far'] == nil", true)

  child.cmd 'GrugFar'

  eq(child.lua_get "package.loaded['grug-far'] ~= nil", true)
  eq(child.bo.filetype, 'grug-far')
end

T['LazygitOpen opens the file in the current window'] = function()
  child.cmd 'LazygitOpen README.md'

  eq(vim.fs.basename(child.api.nvim_buf_get_name(0)), 'README.md')
  eq(#child.api.nvim_tabpage_list_wins(0), 1)
end

T['treesitter attaches to a Lua buffer'] = function()
  child.cmd 'edit init.lua'

  eq(child.lua_get 'vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil', true)
  eq(child.bo.indentexpr, "v:lua.require'nvim-treesitter'.indentexpr()")
end

return T
