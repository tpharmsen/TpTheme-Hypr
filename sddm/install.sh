#!/usr/bin/env bash
# Installs the Neutral Glass SDDM theme.
# Usage: ./install.sh /path/to/your/wallpaper.png
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 /path/to/wallpaper.(png|jpg)"
    exit 1
fi

WALLPAPER="${1/#\~/$HOME}"
if [[ ! -f "$WALLPAPER" ]]; then
    echo "Wallpaper not found: $WALLPAPER"
    exit 1
fi

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="/usr/share/sddm/themes/TpTheme-Hypr"
EXT="${WALLPAPER##*.}"
BG="background.${EXT,,}"

echo "Installing theme to $DEST ..."
sudo rm -rf "$DEST"
sudo mkdir -p "$DEST"
sudo cp "$SRC_DIR/metadata.desktop" "$SRC_DIR/theme.conf" "$SRC_DIR/Main.qml" "$DEST/"

# SDDM cannot read your home folder, so the wallpaper is copied into the theme (unmodified, no blur)
sudo cp "$WALLPAPER" "$DEST/$BG"
sudo sed -i "s|^background=.*|background=$BG|" "$DEST/theme.conf"

echo "Enabling theme ..."
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=TpTheme-Hypr\n' | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null

echo
echo "Done. Preview with:"
echo "  sddm-greeter-qt6 --test-mode --theme $DEST"
