local H = dofile 'tests/helpers.lua'
local eq = H.eq

local child = H.new_child()
local T = H.new_set(child)

T['runs inside the sandbox'] = function()
  local data = vim.fs.normalize(child.fn.stdpath 'data')
  local sandbox = vim.fs.normalize(child.env.XDG_DATA_HOME)

  eq(child.env.NVIM_SANDBOX, '1')
  eq(vim.startswith(data, sandbox), true)
end

T['loads the checkout under test'] = function() eq(vim.fs.normalize(child.fn.stdpath 'config'), vim.fs.normalize(vim.fn.getcwd())) end

T['starts without errors'] = function()
  local messages = child.messages()

  eq(child.v.errmsg, '')
  eq(messages:match 'E%d+:', nil)
  eq(messages:lower():match 'error', nil)
end

-- Add a key here when a feature adds one: a mapping that silently disappears
-- (a renamed function, a file no longer required) fails this case.
local normal_keys = {
  '<S-h>',
  '<S-l>',
  '<C-h>',
  '<C-j>',
  '<C-k>',
  '<C-l>',
  '<leader>v',
  '<leader>e',
  '\\',
  '<leader>bn',
  '<leader>bp',
  '<leader>bd',
  '<leader>bb',
  '<leader>ba',
  '<leader>`',
  '<leader>tf',
  '<leader>tn',
  '<leader>tv',
  '<leader>t]',
  '<leader>t[',
  '<leader>tc',
  '<leader>gg',
  '<leader><leader>',
  '<leader>sf',
  '<leader>sg',
  '<leader>sw',
  '<leader>sh',
  '<leader>sk',
  '<leader>ss',
  '<leader>sd',
  '<leader>sr',
  '<leader>sR',
  '<leader>s.',
  '<leader>sc',
  '<leader>sn',
  '<leader>sb',
  '<leader>s/',
  '<leader>/',
  '<leader>f',
  '<leader>d',
  '<leader>q',
  '<leader>uc',
  '<leader>um',
}

T['defines its normal-mode keys'] = function()
  local missing = child.lua_func(function(keys)
    local result = {}

    for _, lhs in ipairs(keys) do
      if vim.fn.maparg(lhs, 'n') == '' then table.insert(result, lhs) end
    end

    return result
  end, normal_keys)

  eq(missing, {})
end

local commands = { 'LazygitOpen', 'LspLog', 'GrugFar', 'GrugFarWithin', 'TSC', 'Neotree', 'Mason', 'ConformInfo' }

T['defines its commands'] = function()
  local missing = child.lua_func(function(names)
    local result = {}

    for _, name in ipairs(names) do
      if vim.fn.exists(':' .. name) ~= 2 then table.insert(result, name) end
    end

    return result
  end, commands)

  eq(missing, {})
end

T['highlights a yank without errors'] = function()
  -- The config yanks to the system clipboard. A test must not overwrite what
  -- is on it, and the clipboard tool can stall a headless child.
  child.o.clipboard = ''
  child.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'two' })
  child.type_keys 'yy'

  eq(child.v.errmsg, '')
  eq(child.fn.getreg '"', 'one\n')
end

T['selects a shell that exists'] = function() eq(child.fn.executable(child.o.shell), 1) end

return T
