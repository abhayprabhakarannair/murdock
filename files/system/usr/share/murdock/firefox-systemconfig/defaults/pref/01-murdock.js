// System-wide defaults for the Firefox Flatpak, same as Bluefin's.
pref("gfx.webrender.all", true);
pref("media.hardware-video-decoding.force-enabled", true);
// Off by default in Firefox: lets the Flatpak reach host native messaging
// helpers (Plasma browser integration, password managers) through
// xdg-native-messaging-proxy. https://phabricator.services.mozilla.com/D277804
pref("widget.use-xdg-desktop-portal.native-messaging-proxy", 2);
