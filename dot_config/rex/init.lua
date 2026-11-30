-- Rex config, migrated from tmux, Ghostty and cmux.

-- Prefix ctrl+b starts sequences; pass ctrl+b itself through to programs.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- tmux (~/.tmux.conf)
rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })

-- cmux (~/.config/cmux/cmux.json)
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>,", "client.tab.rename")
rex.bind("ctrl+b>x", "client.tab.close")
rex.bind("ctrl+b>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("cmd+r", "session.rename")
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>d", "session.close")
rex.bind("ctrl+b>f", "client.find.open")

-- Fork the Claude conversation in the focused pane into a new tab or a split beside it.
-- Neither Rex nor cmux has a native fork. Rex hands the action the focused pane (ctx.block_id), whose foreground
-- pid maps to ~/.claude/sessions/<pid>.json (undocumented Claude Code internals) for the session ID and cwd.
-- Permission mode isn't recorded there, so the fork starts in the default mode.
local function fork_layout(ctx)
  local p, err = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
  if p == nil then error(err, 0) end
  local fg = p.foreground
  if fg == nil or fg.name ~= "claude" then error("focused pane isn't running claude", 0) end

  local f = io.open(os.getenv("HOME") .. "/.claude/sessions/" .. fg.pid .. ".json")
  if f == nil then error("no Claude session file for pid " .. fg.pid, 0) end
  local s = rex.json.decode(f:read("*a"))
  f:close()

  return rex.layout.block{
    flavor  = "com.superlogical.terminal.shell",
    options = {
      cwd     = s.cwd or fg.cwd,
      command = { "claude", "--resume", s.sessionId, "--fork-session" },
    },
  }
end

rex.action{
  name  = "fork_conversation",
  title = "Fork Conversation to New Tab",
  run   = function(ctx)
    local _, err = rex.session.new_window{ layout = fork_layout(ctx) }
    if err ~= nil then error(err, 0) end
  end,
}
rex.bind("ctrl+b>shift+f", "fork_conversation")

rex.action{
  name  = "fork_conversation_split",
  title = "Fork Conversation to Split",
  run   = function(ctx)
    local _, err = rex.session.new_split{
      anchor_id = ctx.block_id, direction = "horizontal", side = "after",
      focus = true, layout = fork_layout(ctx),
    }
    if err ~= nil then error(err, 0) end
  end,
}
rex.bind("ctrl+b>shift+s", "fork_conversation_split")
