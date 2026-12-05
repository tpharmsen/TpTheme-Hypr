-- HyprGlass
-- https://github.com/hyprnux/hyprglass

if hl.plugin.hyprglass then
    local hg = hl.plugin.hyprglass

    hg.config({
        default_theme = "dark",
        default_preset = "pomme",
        layers = { enabled = true },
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
        mask_mode = "contour",
    })
    hg.layer("waybar", {
        mask_mode = "alpha",
        mask_threshold = 0.05,
        mask_feather = 0.15,
        shape = { inset = 0, radius = 20 },
    })
    hg.layer("rofi", {
        mask_mode = "contour",
        mask_threshold = 0.3,
        mask_feather = 0.1,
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
        shape = { inset = 0, radius = 20 },
    })

end
