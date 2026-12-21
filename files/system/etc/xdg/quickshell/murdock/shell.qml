// Murdock's shell: an i3-style bar on every screen and a launcher.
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
}
