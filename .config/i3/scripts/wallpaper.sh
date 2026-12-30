#!/bin/sh
# Wallpaper and lock screen: ~/.config/wallpaper (any image) if you add one,
# otherwise Kali's default
img="$HOME/.config/wallpaper"
[ -e "$img" ] || img=/usr/share/backgrounds/kali-sticker/kali-red-sticker-empty-16x9.png
[ -e "$img" ] || exit 0
feh --no-fehbg --bg-fill "$img"
# betterlockscreen needs its cache rebuilt when the image changes
stamp="${XDG_CACHE_HOME:-$HOME/.cache}/betterlockscreen-source"
if [ "$(cat "$stamp" 2>/dev/null)" != "$(readlink -f "$img")" ]; then
  betterlockscreen --update "$img" >/dev/null 2>&1 && readlink -f "$img" >"$stamp"
fi
