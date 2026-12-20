#!/usr/bin/env bash
# Remove KDE extras I don't use.
set -euo pipefail

unused=(
    akonadi-server akonadi-server-mysql  # PIM database (KMail, Kontact)
    mariadb-server                       # only Akonadi needed it
    plasma-welcome                       # first-login tour
    krdp krfb                            # remote desktop servers
)

# Akonadi's uninstall scripts fail in a container build, so skip scripts.
dnf5 -y remove --skip-unavailable --setopt=tsflags=noscripts "${unused[@]}"

# Fail the build if the removal took anything essential with it.
rpm -q plasma-desktop dolphin konsole plasma-browser-integration xdg-native-messaging-proxy
