#!/usr/bin/env bash
# Rofi power menu, matching the glass launcher
# Install to: ~/.config/rofi/powermenu.sh  (then: chmod +x)

theme="$HOME/.config/rofi/config.rasi"

# Icons are Nerd Font (Material Design) codepoints
lock=$'\U000f033e\nLock'
logout=$'\U000f0343\nLogout'
suspend=$'\U000f0904\nSleep'
reboot=$'\U000f0709\nReboot'
shutdown=$'\U000f0425\nShutdown'

# Horizontal row of five rounded glass buttons, no search bar
override='
window    { width: 640px; }
mainbox   { children: [ listview ]; }
listview  { columns: 5; lines: 1; spacing: 10px; padding: 0px; fixed-height: false;
            background-color: transparent; border: 0px; }
element   { orientation: vertical; padding: 22px 0px; border: 1px; border-color: #ffffff20;
            border-radius: 12px; background-color: @glass; }
element selected.normal { background-color: @accent; text-color: @on-accent; }
element-text { horizontal-align: 0.5; font: "JetBrainsMono Nerd Font 13"; }
'

chosen=$(printf '%s|%s|%s|%s|%s' "$lock" "$logout" "$suspend" "$reboot" "$shutdown" |
    rofi -dmenu -sep '|' -eh 2 -no-custom -i -p "Power" \
         -theme "$theme" -theme-str "$override")

case "$chosen" in
    *Lock)     hyprlock ;;
    *Logout)   hyprctl dispatch exit ;;
    *Sleep)    systemctl suspend ;;
    *Reboot)   systemctl reboot ;;
    *Shutdown) systemctl poweroff ;;
esac
