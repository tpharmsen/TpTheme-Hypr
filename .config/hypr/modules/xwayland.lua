-- ~/.config/hypr/xwayland.lua
hl.config({
  xwayland = {
    force_zero_scaling = true,
  },
})

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- hl.env("GDK_SCALE", "2")
-- hl.env("QT_SCALE_FACTOR", "2")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- hl.on("hyprland.start", function()
--   hl.exec_cmd("echo 'Xft.dpi: 192' | xrdb -merge")
-- end)
