# SDDM Astronaut (Catppuccin Macchiato Blue)

System-level configuration for SDDM using `sddm-astronaut-theme` styled with the
Catppuccin Macchiato palette and Blue (`#8aadf4`) accent, plus a boot-time
wallpaper rotator service.

Because GNU Stow only manages `$HOME`, use `install.sh` to deploy these files to
`/etc` and `/usr`.

## Files

| Path | Destination |
| --- | --- |
| `etc/sddm.conf.d/10-theme.conf` | `/etc/sddm.conf.d/10-theme.conf` |
| `theme/catppuccin_macchiato.conf` | `/usr/share/sddm/themes/sddm-astronaut-theme/Themes/catppuccin_macchiato.conf` |
| `scripts/sddm-wallpaper-rotate.sh` | `/usr/local/bin/sddm-wallpaper-rotate` |
| `systemd/sddm-wallpaper-rotate.service` | `/etc/systemd/system/sddm-wallpaper-rotate.service` |

## Prerequisites

Install the packages first:

```bash
yay -S --needed sddm-astronaut-theme hyprlock hypridle feh swaybg xorg-xsetroot
sudo pacman -Rdd i3lock && yay -S --needed i3lock-color
```

`sddm-astronaut-theme` pulls in `qt6-5compat`, `qt6-declarative`,
`qt6-multimedia-ffmpeg`, `qt6-svg`, and `qt6-virtualkeyboard`.

## Install

```bash
sudo ./sddm/install.sh
```

The script is idempotent: re-run it after editing any file in `sddm/`. It copies
the theme config, updates `metadata.desktop` to point at
`Themes/catppuccin_macchiato.conf`, installs the wallpaper rotator and systemd
unit, enables the service, and runs it once immediately.

## Stow & Hyprland wiring

Stow the user-level configs from `~/.dotfiles`:

```bash
stow i3 hypr
```

`~/.config/hypr/hyprland.conf` is not tracked in this repo; add these lines if
using Hyprland:

```ini
exec-once = hypridle
exec-once = ~/.config/hypr/wallpaper.sh
bind = $mainMod CTRL, L, exec, loginctl lock-session

misc {
    force_default_wallpaper = 0
    disable_hyprland_logo = true
}
```

## Wallpaper rotation

On every boot (before `sddm.service`), `sddm-wallpaper-rotate.service` picks a
random `.jpg`, `.jpeg`, `.png`, or `.webp` from `SDDM_WALLPAPER_DIR` (seeded by
`install.sh` into `/etc/default/sddm-wallpaper-rotate` as
`$SUDO_USER`'s `~/Pictures/wallpapers`) and copies it with mode `0644` into the
SDDM theme's `Backgrounds/` directory so the `sddm` user can read it without
accessing `$HOME`.

If the directory does not exist or has no images, the script falls back to the
theme's built-in background and exits `0` so login is never blocked.

To use a different wallpaper directory, create `/etc/default/sddm-wallpaper-rotate`:

```bash
SDDM_WALLPAPER_DIR=/path/to/wallpapers
```

To rotate immediately:

```bash
sudo systemctl start sddm-wallpaper-rotate.service
```

## Preview without logging out

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-astronaut-theme
```

## Verify systemd unit

```bash
systemd-analyze verify /etc/systemd/system/sddm-wallpaper-rotate.service
systemctl is-enabled sddm-wallpaper-rotate.service
```

## Rollback

```bash
sudo systemctl disable --now sddm-wallpaper-rotate.service
sudo rm -f /etc/systemd/system/sddm-wallpaper-rotate.service \
           /etc/default/sddm-wallpaper-rotate \
           /usr/local/bin/sddm-wallpaper-rotate \
           /etc/sddm.conf.d/10-theme.conf \
           /usr/share/sddm/themes/sddm-astronaut-theme/Themes/catppuccin_macchiato.conf \
           /usr/share/sddm/themes/sddm-astronaut-theme/Backgrounds/current.*
sudo sed -i 's|^ConfigFile=.*|ConfigFile=Themes/astronaut.conf|' \
     /usr/share/sddm/themes/sddm-astronaut-theme/metadata.desktop
sudo systemctl daemon-reload
```
