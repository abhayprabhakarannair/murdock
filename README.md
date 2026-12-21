# murdock &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/murdock/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/murdock/actions/workflows/build.yml)

Personal image for `daredevil`, built with [BlueBuild](https://blue-build.org) on Universal Blue's `base-main`. The desktop is [MangoWC](https://github.com/mangowm/mango), a dwl-based Wayland compositor, with nothing on top yet: no bar, launcher or notifications until a shell is picked.

- Login is `greetd` with `tuigreet` on tty1, which starts `mango`.
- MangoWC comes from Fedora's own repos. The Ghostty terminal comes from the [Terra](https://terra.fyralabs.com) repo, enabled only while the image builds, so Terra never updates Fedora packages.
- Installed alongside: `xdg-desktop-portal-wlr` (screen sharing), `nmtui` (Wi-Fi without a GUI).
- Universal Blue's base tools are still there: `ujust`, `distrobox`, `toolbox`, `tmux`, `fzf`, `htop`, `vim`, `wireguard-tools`, codecs and firmware.
- Your config goes in `~/.config/mango/config.conf`, startup programs in `~/.config/mango/autostart.sh`. Mango's stock terminal key opens `foot`, which isn't installed: bind it to `ghostty` in your config.

## Install

**Fresh install:** download `the-accident.iso` from the [installer release](https://github.com/abhayprabhakarannair/murdock/releases/tag/installer), write it to a USB stick (Fedora Media Writer) and boot it. It's Fedora's network installer with a kickstart: it asks for disk, user and timezone, downloads `murdock:latest` (needs internet), and switches to the signed image before the first boot. Rebuild it from Actions → iso → Run workflow; only needed when Fedora's version changes.

**From another Fedora Atomic system:**

```bash
sudo bootc switch ghcr.io/abhayprabhakarannair/murdock:latest
systemctl reboot
sudo bootc switch --enforce-container-sigpolicy ghcr.io/abhayprabhakarannair/murdock:latest
systemctl reboot
```

`latest` follows Universal Blue's current Fedora. Updates download in the background and apply on reboot; `sudo bootc rollback` goes back one.

## After installing

Once per install, since these live on the disk, not in the image:

| What | Command |
|---|---|
| Unlock the disk with the TPM, no password at boot | `ujust setup-luks-tpm-unlock` |
| Fingerprint for `sudo` and login | `fprintd-enroll` |
| Connect to Wi-Fi | `nmtui` |
| Join the tailnet | `sudo tailscale up` |
| Install your mise tools (from `~/.config/mise/config.toml`) | `mise install` |

## Branding

One logo, `murdock-logo` (a bull head, made with ChatGPT and refined by hand), shows up in:

- the boot screen, under your laptop maker's logo
- `fastfetch`, as coloured ASCII art in a compact layout that shows your real disk (on bootc, `/` is the read-only image and always reads 100% full)
- any icon picker, by the name `murdock-logo` (it is also the `LOGO` in `/etc/os-release`)

The SVG at `files/system/usr/share/icons/hicolor/scalable/apps/murdock-logo.svg` is the source. After changing it, regenerate the boot-screen PNG (needs `rsvg-convert` from `librsvg2-tools`):

```bash
rsvg-convert -h 80 files/system/usr/share/icons/hicolor/scalable/apps/murdock-logo.svg -o files/system/usr/share/plymouth/themes/spinner/watermark.png
```

The ASCII version is hand-checked: `files/system/usr/share/murdock/fastfetch-logo.txt` (`$1`, `$2`, `$3` pick the colours set in `/etc/xdg/fastfetch/config.jsonc`).

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/murdock
```
