local dirs = { h = "left", j = "down", k = "up", l = "right" }

for key, dir in pairs(dirs) do
  rex.bind("alt+cmd+" .. key, "pane.focus", { direction = dir })
  rex.bind("alt+shift+cmd+" .. key, "pane.move", { direction = dir })
end
-- Rex 1.0 has one history across panes, tabs and sessions,
-- so repeating goes further back rather than toggling.
rex.bind("alt+cmd+-", "client.navigate.back")
rex.bind("alt+shift+cmd+f", "pane.zoom")
rex.bind("cmd+r", "session.rename")

rex.mode("resize", { exclusive = true })
rex.bind("alt+cmd+r", "client.mode.enter", { name = "resize" })
for key, dir in pairs(dirs) do
  rex.bind("resize/" .. key, "pane.resize", { direction = dir })
  rex.bind("resize/shift+" .. key, "pane.resize", { direction = dir, amount = 15 })
end
rex.bind("resize/=", "pane.balance")
