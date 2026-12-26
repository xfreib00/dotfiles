#!/usr/bin/env bash
set -euo pipefail

# Guard against launching duplicate lock instances.
if pgrep -x i3lock >/dev/null; then
    exit 0
fi

# Catppuccin Macchiato (Blue accent #8aadf4)
BASE="24273acc"
SURFACE0="363a4fff"
TEXT="cad3f5ff"
SUBTEXT0="a5adcbff"
BLUE="8aadf4ff"
GREEN="a6da95ff"
RED="ed8796ff"
TRANSPARENT="00000000"

FONT="Adwaita Sans"

exec i3lock \
    --blur=8 \
    --clock \
    --indicator \
    --time-str="%H:%M" \
    --date-str="%A, %d %B" \
    --time-font="$FONT" \
    --date-font="$FONT" \
    --layout-font="$FONT" \
    --verif-font="$FONT" \
    --wrong-font="$FONT" \
    --time-size=48 \
    --date-size=16 \
    --radius=120 \
    --ring-width=8 \
    --inside-color="$BASE" \
    --ring-color="$SURFACE0" \
    --line-uses-inside \
    --keyhl-color="$BLUE" \
    --bshl-color="$RED" \
    --separator-color="$TRANSPARENT" \
    --insidever-color="$BASE" \
    --ringver-color="$GREEN" \
    --insidewrong-color="$BASE" \
    --ringwrong-color="$RED" \
    --time-color="$TEXT" \
    --date-color="$SUBTEXT0" \
    --verif-color="$GREEN" \
    --wrong-color="$RED" \
    --greeter-color="$TEXT" \
    --verif-text="" \
    --wrong-text="Wrong" \
    --noinput-text="" \
    --lock-text="" \
    --lockfailed-text="Lock failed" \
    --pass-media-keys \
    --pass-screen-keys \
    --pass-volume-keys \
    "$@"
