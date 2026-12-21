# murdock &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/murdock/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/murdock/actions/workflows/build.yml)

Personal KDE Plasma image for `daredevil`, built with [BlueBuild](https://blue-build.org) on Universal Blue's `kinoite-main`.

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

## Testing in a VM

`tools/vm` boots any murdock build in a throwaway QEMU/KVM VM, so the OS on `daredevil` stays as it is:

```bash
tools/vm build                      # build this checkout -> localhost/murdock:dev (~5 min)
tools/vm disk localhost/murdock:dev # make a VM disk from it (~5-10 min)
tools/vm run                        # boot it in a window; log in as murdock / murdock
tools/vm test                       # or: boot headless, run tools/vm-checks.sh, power off
```

- `tools/vm disk` with no image uses the published `:latest`; a PR's build works too, e.g. `tools/vm disk ghcr.io/abhayprabhakarannair/murdock:pr-12-45` (the tag is in the PR's build log).
- `tools/vm run --headless` puts the serial console in your terminal (Ctrl-a x quits); `tools/vm ssh` gets a shell in a running VM.
- Changes you make inside the VM survive reboots until `tools/vm reset`; a new `tools/vm disk` also starts over. `tools/vm clean` deletes everything in `.vm/`.
- The VM user, password, SSH key and serial console are added to the VM disk only, never to the image.
- `build` and `disk` use `sudo podman`. QEMU isn't on the host, so `run` and `test` make a toolbox called `murdock-vm` with QEMU in it the first time; delete it with `toolbox rm -f murdock-vm`.

To check more things after boot, add a line to `tools/vm-checks.sh`. On every PR, after the image is built and pushed, CI makes a VM disk from it and runs `tools/vm test` (the `vm-test` workflow). Actions → vm-test → Run workflow tests any image, `:latest` by default.

## After installing

Once per install, since these live on the disk, not in the image:

| What | Command |
|---|---|
| Unlock the disk with the TPM, no password at boot | `ujust setup-luks-tpm-unlock` |
| Fingerprint for `sudo`, admin prompts and the lock screen | `fprintd-enroll` |
| Join the tailnet | `sudo tailscale up` |
| Install your mise tools (from `~/.config/mise/config.toml`) | `mise install` |

## Branding

One logo, `murdock-logo` (a bull head, made with ChatGPT and refined by hand), shows up in:

- the boot screen, under your laptop maker's logo
- the KDE app launcher and System Settings → About this System
- `fastfetch`, as coloured ASCII art in a compact layout that shows your real disk (on bootc, `/` is the read-only image and always reads 100% full)
- any icon picker, by the name `murdock-logo`
- the default wallpaper for the desktop, lock screen and login screen: the ASCII logo on pure black

A wallpaper you picked yourself stays. To switch an existing account to the Murdock one:

```bash
plasma-apply-wallpaperimage /usr/share/wallpapers/Murdock
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image file:///usr/share/wallpapers/Murdock
```

The SVG at `files/system/usr/share/icons/hicolor/scalable/apps/murdock-logo.svg` is the source. After changing it, regenerate the boot-screen PNG (needs `rsvg-convert` from `librsvg2-tools`):

```bash
rsvg-convert -h 80 files/system/usr/share/icons/hicolor/scalable/apps/murdock-logo.svg -o files/system/usr/share/plymouth/themes/spinner/watermark.png
```

The wallpaper is drawn from the ASCII logo, once per screen size so Plasma never rescales the text (needs the Noto Sans Mono font):

```bash
for size in 1920x1080 2240x1400 2560x1600 3840x2160; do
  python3 branding/make-wallpaper.py $size | rsvg-convert -o files/system/usr/share/wallpapers/Murdock/contents/images/$size.png
done
```

The ASCII version is hand-checked: `files/system/usr/share/murdock/fastfetch-logo.txt` (`$1`, `$2`, `$3` pick the colours set in `/etc/xdg/fastfetch/config.jsonc`).

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/murdock
```
