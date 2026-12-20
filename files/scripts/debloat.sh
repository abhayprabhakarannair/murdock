#!/usr/bin/env bash
# Light debloat: removes only these, and only if the base image has them.
set -oue pipefail

PATTERN='(kf6-)?akonadi-server(-mysql)?|mariadb-server|plasma-welcome(-fedora)?|krdp|krfb'
MUST_KEEP=(kwin plasma-desktop plasma-workspace plasma-login-manager kf6-krunner kde-connect dolphin konsole firefox)

before=$(rpm -qa --qf '%{NAME}\n' | sort)
mapfile -t targets < <(grep -xE "$PATTERN" <<<"$before" || true)
echo "Removing: ${targets[*]:-nothing}"
if ((${#targets[@]})); then
    dnf5 -y remove "${targets[@]}"
fi

after=$(rpm -qa --qf '%{NAME}\n' | sort)
echo "Every package that went (targets plus anything that needed them):"
comm -23 <(echo "$before") <(echo "$after")

# Stop the build if anything you rely on is missing.
rpm -q "${MUST_KEEP[@]}"
