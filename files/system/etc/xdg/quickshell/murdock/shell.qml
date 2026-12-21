// Murdock's shell: an i3-style bar on every screen, a launcher and a Wi-Fi menu.
// Started by mango (exec_once=qs -c murdock). To change it, copy this folder
// to ~/.config/quickshell/murdock, which takes precedence.
import QtQuick
import Quickshell

ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Launcher {}
    WifiMenu {}
}
