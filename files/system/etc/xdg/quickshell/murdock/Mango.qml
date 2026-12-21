// Tag state from mango's IPC socket ($MANGO_INSTANCE_SIGNATURE). This speaks
// the same line protocol as mmsg, which Fedora's mango package doesn't ship:
// send "watch all-tags\n" and get one JSON line now and after every change.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string socketPath: Quickshell.env("MANGO_INSTANCE_SIGNATURE") || ""

    // monitor name -> [{ index, is_active, is_urgent, client_count, layout }]
    property var tags: ({})

    function view(index) {
        dispatcher.pending = "dispatch view," + index + ",0\n";
        dispatcher.connected = true;
    }

    Socket {
        id: watcher
        path: root.socketPath
        connected: root.socketPath !== ""

        onConnectedChanged: {
            if (connected) {
                write("watch all-tags\n");
                flush();
            } else {
                retry.start();
            }
        }

        parser: SplitParser {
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
    }

    // mango restarting or the socket dropping: reconnect
    Timer {
        id: retry
        interval: 1000
        onTriggered: watcher.connected = root.socketPath !== ""
    }

    // one-shot connection per command, like `mmsg dispatch ...`
    Socket {
        id: dispatcher
        property string pending: ""
        path: root.socketPath

        onConnectedChanged: {
            if (connected && pending) {
                write(pending);
                flush();
                pending = "";
            }
        }

        parser: SplitParser {
            onRead: dispatcher.connected = false
        }
    }
}
