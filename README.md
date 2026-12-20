# murdock &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/murdock/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/murdock/actions/workflows/build.yml)

See the [BlueBuild docs](https://blue-build.org/how-to/setup/) for quick setup instructions for setting up your own repository based on this template.

After setup, it is recommended you update this README to describe your custom image.

## Installation

> [!WARNING]  
> [This is an experimental feature](https://www.fedoraproject.org/wiki/Changes/OstreeNativeContainerStable), try at your own discretion.

To rebase an existing atomic Fedora installation to the latest build:

- First rebase to the unsigned image, to get the proper signing keys and policies installed:
  ```
  bootc switch ghcr.io/abhayprabhakarannair/murdock:latest
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
- Then rebase to the signed image, like so:
  ```
  bootc switch --enforce-container-sigpolicy ghcr.io/abhayprabhakarannair/murdock:latest
  ```
- Reboot again to complete the installation
  ```
  systemctl reboot
  ```

The `latest` tag will automatically point to the latest build. That build will still always use the Fedora version specified in `recipe.yml`, so you won't get accidentally updated to the next major version.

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

## ISO

If build on Fedora Atomic, you can generate an offline ISO with the instructions available [here](https://blue-build.org/how-to/generate-iso/#_top). These ISOs cannot unfortunately be distributed on GitHub for free due to large sizes, so for public projects something else has to be used for hosting.

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/murdock
```
