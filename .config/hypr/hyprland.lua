local config = require("config")
local apps = config.apps
local layouts = config.layouts
local workspaces = config.workspaces

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "1.25",
})

-- XWayland apps can't do fractional scaling, so Hyprland upscales them and they look pixelated.
-- Render them at native resolution instead; set the size inside each app (or via GDK_SCALE / QT_SCALE_FACTOR).
hl.config({
	xwayland = {
		force_zero_scaling = true,
	},
})

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
	hl.exec_cmd(apps.wallpaper)
	hl.exec_cmd(apps.quickshell)
	hl.exec_cmd(apps.notification_center)
	hl.exec_cmd(apps.clip_persist)
	hl.exec_cmd(apps.polkit_agent)
	hl.dispatch(hl.dsp.focus({ workspace = workspaces.default }))
	hl.exec_cmd(apps.terminal)
	--   hl.exec_cmd("nm-applet")
	--   hl.exec_cmd("waybar & hyprpaper & firefox")
	-- hl.exec_cmd("waybar & hyprpaper")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_SIZE", "20")
hl.env("GDK_SCALE", "1") -- GTK X11 apps render at 1x (sharp)
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1") -- Qt X11 apps auto-scale from panel DPI
hl.env("QT_QPA_PLATFORMTHEME", "xdgdesktopportal")

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-----------------------
---- LOOK AND FEEL ----
-----------------------

require("animation")

-----------------------
------- LAYOUTS -------
-----------------------

hl.config({
	general = {
		layout = layouts.order[1],
	},
})

-- Load layout configuration
for _, name in ipairs(layouts.order) do
	if next(layouts[name]) ~= nil then -- only call if there's something to set
		hl.config({ [name] = layouts[name] })
	end
end

----------------
----  MISC  ----
----------------

hl.config({
	misc = {
		force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
		disable_hyprland_logo = true, -- If true disables the random hyprland logo / anime girl background. :(
	},
	xwayland = {
		force_zero_scaling = true, -- Don't up-scale XWayland buffers; keep X11 apps crisp (see ENV section)
	},
})

---------------
---- INPUT ----
---------------

require("input")

---------------------
---- KEYBINDINGS ----
---------------------

require("keybinding")

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

require("windows")
