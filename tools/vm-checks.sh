#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2329 # checks are eval'd strings; root is used inside them
# Runs inside a booted murdock VM (tools/vm test pipes it over ssh). Add a line per thing that
# must work. check = must pass, warn = reported but doesn't fail the test.
set -uo pipefail

failed=0
check() { if eval "$2" >/dev/null 2>&1; then echo "  ok    $1"; else echo "  FAIL  $1"; failed=1; fi; }
warn() { if eval "$2" >/dev/null 2>&1; then echo "  ok    $1"; else echo "  warn  $1"; fi; }
root() { echo "${VM_PASSWORD:-murdock}" | sudo -S -p '' "$@"; }

echo "Waiting for boot to finish (up to ${VM_SETTLE_TIMEOUT:-900}s)"
state=$(timeout "${VM_SETTLE_TIMEOUT:-900}" systemctl is-system-running --wait 2>/dev/null)
echo "  system state: ${state:-still starting}"
[[ -n $state ]] || systemctl list-jobs --no-legend 2>/dev/null | head -n 20

# Units that fail in any VM and work on hardware (mcelog: KVM's CPU has no machine-check support).
vm_only=" ${VM_ONLY_UNITS:-mcelog.service} "
failed_units=()
for unit in $(systemctl --failed --no-legend --plain | awk '{print $1}'); do
    if [[ $vm_only == *" $unit "* ]]; then
        echo "  failed, but only in a VM: $unit"
    else
        echo "  failed: $unit"
        failed_units+=("$unit")
    fi
done

echo "Checks"
check "boot finished with no failed units"     '[[ -n $state && ${#failed_units[@]} -eq 0 ]]'
check "booted from a bootc image"              'root bootc status --format json | grep -q "\"booted\""'
check "os-release says Murdock"                'grep -q "^NAME=\"Murdock\"" /usr/lib/os-release'
check "graphical target reached"               'systemctl is-active graphical.target'
check "display manager running"                'systemctl is-active display-manager.service'
check "packages from the recipe"               'rpm -q tailscale syncthing fastfetch mise xdg-native-messaging-proxy'
check "debloated packages gone"                '! rpm -q plasma-welcome && ! rpm -q krdp && ! rpm -q krfb'
check "tailscaled enabled and running"         'systemctl is-active tailscaled.service'
check "syncthing enabled for users"            'systemctl --global is-enabled syncthing.service'
check "starship installed"                     'starship --version'
check "fingerprint login enabled"              'authselect current | grep -q with-fingerprint'
check "Murdock wallpaper and logo"             'test -f /usr/share/wallpapers/Murdock/metadata.json && test -f /usr/share/icons/hicolor/scalable/apps/murdock-logo.svg'
check "image signature policy in place"        'grep -q abhayprabhakarannair/murdock /etc/containers/policy.json'
warn  "Firefox flatpak installed (needs network)" 'flatpak list --system --app --columns=application | grep -qx org.mozilla.firefox'

echo
uname -r
grep '^PRETTY_NAME=' /usr/lib/os-release
exit "$failed"
