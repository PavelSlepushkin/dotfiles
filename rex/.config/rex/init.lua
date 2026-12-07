-- tmux prefix ctrl+b: keep it reachable for programs that use it themselves.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- ctrl+N switches tabs; cmd+N is left to skhd (focus display + macOS desktop N,
-- whose macOS shortcut was moved to ctrl+alt+cmd+N to free ctrl+N).
for i = 1, 9 do
  rex.unbind("cmd+[Digit" .. i .. "]")
  rex.bind("ctrl+[Digit" .. i .. "]", "client.tab.goto", { index = i })
end

-- tmux-style pane/tab bindings (prefix ctrl+b; see ~/.tmux.conf)
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
-- " and % on a US layout
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
for i = 1, 9 do
  rex.bind("ctrl+b>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+b>o", "pane.focus_next")
rex.bind("ctrl+b>left", "pane.focus.left")
rex.bind("ctrl+b>right", "pane.focus.right")
rex.bind("ctrl+b>up", "pane.focus.up")
rex.bind("ctrl+b>down", "pane.focus.down")

-- tmux prefix+z: zoom/unzoom the current pane
rex.bind("ctrl+b>z", "pane.zoom")

-- Quick (drop-down) terminal on cmd+`, same key as ghostty (see ghostty/config).
-- Both claim it globally on macOS: run only one of them at a time.
rex.bind("cmd+`", "client.quick_terminal.toggle")

-- extrakto-style word picker (tmux prefix+tab), same flow as ghostty/config: dump the
-- pane's scrollback to a temp file, type its path at the prompt, then send ^X^X i / ^X^X y
-- for the zsh widget (zsh functions.zsh _extract_widget). zsh prompt only.
local terminal = "com.superlogical.terminal"
local EXTRACT_BYTES = 200000 -- tail of the scrollback to dump

rex.action{
  name  = "extract",
  title = "Extract Word from Pane…",
  args  = { key = "string" }, -- i = insert, y = copy
  run   = function(ctx, args)
    local head, err = rex.block.call(terminal, "format",
      { block_id = ctx.block_id, trim = true, unwrap = true, max_bytes = 1 })
    if head == nil then error(err, 0) end
    local text = head.content
    if head.id ~= nil then -- more than one reply: read only the tail
      local r, err2 = rex.block.call(terminal, "blob_read", { block_id = ctx.block_id,
        id = head.id, offset = math.max(0, head.total - EXTRACT_BYTES), max_bytes = EXTRACT_BYTES })
      if r == nil then error(err2, 0) end
      text = r.data
    end
    local path = os.tmpname()
    local f = assert(io.open(path, "w"))
    f:write(text)
    f:close()
    rex.block.call(terminal, "write", { block_id = ctx.block_id, data = path .. "\24\24" .. args.key })
  end,
}

rex.bind("ctrl+b>tab", "extract", { key = "i" })
rex.bind("ctrl+b>shift+tab", "extract", { key = "y" })
