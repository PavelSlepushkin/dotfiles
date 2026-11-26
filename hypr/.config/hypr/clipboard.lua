-- Universal Clipboard Configuration (ported from Omarchy)
-- Enables macOS-style Command/Super+C and Super+V across all applications,
-- automatically translating to:
--   - Ctrl+Shift+C / Ctrl+Shift+V in terminals (to prevent sending SIGINT/interrupts)
--   - Ctrl+C / Ctrl+V in GUI apps (browsers, text editors, etc.)
-- Also provides Super+X (cut) and Super+A (select all).

-- Window rule to tag terminal emulators with dynamic tag 'terminal*'
hl.window_rule({
    name = "terminal-tag",
    match = {
        class = "(?i)(alacritty|kitty|com\\.mitchellh\\.ghostty|ghostty|foot|org\\.codeberg\\.dnkl\\.foot|wezterm|org\\.wezfurlong\\.wezterm|xfce4-terminal|gnome-terminal|konsole|ptyxis|xterm|rxvt|urxvt)",
    },
    tag = "+terminal",
})

-- Send key state with explicit modifiers to the focused surface by omitting
-- the window target, so shortcuts reach normal windows and focused layer-shell surfaces.
-- A virtual keyboard (like wtype) would merge physically held SUPER into the injected chord.
-- Splitting into explicit down/up states avoids synthetic keys getting stuck (Hyprland #14099).
local function send_shortcut_once(mods, key)
    return function()
        hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))

        hl.timer(function()
            hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
        end, { timeout = 50, type = "oneshot" })
    end
end

-- Check if active window is a terminal via dynamic tag or class name
local function active_window_is_terminal()
    local window = hl.get_active_window()
    if not window then
        return false
    end

    for _, tag in ipairs(window.tags or {}) do
        if tag:gsub("%*$", "") == "terminal" then
            return true
        end
    end

    -- Fallback check on window class
    local class = (window.class or ""):lower()
    if class:match("alacritty")
        or class:match("kitty")
        or class:match("ghostty")
        or class:match("foot")
        or class:match("wezterm")
        or class:match("terminal")
        or class:match("console")
        or class:match("ptyxis") then
        return true
    end

    return false
end

local function universal_clipboard_shortcut(default_mods, default_key, terminal_mods, terminal_key)
    return function()
        if active_window_is_terminal() then
            send_shortcut_once(terminal_mods, terminal_key)()
        else
            send_shortcut_once(default_mods, default_key)()
        end
    end
end

-- Universal clipboard keybindings (Super/Command)
hl.bind("SUPER + C", universal_clipboard_shortcut("CTRL", "C", "CTRL SHIFT", "C"), { description = "Universal copy" })
hl.bind("SUPER + V", universal_clipboard_shortcut("CTRL", "V", "CTRL SHIFT", "V"), { description = "Universal paste" })
hl.bind("SUPER + X", send_shortcut_once("CTRL", "X"), { description = "Universal cut" })
hl.bind("SUPER + A", send_shortcut_once("CTRL", "A"), { description = "Select all" })
