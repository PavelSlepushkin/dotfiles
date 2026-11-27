-- Hyprland Lua Configuration
-- Converted from legacy hyprland.conf to Hyprland's native Lua format

------------------
---- MONITORS ----
------------------
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
	output = "HDMI-A-2",
	mode = "2560x1440@59.95",
	position = "0x0",
	scale = 1,
})
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})

-------------------
---- AUTOSTART ----
-------------------
-- Ghostty in the background (no window) so its global SUPER+` quick terminal works
-- (keybind lives in ~/.config/ghostty/config; needs Hyprland >= 0.56 / vicinae-hotkey-v1).
hl.on("hyprland.start", function()
	hl.exec_cmd("ghostty --gtk-single-instance=true --initial-window=false --quit-after-last-window-closed=false")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
-- hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("AQ_NO_ATOMIC", "1")

---------------
---- INPUT ----
---------------
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input
hl.config({
	input = {
		kb_layout = "pl,ru",
		kb_variant = "",
		kb_model = "",
		kb_options = "grp:caps_toggle",
		kb_rules = "",

		follow_mouse = 1,

		touchpad = {
			natural_scroll = false,
		},

		sensitivity = 0, -- -1.0 to 1.0, 0 means no modification.
	},
	cursor = {
		inactive_timeout = 3,
		no_hardware_cursors = true,
	},
})

-- Per-device config
hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
	general = {
		border_size = 3,
		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},
		layout = "dwindle",
		allow_tearing = false,
	},

	group = {
		groupbar = {
			col = {
				active = "rgba(2B303BFF)",
				inactive = "rgba(2B303B80)",
			},
		},
	},

	dwindle = {
		preserve_split = true,
	},

	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = false,
		disable_splash_rendering = true,
		background_color = 0x22262e,
	},
})

--------------------
---- ANIMATIONS ----
--------------------
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default" })

----------------------
---- WINDOW RULES ----
----------------------
-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "fullscreen-border-color",
	match = { fullscreen = true },
	border_color = "rgb(FFA500) rgb(880808)",
})

-- For easy fullscreen switching in mpv (prevents display mode / content type switching)
hl.window_rule({
	name = "mpv-content-none",
	match = { class = "^(mpv)$" },
	content = "none",
})

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"
local terminal = "alacritty"
local fileManager = "thunar"
local menu = "rofi -show drun"

-- User applications
hl.bind(
	mainMod .. " + RETURN",
	hl.dsp.exec_cmd(terminal .. " > /tmp/alacritty.log 2>&1"),
	{ description = "Terminal (Alacritty)" }
)
hl.bind(mainMod .. " + W", hl.dsp.window.close(), { description = "Close active window" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager), { description = "File manager (Thunar)" })
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu), { description = "Application launcher (Rofi)" })
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo(), { description = "Toggle pseudo-tiling" })
hl.bind(
	mainMod .. " + K",
	hl.dsp.exec_cmd("python3 " .. os.getenv("HOME") .. "/.config/hypr/scripts/show-keybinds.py --noctalia"),
	{ description = "Show keybindings cheatsheet" }
)

-- Vim HJKL focus movement
hl.bind("ALT + H", hl.dsp.focus({ direction = "left" }), { description = "Focus window left" })
hl.bind("ALT + L", hl.dsp.focus({ direction = "right" }), { description = "Focus window right" })
hl.bind("ALT + K", hl.dsp.focus({ direction = "up" }), { description = "Focus window up" })
hl.bind("ALT + J", hl.dsp.focus({ direction = "down" }), { description = "Focus window down" })

-- Workspaces 1-10 (switch workspace and move window to workspace)
for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }), { description = "Switch to workspace " .. i })
	hl.bind(
		"ALT + SHIFT + " .. key,
		hl.dsp.window.move({ workspace = i }),
		{ description = "Move window to workspace " .. i }
	)
end

-- Move windows with ALT + SHIFT + HJKL
hl.bind("ALT + SHIFT + H", hl.dsp.window.move({ direction = "left" }), { description = "Move window left" })
hl.bind("ALT + SHIFT + L", hl.dsp.window.move({ direction = "right" }), { description = "Move window right" })
hl.bind("ALT + SHIFT + K", hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
hl.bind("ALT + SHIFT + J", hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })

-- Special workspace (scratchpad)
hl.bind(
	mainMod .. " + SHIFT + S",
	hl.dsp.window.move({ workspace = "special:magic" }),
	{ description = "Move window to scratchpad" }
)

-- Fullscreen
hl.bind(
	mainMod .. " + M",
	hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),
	{ description = "Toggle fullscreen" }
)
hl.bind(
	"ALT + M",
	hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }),
	{ description = "Toggle fullscreen" }
)

-- Stacked groups
hl.bind("ALT + S", hl.dsp.group.toggle(), { description = "Toggle window group" })
hl.bind("ALT + bracketleft", hl.dsp.group.prev(), { description = "Previous grouped window" })
hl.bind("ALT + bracketright", hl.dsp.group.next(), { description = "Next grouped window" })

-- Mouse bindings
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Move window (drag)" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window (drag)" })
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace (wheel)" })
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace (wheel)" })

----------------------------------
---- NOCTALIA INTEGRATION --------
----------------------------------
-- Loads ~/.config/hypr/noctalia.lua
require("noctalia")

----------------------------------
---- CLIPBOARD INTEGRATION -------
----------------------------------
-- Loads ~/.config/hypr/clipboard.lua (universal Super+C / Super+V)
require("clipboard")
