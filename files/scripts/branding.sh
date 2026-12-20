#!/usr/bin/env bash
# Show the Murdock logo in the app launcher, About this System and the default wallpaper.
set -euo pipefail

icons=/usr/share/icons/hicolor/scalable

# About this System (and other tools) show the icon named by LOGO in os-release.
sed -i 's/^LOGO=.*/LOGO=murdock-logo/' /usr/lib/os-release
grep -qx 'LOGO=murdock-logo' /usr/lib/os-release

# Fedora's KDE settings pin About this System to a generic logo; drop that so it uses LOGO.
rm /etc/xdg/kcm-about-distrorc

# The app launcher uses the "start-here" icon.
ln -sf murdock-logo.svg "$icons/apps/start-here.svg"
ln -sf ../apps/murdock-logo.svg "$icons/places/start-here.svg"

# Desktop, lock screen and login screen all default to /usr/share/wallpapers/Fedora.
test -L /usr/share/wallpapers/Fedora   # stop the build if Fedora ever renames it
ln -sfn Murdock /usr/share/wallpapers/Fedora

gtk-update-icon-cache -f /usr/share/icons/hicolor
