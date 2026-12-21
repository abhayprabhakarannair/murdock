#!/usr/bin/env bash
set -euo pipefail

# MangoWC and its scenefx/wlroots builds come from Terra. Terra is only enabled
# for this install, so it can't replace Fedora packages on later updates.
terra='https://repos.fyralabs.com/terra$releasever'
dnf5 -y install \
    --repofrompath="terra,$terra" \
    --setopt=terra.gpgcheck=1 \
    --setopt=terra.gpgkey="$terra/key.asc" \
    /usr/bin/mango

test -x /usr/bin/mango
systemctl set-default graphical.target
