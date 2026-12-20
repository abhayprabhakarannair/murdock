#!/usr/bin/env bash
# Accept a fingerprint for sudo and admin prompts. The lock screen already
# does; the login screen stays password-only so KWallet still unlocks.
set -euo pipefail

rpm -q fprintd fprintd-pam
authselect enable-feature with-fingerprint
