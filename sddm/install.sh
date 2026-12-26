#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="/usr/share/sddm/themes/sddm-astronaut-theme"
METADATA="${THEME_DIR}/metadata.desktop"

if [[ "${EUID}" -ne 0 ]]; then
    echo "Error: run as root (sudo ./sddm/install.sh)" >&2
    exit 1
fi

if [[ ! -d "$THEME_DIR" ]]; then
    echo "Error: ${THEME_DIR} not found." >&2
    echo "Install it first: yay -S --needed sddm-astronaut-theme" >&2
    exit 1
fi

install -d -m 0755 /etc/sddm.conf.d
install -m 0644 "${SCRIPT_DIR}/etc/sddm.conf.d/10-theme.conf" /etc/sddm.conf.d/10-theme.conf

install -d -m 0755 "${THEME_DIR}/Themes"
install -m 0644 "${SCRIPT_DIR}/theme/catppuccin_macchiato.conf" "${THEME_DIR}/Themes/catppuccin_macchiato.conf"

if [[ -f "$METADATA" ]]; then
    if grep -q '^ConfigFile=' "$METADATA"; then
        sed -i 's|^ConfigFile=.*|ConfigFile=Themes/catppuccin_macchiato.conf|' "$METADATA"
    else
        printf '\nConfigFile=Themes/catppuccin_macchiato.conf\n' >> "$METADATA"
    fi
else
    echo "Warning: ${METADATA} not found; could not set ConfigFile." >&2
fi

install -m 0755 "${SCRIPT_DIR}/scripts/sddm-wallpaper-rotate.sh" /usr/local/bin/sddm-wallpaper-rotate
install -m 0644 "${SCRIPT_DIR}/systemd/sddm-wallpaper-rotate.service" /etc/systemd/system/sddm-wallpaper-rotate.service

if [[ ! -f /etc/default/sddm-wallpaper-rotate && -n "${SUDO_USER:-}" ]]; then
    sudo_home="$(getent passwd "$SUDO_USER" | cut -d: -f6 || true)"
    if [[ -n "$sudo_home" ]]; then
        printf 'SDDM_WALLPAPER_DIR="%s/Pictures/wallpapers"\n' "$sudo_home" > /etc/default/sddm-wallpaper-rotate
        chmod 0644 /etc/default/sddm-wallpaper-rotate
    fi
fi

systemctl daemon-reload
systemctl enable sddm-wallpaper-rotate.service
systemctl start sddm-wallpaper-rotate.service

echo "Installed SDDM Astronaut (Catppuccin Macchiato Blue) and wallpaper rotator."
