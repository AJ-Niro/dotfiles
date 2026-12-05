-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Dim the desktop behind rofi so it reads as a floating window
hl.layer_rule({
	name = "rofi-floating",
	match = { namespace = "^rofi$" },
	dim_around = true,
})

-- Hyprland-run windowrule
hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },

	move = "20 monitor_h-120",
	float = true,
})

-- Floating window
hl.window_rule({
	name = "pip-floating-corner",
	match = {
		-- Matches browser PiP windows such as "Picture-in-Picture" or "Picture in picture"
		title = "^(?i)picture.?in.?picture$",
	},
	float = true,
	pin = true,
	size = { "480", "270" },
	move = { "monitor_w-window_w-20", "monitor_h-window_h-20" },
	focus_on_activate = false,
	no_follow_mouse = true,
	no_initial_focus = true,
	suppress_event = "maximize fullscreen",
})

-- -- Flameshot: overlay must cover the screen without animation or tiling
-- hl.window_rule({
-- 	name = "flameshot-overlay",
-- 	match = { class = "flameshot" },
--
-- 	float = true,
-- 	move = "0 0",
-- 	pin = true,
-- 	no_anim = true,
-- })
