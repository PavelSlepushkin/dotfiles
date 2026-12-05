-- tmux prefix ctrl+b: keep it reachable for programs that use it themselves.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- ctrl+N switches tabs; cmd+N is left to skhd (focus display + macOS desktop N,
-- whose macOS shortcut was moved to ctrl+alt+cmd+N to free ctrl+N).
for i = 1, 9 do
  rex.unbind("cmd+[Digit" .. i .. "]")
  rex.bind("ctrl+[Digit" .. i .. "]", "client.tab.goto", { index = i })
end

-- tmux-style pane/tab bindings (prefix ctrl+b; see ~/.tmux.conf)
rex.bind("ctrl+b>c", "new_tab_home")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
-- " and % on a US layout
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>shift+5", "split_right_home")
for i = 1, 9 do
  rex.bind("ctrl+b>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+b>o", "pane.focus_next")
rex.bind("ctrl+b>left", "pane.focus.left")
rex.bind("ctrl+b>right", "pane.focus.right")
rex.bind("ctrl+b>up", "pane.focus.up")
rex.bind("ctrl+b>down", "pane.focus.down")

-- New tabs and side-by-side splits start in $HOME; the stacked split
-- (ctrl+b>") keeps the built-in behaviour and starts next to the pane above.
local home_shell = function()
  return rex.layout.block{
    flavor = "com.superlogical.terminal.shell",
    options = { cwd = os.getenv("HOME") },
  }
end

rex.action{
  name = "split_right_home",
  title = "Split Right in Home",
  run = function(ctx, args)
    return rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = "horizontal",
      side = "after",
      focus = true,
      layout = home_shell(),
    }
  end,
}

rex.unbind("cmd+t")
rex.bind("cmd+t", "new_tab_home")
rex.unbind("cmd+d")
rex.bind("cmd+d", "split_right_home")

-- tmux prefix+z: zoom/unzoom the current pane
rex.bind("ctrl+b>z", "pane.zoom")

-- Quick (drop-down) terminal on cmd+`, same key as ghostty (see ghostty/config).
-- Both claim it globally on macOS: run only one of them at a time.
rex.bind("cmd+`", "client.quick_terminal.toggle")
