-- Pull in the wezterm API
local wezterm = require("wezterm")

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices
-- changing the color scheme:
config.color_scheme = "catppuccin-mocha"

-- font
config.front_end = "OpenGL"
config.font = wezterm.font("GeistMono Nerd Font", { weight = "DemiBold" })
config.font_size = 13

-- keybindings
config.enable_kitty_keyboard = true
config.enable_csi_u_key_encoding = false

config.freetype_load_flags = "NO_HINTING"

-- window padding
config.window_padding = {
	left = "1cell",
	right = "1cell",
	top = "0.3cell",
	bottom = "0",
}
-- show character under cursor
config.force_reverse_video_cursor = true

-- background opacity
config.window_background_opacity = 0.915

-- hide mac toolbar
config.window_decorations = "RESIZE"

-- hide tabs
config.hide_tab_bar_if_only_one_tab = true

-- and finally, return the configuration to wezterm
return config
