// Tag state from mango's IPC: `mmsg watch all-tags` prints one JSON line on
// connect and another after every change.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // monitor name -> [{ index, is_active, is_urgent, client_count, layout }]
    property var tags: ({})

    function view(index) {
        Quickshell.execDetached(["mmsg", "dispatch", "view," + index + ",0"]);
    }

    Process {
        id: watcher
        command: ["mmsg", "watch", "all-tags"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                try {
                    const next = {};
                    for (const mon of JSON.parse(line).all_tags)
                        next[mon.monitor] = mon.tags;
                    root.tags = next;
                } catch (e) {
                    console.warn("mango: bad all-tags line:", line);
                }
            }
        }
        // mango restarting or the socket dropping: reconnect
        onExited: retry.start()
    }

    Timer {
        id: retry
        interval: 1000
        onTriggered: watcher.running = true
    }
}
