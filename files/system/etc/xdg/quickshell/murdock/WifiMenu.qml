// Wi-Fi menu under the bar's right edge. Opens from the bar's wifi label or
// `qs ipc -c murdock call wifi toggle`. Click a network to connect (asks for a
// password if it's new and secured), click the connected one to disconnect.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root
    visible: Network.menuOpen
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "murdock-wifi"

    property var asking: null // network waiting for a password

    onVisibleChanged: {
        asking = null;
        if (visible) {
            Network.error = "";
            Network.refresh(true);
            keys.forceActiveFocus();
        }
    }

    function pick(net) {
        if (Network.busy) return;
        if (net.active) {
            Network.disconnect(net);
        } else if (net.secure && !net.known) {
            asking = net;
            password.text = "";
            password.forceActiveFocus();
        } else {
            Network.connect(net, "");
        }
    }

    // a saved network's stored password failed: ask for a new one
    Connections {
        target: Network
        function onNeedsPasswordChanged() {
            if (!Network.needsPassword || !root.visible) return;
            root.asking = Network.needsPassword;
            password.text = "";
            password.forceActiveFocus();
        }
    }

    IpcHandler {
        target: "wifi"
        function toggle(): void { Network.menuOpen = !Network.menuOpen; }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Network.menuOpen = false
    }

    Item {
        id: keys
        focus: true
        Keys.onEscapePressed: Network.menuOpen = false
    }

    Rectangle {
        anchors.right: parent.right
        y: Theme.barHeight
        width: 320
        height: column.implicitHeight + 2
        color: Theme.bg
        border.color: Theme.accent
        border.width: 1

        MouseArea { anchors.fill: parent } // swallow clicks inside

        Column {
            id: column
            x: 1
            y: 1
            width: parent.width - 2

            // header: radio toggle and rescan
            Item {
                width: parent.width
                height: 28

                Label {
                    x: 10
                    height: parent.height
                    text: Network.busy ? "wifi ..." : "wifi"
                    color: Theme.accent
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    height: parent.height
                    spacing: 14

                    Label {
                        height: parent.height
                        text: "rescan"
                        visible: Network.enabled
                        MouseArea {
                            anchors.fill: parent
                            onClicked: Network.refresh(true)
                        }
                    }

                    Label {
                        height: parent.height
                        text: Network.enabled ? "[on]" : "[off]"
                        color: Network.enabled ? Theme.fg : Theme.dim
                        MouseArea {
                            anchors.fill: parent
                            onClicked: Network.setEnabled(!Network.enabled)
                        }
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: Theme.dim }

            ListView {
                id: list
                width: parent.width
                height: Math.min(contentHeight, 10 * 26)
                visible: Network.enabled
                clip: true
                model: Network.networks
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: ListView.view.width
                    height: 26
                    color: hover.containsMouse ? "#1a1a1a" : Theme.bg

                    Label {
                        x: 10
                        width: parent.width - 20 - info.width
                        height: parent.height
                        elide: Text.ElideRight
                        text: (row.modelData.active ? "* " : "  ") + row.modelData.ssid
                        color: row.modelData.active ? Theme.accent : Theme.fg
                    }

                    Label {
                        id: info
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        height: parent.height
                        text: (row.modelData.known ? "saved " : "")
                            + (row.modelData.secure ? "lock " : "open ")
                            + String(row.modelData.signal).padStart(3) + "%"
                        color: Theme.dim
                    }

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.pick(row.modelData)
                    }
                }
            }

            // password prompt for a new secured network
            Item {
                width: parent.width
                height: 28
                visible: root.asking !== null

                Label {
                    id: pwLabel
                    x: 10
                    height: parent.height
                    text: "password:"
                    color: Theme.accent
                }

                TextInput {
                    id: password
                    anchors.left: pwLabel.right
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize

                    Keys.onEscapePressed: {
                        root.asking = null;
                        keys.forceActiveFocus();
                    }
                    Keys.onReturnPressed: submit()
                    Keys.onEnterPressed: submit()

                    function submit() {
                        if (!root.asking || !text) return;
                        Network.connect(root.asking, text);
                        text = "";
                        root.asking = null;
                        keys.forceActiveFocus();
                    }
                }
            }

            Label {
                x: 10
                width: parent.width - 20
                visible: Network.error !== ""
                wrapMode: Text.Wrap
                text: Network.error
                color: Theme.urgent
                bottomPadding: 6
            }
        }
    }
}
