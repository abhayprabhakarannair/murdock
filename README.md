# murdock &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/murdock/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/murdock/actions/workflows/build.yml)

Personal image for `daredevil`, built with [BlueBuild](https://blue-build.org) on Universal Blue's `base-main`. The desktop is [MangoWC](https://github.com/mangowm/mango), a dwl-based Wayland compositor, set up to feel like i3: flat, no animations, no gaps, black with the Murdock red for focus.

- There is no display manager: log in on the tty1 console and `mango` starts. Quitting mango logs out. Other ttys (Ctrl+Alt+F2…) stay plain consoles.
- The shell is a small [Quickshell](https://quickshell.org) config in `/etc/xdg/quickshell/murdock`: a top bar with tags, tray, Wi-Fi, battery and clock, a rofi-style launcher, and a Wi-Fi menu (click the bar's wifi label: pick a network, type a password for new ones, click the connected one to disconnect, toggle the radio). Copy the folder to `~/.config/quickshell/murdock` to change it.
- MangoWC comes from Fedora's own repos. Ghostty and Quickshell come from the [Terra](https://terra.fyralabs.com) repo, enabled only while the image builds, so Terra never updates Fedora packages.
- Also installed: `xdg-desktop-portal-wlr` (screen sharing), Thunar (file manager).
- Universal Blue's base tools are still there: `ujust`, `distrobox`, `toolbox`, `tmux`, `fzf`, `htop`, `vim`, `wireguard-tools`, codecs and firmware.
- Mango's config is `/etc/mango/config.conf`. To change it, create `~/.config/mango/config.conf` starting with `source=/etc/mango/config.conf`, then your overrides.

| Keys | Does |
|---|---|
| Super+Enter | Ghostty |
| Super+E | Thunar (files) |
| Super+D | Launcher |
| Super+Shift+Q | Close window |
| Super+H/J/K/L or arrows | Focus |
| Super+Shift+H/J/K/L or arrows | Swap window |
| Super+1…9 / Super+Shift+1…9 | Show tag / send window to tag |
| Super+F / Super+M | Fullscreen / maximise |
| Super+Shift+Space | Float |
| Super+Space | Next layout |
| Super+Ctrl+arrows | Resize |
| Super+, / Super+. | Focus other monitor (add Shift to send the window) |
| Super+Shift+R / Super+Shift+E | Reload config / quit (logs out) |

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
| Connect to Wi-Fi | click `wifi` in the bar, or `nmcli device wifi connect <name> --ask` on a console |
| Join the tailnet | `sudo tailscale up` |
| Prompt and editor (not in the image) | `mise use -g starship neovim` |
| Install your other mise tools (from `~/.config/mise/config.toml`) | `mise install` |
| A dev box for compilers and `-devel` libraries | `distrobox create -n dev -i registry.fedoraproject.org/fedora-toolbox:latest` then `distrobox enter dev` and `sudo dnf install gcc …` |

## Where things go

The image is an appliance: only hardware support, system services and the desktop live in it, because anything in the image needs a new build and a reboot to change.

| Kind | Where | Why |
|---|---|---|
| Compilers, `-devel` libraries, anything from `dnf` | distrobox | Installs instantly, no reboot; throw the box away any time |
| Language runtimes and CLI tools (node, python, go, starship, neovim…) | mise | Per user or per project, no root |
| GUI apps | Flatpak | Sandboxed, updates on its own |
| Drivers, services, the desktop | this image | Needs to be there before you log in |

## Changing the desktop without a build

The bar, launcher and mango config ship as defaults in the image, and your `~/.config` overrides them. To edit them live, link your checkout into `~/.config`:

```bash
tools/dev-link     # ~/.config now points at this repo's copies
tools/dev-unlink   # back to the image's defaults
```

Quickshell reloads as soon as you save a `.qml` file. For mango, press Super+Shift+R. Commit when it looks right; the next image build only updates the defaults.

## Branding

One logo, `murdock-logo` (a bull head, made with ChatGPT and refined by hand), shows up in:

- `fastfetch`, as coloured ASCII art in a compact layout that shows your real disk (on bootc, `/` is the read-only image and always reads 100% full)
- any icon picker, by the name `murdock-logo` (it is also the `LOGO` in `/etc/os-release`)

The SVG at `files/system/usr/share/icons/hicolor/scalable/apps/murdock-logo.svg` is the source. The boot screen is Fedora's plain spinner, so the image doesn't have to rebuild its initramfs.

The ASCII version is hand-checked: `files/system/usr/share/murdock/fastfetch-logo.txt` (`$1`, `$2`, `$3` pick the colours set in `/etc/xdg/fastfetch/config.jsonc`).

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/murdock
```
