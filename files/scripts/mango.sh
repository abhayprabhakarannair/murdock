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

rpm -ql mango quickshell | grep -E '/bin/|^/etc/' || true
for bin in mango mmsg ghostty qs; do
    command -v "$bin" || { echo "missing: $bin" >&2; exit 1; }
done

# Mango falls back to /etc/mango/config.conf when ~/.config/mango has none.
install -Dm 0644 /usr/share/murdock/mango/config.conf /etc/mango/config.conf
mango -c /etc/mango/config.conf -p || { echo 'mango config check failed' >&2; exit 1; }
