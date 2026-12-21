// Wi-Fi name and signal from NetworkManager's cached scan (no rescans).
// Click opens nmtui in a terminal.
import QtQuick
import Quickshell
import Quickshell.Io

Label {
    id: root
    property string ssid: ""
    property int signal: 0

    text: ssid ? "wifi " + ssid + " " + signal + "%" : "wifi --"
    color: ssid ? Theme.fg : Theme.dim

    Process {
        id: nmcli
        command: ["nmcli", "-t", "-f", "ACTIVE,SIGNAL,SSID", "device", "wifi", "list", "--rescan", "no"]
        stdout: StdioCollector {
            onStreamFinished: {
                let ssid = "", signal = 0;
                for (const line of text.split("\n")) {
                    if (!line.startsWith("yes:")) continue;
                    const parts = line.split(":");
                    signal = parseInt(parts[1]) || 0;
                    ssid = parts.slice(2).join(":").replace(/\\:/g, ":");
                    break;
                }
                root.ssid = ssid;
                root.signal = signal;
            }
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: nmcli.running = true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["ghostty", "-e", "nmtui"])
    }
}
