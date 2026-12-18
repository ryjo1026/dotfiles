local dirs = { h = "left", j = "down", k = "up", l = "right" }

rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>,", "client.tab.rename")
rex.bind("ctrl+b>shift+7", "client.tab.close")
-- Rex 1.0 only has pane history across tabs and sessions.
rex.bind("ctrl+b>-", "client.navigate.back")
for i = 1, 9 do
  rex.bind("ctrl+b>" .. i, "client.tab.goto", { index = i })
end

rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>o", "pane.focus_next")
rex.bind("ctrl+b>;", "client.navigate.back")      -- Rex 1.0 has no in-tab history
rex.bind("ctrl+b>shift+1", "pane.move_to_new_tab")
rex.bind("ctrl+b>shift+e", "pane.balance")
for key, dir in pairs(dirs) do
  rex.bind("ctrl+b>" .. key, "pane.focus", { direction = dir })
  rex.bind("ctrl+b>shift+" .. key, "pane.move", { direction = dir })
end
for _, dir in ipairs({ "left", "down", "up", "right" }) do
  rex.bind("ctrl+b>" .. dir, "pane.focus", { direction = dir })
  rex.bind("ctrl+b>ctrl+" .. dir, "pane.resize", { direction = dir, amount = 1 })
  rex.bind("ctrl+b>alt+" .. dir, "pane.resize", { direction = dir, amount = 5 })
end

-- tmux's d detaches; Rex has no detach, so d stays unbound.
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>w", "session.switch")
rex.bind("ctrl+b>shift+4", "session.rename")
rex.bind("ctrl+b>shift+9", "session.previous")
rex.bind("ctrl+b>shift+0", "session.next")
rex.bind("ctrl+b>shift+d", "session.close")

rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("ctrl+b>]", "pane.paste")
rex.bind("ctrl+b>f", "client.find.open")
rex.bind("ctrl+b>shift+;", "client.palette.toggle")
