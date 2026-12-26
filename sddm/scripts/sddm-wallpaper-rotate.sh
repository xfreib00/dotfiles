#!/usr/bin/env bash
set -euo pipefail

# Optional override file (e.g., SDDM_WALLPAPER_DIR=/path/to/wallpapers)
if [[ -r /etc/default/sddm-wallpaper-rotate ]]; then
    # shellcheck disable=SC1091
    source /etc/default/sddm-wallpaper-rotate
fi

WALLPAPER_DIR="${SDDM_WALLPAPER_DIR:-}"
THEME_DIR="${SDDM_THEME_DIR:-/usr/share/sddm/themes/sddm-astronaut-theme}"
BG_DIR="${THEME_DIR}/Backgrounds"
THEME_CONF="${THEME_DIR}/Themes/catppuccin_macchiato.conf"

if [[ ! -d "$BG_DIR" ]]; then
    echo "sddm-wallpaper-rotate: missing $BG_DIR; skipping" >&2
    exit 0
fi

chosen=""
if [[ -n "$WALLPAPER_DIR" && -d "$WALLPAPER_DIR" ]]; then
    chosen="$(find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        | shuf -n 1 || true)"
fi

if [[ -z "$chosen" ]]; then
    if [[ -f "${BG_DIR}/astronaut.png" ]]; then
        chosen="${BG_DIR}/astronaut.png"
    else
        chosen="$(find "$BG_DIR" -maxdepth 1 -type f ! -name 'current.*' ! -name 'current' \
            \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
            | sort | head -n 1 || true)"
    fi
fi

if [[ -z "$chosen" ]]; then
    echo "sddm-wallpaper-rotate: no wallpaper found; leaving current unchanged" >&2
    exit 0
fi

ext="${chosen##*.}"
ext="${ext,,}"
target_name="current.${ext}"
target="${BG_DIR}/${target_name}"
tmp_target="$(mktemp "${BG_DIR}/.current.XXXXXX.${ext}")"
trap 'rm -f "$tmp_target"' EXIT

install -m 0644 "$chosen" "$tmp_target"
mv -f "$tmp_target" "$target"

# Remove stale current.* files with different extensions.
for old in "${BG_DIR}"/current.*; do
    [[ -e "$old" && "$old" != "$target" ]] && rm -f "$old"
done

# Point the theme config at the updated filename (extension preserved for Qt image loader).
if [[ -f "$THEME_CONF" ]]; then
    if grep -q '^Background=' "$THEME_CONF"; then
        sed -i "s|^Background=.*|Background=\"Backgrounds/${target_name}\"|" "$THEME_CONF"
    else
        printf '\nBackground="Backgrounds/%s"\n' "$target_name" >> "$THEME_CONF"
    fi
fi
