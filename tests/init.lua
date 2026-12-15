-- Startup file for the test runner and for every child Neovim the tests start.
-- Run through `scripts/sandbox test`, never directly.

-- The tests delete buffers, spawn shells and may install plugins. Without the
-- sandbox's environment all of that would land in the real data directory.
if vim.env.NVIM_SANDBOX ~= '1' then
  io.stderr:write 'tests/init.lua: not inside the sandbox -- use scripts/sandbox test\n'
  vim.cmd 'cquit 1'
end

-- mini.test starts its child processes with `--clean`, which keeps the user
-- config and data directories off 'runtimepath' and 'packpath'. Put them back
-- so the child loads this config the way a normal start would.
local config = vim.fn.stdpath 'config'
local site = vim.fs.joinpath(vim.fn.stdpath 'data', 'site')

local function ensure(option, front, back)
  local current = vim.opt[option]:get()

  local function has(path)
    path = vim.fs.normalize(path)

    return vim.tbl_contains(current, function(entry) return vim.fs.normalize(entry) == path end, { predicate = true })
  end

  for i = #front, 1, -1 do
    if not has(front[i]) then vim.opt[option]:prepend(front[i]) end
  end

  for _, path in ipairs(back) do
    if not has(path) then vim.opt[option]:append(path) end
  end
end

ensure('runtimepath', { config, site }, { vim.fs.joinpath(site, 'after'), vim.fs.joinpath(config, 'after') })
ensure('packpath', { config, site }, {})

dofile(vim.fs.joinpath(config, 'init.lua'))
