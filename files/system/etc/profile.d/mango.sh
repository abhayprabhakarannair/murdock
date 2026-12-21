# Logging in on tty1 starts MangoWC; other ttys stay plain consoles.
# Quitting mango (Super+Shift+E) logs out.
if [ "$(tty)" = /dev/tty1 ] && [ -z "$WAYLAND_DISPLAY" ] && command -v mango >/dev/null; then
    exec mango
fi
