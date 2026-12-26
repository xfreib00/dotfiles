#!/usr/bin/env bash
set -euo pipefail

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
FALLBACK_COLOR="#24273a"

pkill -x swaybg >/dev/null 2>&1 || true

chosen=""
if [[ -d "$WALLPAPER_DIR" ]]; then
    chosen="$(find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        | shuf -n 1 || true)"
fi

if command -v swaybg >/dev/null 2>&1; then
    if [[ -n "$chosen" ]]; then
        exec swaybg -i "$chosen" -m fill
    else
        exec swaybg -c "$FALLBACK_COLOR"
    fi
fi
