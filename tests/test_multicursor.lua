local H = dofile 'tests/helpers.lua'
local eq = H.eq

local child = H.new_child()
local T = H.new_set(child)

-- Built into Neovim 0.13; there is nothing to test on 0.12.
local function needs_multicursor()
  if child.fn.has 'nvim-0.13' == 0 then MiniTest.skip 'multicursor needs Neovim 0.13' end
end

local function cursors()
  return child.lua_get [[#vim.api.nvim_buf_get_extmarks(0, vim.api.nvim_create_namespace 'nvim.multicursor', 0, -1, {})]]
end

local function lines() return child.api.nvim_buf_get_lines(0, 0, -1, false) end

T['Q places cursors and an edit lands at each of them'] = function()
  needs_multicursor()
  child.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'two', 'three' })

  child.type_keys('Q', 'j', 'Q', 'j')
  eq(cursors(), 2)

  child.type_keys('I', '- ', '<Esc>')
  eq(lines(), { '- one', '- two', '- three' })
end

T['<Esc> clears the cursors'] = function()
  needs_multicursor()
  child.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'two', 'three' })
  child.type_keys('Q', 'j', 'Q', 'j')

  child.type_keys '<Esc>'
  eq(cursors(), 0)

  child.type_keys('I', '- ', '<Esc>')
  eq(lines(), { 'one', 'two', '- three' })
end

T['visual Q puts a cursor on every selected line'] = function()
  needs_multicursor()
  child.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'two', 'three' })

  child.type_keys('V', 'G', 'Q')
  child.type_keys('A', '!', '<Esc>')

  eq(lines(), { 'one!', 'two!', 'three!' })
end

return T
