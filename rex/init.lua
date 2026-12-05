-- Rex config, ported from ../ghostty/config.
-- Apply changes with `rex config reload`. List actions with `rex -C <client> actions`.

-- Split terminal
rex.bind("cmd+shift+h", "pane.split.left")
rex.bind("cmd+shift+j", "pane.split.down")
rex.bind("cmd+shift+k", "pane.split.up")
rex.bind("cmd+shift+l", "pane.split.right")

-- Navigate between splits
rex.bind("cmd+h", "pane.focus.left")
rex.bind("cmd+j", "pane.focus.down")
rex.bind("cmd+k", "pane.focus.up")
rex.bind("cmd+l", "pane.focus.right")

rex.bind("cmd+shift+e", "pane.balance")

-- Clear screen
rex.bind("cmd+;", "pane.send_key", { key = "ctrl+l" })

-- Send ctrl+f (was `text:\x06` in Ghostty)
rex.bind("cmd+f", "pane.send_key", { key = "ctrl+f" })

-- Sidebar
rex.bind("cmd+s", "client.sidebar.toggle")

-- Sessions
rex.bind("cmd+o", "session.switch")
rex.bind("cmd+shift+o", "session.new")
rex.bind("cmd+]", "session.next")
rex.bind("cmd+[", "session.previous")
rex.bind("cmd+shift+r", "session.rename")

-- Open Claude in a split, in the focused pane's directory (or args.dir)
local function pane_dir(block_id)
  local r = rex.block.call("com.superlogical.terminal", "pwd", { block_id = block_id })
  local url = r and r.pwd
  if not url then return os.getenv("HOME") end
  local path = url:gsub("^file://[^/]*", "")
  return (path:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

rex.action{
  name  = "ai_here",
  title = "Claude in This Directory",
  args  = { dir = "string?" },
  run   = function(ctx, args)
    local dir = args.dir or pane_dir(ctx.block_id)
    local r, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = "horizontal",
      side      = "after",
      ratio     = 0.6, -- existing pane keeps 60%
      focus     = true,
      layout    = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = { cwd = dir, shell = "/opt/homebrew/bin/nu", initial_input = "claude\n" },
      },
    }
    if err ~= nil then error(err, 0) end
    return r
  end,
}
rex.bind("cmd+shift+a", "ai_here")
rex.bind("cmd+shift+d", "ai_here", { dir = os.getenv("HOME") .. "/dotfiles" })
