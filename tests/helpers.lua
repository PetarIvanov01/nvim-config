-- Shared by the test files: `local H = dofile 'tests/helpers.lua'`.
local H = {}

H.eq = MiniTest.expect.equality

---A child Neovim running the full config. Call `child.setup()` before each case
---for a fresh process and `child.stop()` once the file is done.
function H.new_child()
  local child = MiniTest.new_child_neovim()

  function child.setup()
    child.restart { '-u', 'tests/init.lua' }
    -- Tall enough for an editor window above the 12-line terminal panel.
    child.o.lines = 40
    child.o.columns = 120
  end

  ---Everything `:messages` holds, for asserting that nothing went wrong.
  function child.messages() return child.cmd_capture 'messages' end

  return child
end

---A test set whose cases each get a freshly started `child`.
function H.new_set(child)
  return MiniTest.new_set {
    hooks = {
      pre_case = child.setup,
      post_once = child.stop,
    },
  }
end

return H
