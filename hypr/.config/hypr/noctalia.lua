-- Noctalia Integration for Hyprland
-- Documentation: https://docs.noctalia.dev/noctalia/compositor-settings/hyprland/

---------------------------
-- 1. Autostart Noctalia --
---------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
end)

----------------------------
-- 2. Compositor Settings --
----------------------------
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,
    },

    decoration = {
        rounding       = 20,
        rounding_power = 2,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 2,
            vibrancy = 0.1696,
        },
    },
})

------------------------------
-- 3. Persistent Workspaces --
------------------------------
-- Keeps empty workspaces visible in Noctalia's bar / workspace indicator
hl.workspace_rule({ workspace = "1", persistent = true, default_name = "web" })
hl.workspace_rule({ workspace = "2", persistent = true, default_name = "code" })
hl.workspace_rule({ workspace = "3", persistent = true, default_name = "chat" })
hl.workspace_rule({ workspace = "4", persistent = true, default_name = "game" })
hl.workspace_rule({ workspace = "5", persistent = true, default_name = "design" })

---------------------
-- 4. IPC Keybinds --
---------------------
local mainMod = "SUPER"
local ipc     = "noctalia msg "

-- Core binds
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"), { description = "Noctalia App Launcher" })
hl.bind(mainMod .. " + S",     hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"), { description = "Noctalia Control Center" })
hl.bind(mainMod .. " + comma", hl.dsp.exec_cmd(ipc .. "settings-toggle"), { description = "Noctalia Settings" })
hl.bind("ALT + Tab",           hl.dsp.exec_cmd(ipc .. "window-switcher hold"), { description = "Window Switcher" })

-- Media & Brightness keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(ipc .. "volume-up"),       { locked = true, repeating = true, description = "Volume Up" })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(ipc .. "volume-down"),     { locked = true, repeating = true, description = "Volume Down" })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd(ipc .. "volume-mute"),     { locked = true, description = "Volume Mute" })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(ipc .. "brightness-up"),   { locked = true, repeating = true, description = "Brightness Up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"), { locked = true, repeating = true, description = "Brightness Down" })

-------------------------
-- 5. Noctalia Windows --
-------------------------
hl.window_rule({
    name  = "noctalia-settings-window",
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
    size  = { 1080, 920 },
})

----------------------------
-- 6. Blur & Layer Rules  --
----------------------------
-- Enable blur for Noctalia's bar, panels, dock, and notifications.
-- Disable Hyprland layer animations for Noctalia to avoid interference with Noctalia's animations.
hl.layer_rule({
    name  = "noctalia",
    match = {
        namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
    },
    no_anim      = true,
    ignore_alpha = 0.5,
    blur         = true,
    blur_popups  = true,
})
