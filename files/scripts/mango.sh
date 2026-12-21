#!/usr/bin/env bash
set -euo pipefail

# Ghostty and Quickshell aren't in Fedora, so they come from Terra. Terra is
# only enabled for this install, so it can't replace Fedora packages later.
terra="https://repos.fyralabs.com/terra$(rpm -E %fedora)"
dnf5 -y install \
    --repofrompath="terra,$terra" \
    --setopt=terra.gpgcheck=1 \
    --setopt=terra.gpgkey="$terra/key.asc" \
    ghostty quickshell

test -x /usr/bin/mango
test -x /usr/bin/mmsg
test -x /usr/bin/ghostty
test -x /usr/bin/qs

# Mango falls back to /etc/mango/config.conf when ~/.config/mango has none.
install -m 0644 /usr/share/murdock/mango/config.conf /etc/mango/config.conf
mango -c /etc/mango/config.conf -p
