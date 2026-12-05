-- HyprGlass
-- https://github.com/hyprnux/hyprglass

if hl.plugin.hyprglass then
    local hg = hl.plugin.hyprglass

    hg.config({
        default_theme = "dark",
        default_preset = "ios",
        layers = { enabled = true },
    })
    
    hg.preset("ios", {
	inherits = "pomme",
	blur_strength = 1.0,
	blur_iterations = 3,
	noise_strength = 0.0,

	edge_thickness_px = 20,
	edge_height = 40,
	refraction_strength = 0.9,
	fresnel_reflection = 0.45,
	lens_distortion = 0,
	chromatic_aberration = 0.2,

	specular_strength = 2, -- 0.7
	specular_angle = 0, -- 0
	fresnel_strength = 0.5, -- 0.06
	bevel_strength = 0.3, -- 0.85
	bevel_shadow = 0.3,
	bevel_size = 8, -- 1.2
	bevel_tint = 0,
	bevel_color = 0xffffff00,
	bevel_angle = 315, -- 315

	saturation = 1.35,
	vibrancy = 0.3,
	vibrancy_darkness = 0.5,
	
	xray = false,
	-- frost = 1,
	-- frost_blur = 10.0,
	dark = { brightness = 1.12, contrast = 0.95, tint_color = 0x1418201f, adaptive_dim = 0.15 },
	light = { brightness = 1.1, contrast = 0.97, tint_color = 0xffffff40, adaptive_boost = 0.1 },
    })
    hg.preset("for-waybar", {
        inherits = "ios",
--        blur_strength = 0.3,
        edge_thickness_px = 20,
	edge_height = 40,
    })

    -- Layer surfaces: each call whitelists the namespace and configures it
    hg.layer("swaync-notification-window", {
	mask_mode = "contour",
	mask_threshold = 0.3,
	mask_feather = 0.1,
    })
    hg.layer("swaync-control-center", {
    	mask_mode = "contour", 
	mask_threshold = 0.3, 
	mask_feather = 0.1,
    })
    hg.layer("firefox", {
    	mask_mode = "contour"
    })
    hg.layer("waybar", {
	-- preset = "for-waybar",
   	mask_mode = "alpha",
	mask_threshold = 0.05,
	mask_feather = 0.15,
	shape = {inset = 0, radius = 20},
    })
    hg.layer("rofi", {
	-- preset = "for-waybar",
    	mask_mode = "contour",
	mask_threshold = 0.3,
	mask_feather = 0.1,
	-- shape = {inset = 50, radius = 20},
    })
    hg.layer("powermenu", {
        mask_mode = "contour",
        mask_threshold = 0.3,
        mask_feather = 0.1,
    })
    hg.layer("monitormenu", {
        mask_mode = "contour",
        mask_threshold = 0.3,
        mask_feather = 0.1,
    })
    hg.layer("tp-theme-hypr", {
   	mask_mode = "alpha",
	mask_threshold = 0.05,
	mask_feather = 0.15,
	shape = {inset = 0, radius = 20},
    })

end
