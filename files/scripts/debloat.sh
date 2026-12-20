#!/usr/bin/env bash
set -euo pipefail

unused=(
    akonadi-server akonadi-server-mysql
    mariadb-server
    plasma-welcome
    krdp krfb
)

# akonadi's %postun fails inside a container build
dnf5 -y remove --setopt=tsflags=noscripts "${unused[@]}"

rpm -q plasma-desktop dolphin konsole plasma-browser-integration xdg-native-messaging-proxy
