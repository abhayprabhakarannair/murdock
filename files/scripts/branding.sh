#!/usr/bin/env bash
set -euo pipefail

url=https://github.com/abhayprabhakarannair/murdock
sed -i -E \
    -e 's/^NAME=.*/NAME="Murdock"/' \
    -e 's/^PRETTY_NAME=.*\((.*)\)"$/PRETTY_NAME="Murdock (\1)"/' \
    -e 's/^ANSI_COLOR=.*/ANSI_COLOR="0;38;2;227;51;70"/' \
    -e 's/^LOGO=.*/LOGO=murdock-logo/' \
    -e 's/^DEFAULT_HOSTNAME=.*/DEFAULT_HOSTNAME=daredevil/' \
    -e "s|^(HOME\|DOCUMENTATION\|SUPPORT\|BUG_REPORT)_URL=.*|\\1_URL=\"$url\"|" \
    /usr/lib/os-release
grep -q '^PRETTY_NAME="Murdock (' /usr/lib/os-release
