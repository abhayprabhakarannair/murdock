#!/usr/bin/env bash
set -euo pipefail

icons=/usr/share/icons/hicolor/scalable

sed -i 's/^LOGO=.*/LOGO=murdock-logo/' /usr/lib/os-release
grep -qx 'LOGO=murdock-logo' /usr/lib/os-release

rm /etc/xdg/kcm-about-distrorc # pins About this System to the generic logo

ln -sf murdock-logo.svg "$icons/apps/start-here.svg"
ln -sf ../apps/murdock-logo.svg "$icons/places/start-here.svg"

test -L /usr/share/wallpapers/Fedora
ln -sfn Murdock /usr/share/wallpapers/Fedora

gtk-update-icon-cache -f /usr/share/icons/hicolor
