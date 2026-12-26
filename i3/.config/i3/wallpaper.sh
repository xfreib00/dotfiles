#!/usr/bin/env bash
set -euo pipefail

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
FALLBACK_COLOR="#24273a"

chosen=""
if [[ -d "$WALLPAPER_DIR" ]]; then
    chosen="$(find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        | shuf -n 1 || true)"
fi

if [[ -n "$chosen" ]] && command -v feh >/dev/null 2>&1; then
    exec feh --bg-fill --no-fehbg "$chosen"
elif command -v xsetroot >/dev/null 2>&1; then
    exec xsetroot -solid "$FALLBACK_COLOR"
fi
