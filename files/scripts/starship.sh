#!/usr/bin/env bash
# Install the latest Starship release. Fedora doesn't package it.
set -euo pipefail

file=starship-x86_64-unknown-linux-gnu.tar.gz
cd "$(mktemp -d)"
curl -fsSL --remote-name-all "https://github.com/starship/starship/releases/latest/download/$file"{,.sha256}
echo "$(cat "$file.sha256")  $file" | sha256sum -c
tar -xzf "$file" -C /usr/bin starship
