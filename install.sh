#!/usr/bin/env bash
# Install the Quickshell greeter into /etc/greetd and point greetd at it.
# Usage: sudo ./install.sh
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "請用 sudo 執行" >&2; exit 1; }
pacman -Q greetd >/dev/null 2>&1 || { echo "請先安裝 greetd：pacman -S greetd" >&2; exit 1; }

src=$(cd "$(dirname "$0")" && pwd)
user=${SUDO_USER:?必須透過 sudo 執行}
home=$(getent passwd "$user" | cut -d: -f6)
dest=/etc/greetd/greeter

install -d "$dest"
install -m 644 "$src"/*.qml "$dest"/

# Copy the current Caelestia colour scheme and wallpaper (the greeter user can't read $home).
state="$home/.local/state/caelestia"
[[ -f $state/scheme.json ]] && install -m 644 "$state/scheme.json" "$dest/scheme.json"

wallpaper=""
if [[ -e $state/wallpaper/current ]]; then
    wp=$(readlink -f "$state/wallpaper/current")
    wallpaper="wallpaper.${wp##*.}"
    rm -f "$dest"/wallpaper.*
    install -m 644 "$wp" "$dest/$wallpaper"
fi

# Avatar from ~/.face, if any.
face=""
rm -f "$dest/face.png"
if [[ -f $home/.face ]]; then
    face="face.png"
    install -m 644 "$home/.face" "$dest/$face"
fi

cat > "$dest/config.json" <<JSON
{
    "defaultUser": "$user",
    "wallpaper": "$wallpaper",
    "face": "$face",
    "sessions": [
        { "name": "Hyprland", "command": ["start-hyprland"] }
    ]
}
JSON

install -m 644 "$src/greeter.lua" /etc/greetd/greeter.lua

[[ -f /etc/greetd/config.toml && ! -f /etc/greetd/config.toml.orig ]] && cp /etc/greetd/config.toml /etc/greetd/config.toml.orig
cat > /etc/greetd/config.toml <<TOML
[terminal]
vt = 1

[default_session]
command = "start-hyprland -- -c /etc/greetd/greeter.lua"
user = "greeter"
TOML

systemctl enable greetd
echo "完成。重開機後會進入 greeter。"
