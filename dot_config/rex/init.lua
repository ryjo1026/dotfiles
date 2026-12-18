require("keys")
require("tmux")
require("fork")

-- "rexdiff install" writes rexdiff.lua and rexdiff_toggle.lua per machine.
-- Rex's Lua has no package.searchpath.
local function on_package_path(module)
  for dir in package.path:gmatch("[^;]+") do
    local f = io.open((dir:gsub("%?", module)))
    if f then
      f:close()
      return true
    end
  end
  return false
end

if on_package_path("rexdiff") then
  require("rexdiff")
end
