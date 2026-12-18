-- Rex hands the action the focused pane (ctx.block_id), whose foreground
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
