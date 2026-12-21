#!/usr/bin/env bash
set -euo pipefail

# Ghostty isn't in Fedora, so it comes from Terra. Terra is only enabled for
# this install, so it can't replace Fedora packages on later updates.
terra="https://repos.fyralabs.com/terra$(rpm -E %fedora)"
dnf5 -y install \
    --repofrompath="terra,$terra" \
    --setopt=terra.gpgcheck=1 \
    --setopt=terra.gpgkey="$terra/key.asc" \
    ghostty

test -x /usr/bin/mango
test -x /usr/bin/ghostty
systemctl set-default graphical.target
