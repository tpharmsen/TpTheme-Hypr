
-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function () 
   hl.exec_cmd("nm-applet --indicator")
   hl.exec_cmd("hyprpm reload") -- -n")
   hl.exec_cmd("waybar")
   hl.exec_cmd("hyprpaper")
   hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")
   hl.exec_cmd("mpvpaper -p -o 'no-audio loop hwdec=auto' '*' ~/Videos/Tahoe-Day.mov")
   hl.exec_cmd("tp-theme-hypr --widget clock --position 1200,200 --size 400x400")
   hl.exec_cmd("tp-theme-hypr --widget system --position 960,400 --size 230x200")
   hl.exec_cmd("tp-theme-hypr --widget quote --position 1100,610 --size 400x60")
end)
