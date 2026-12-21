// Wi-Fi state and actions through nmcli (NetworkManager is in the base image).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool enabled: true
    // [{ ssid, signal, secure, active, known }], strongest first, one per SSID
    property var networks: []
    readonly property var current: networks.find(n => n.active) || null
    property bool busy: false
    property bool menuOpen: false
    property string error: ""

    // nmcli -t escapes ':' and '\' in values with a backslash
    function splitTerse(line) {
        const out = [];
        let cur = "";
        for (let i = 0; i < line.length; i++) {
            const ch = line[i];
            if (ch === "\\" && i + 1 < line.length) {
                cur += line[++i];
            } else if (ch === ":") {
                out.push(cur);
                cur = "";
            } else {
                cur += ch;
            }
        }
        out.push(cur);
        return out;
    }

    function refresh(rescan) {
        if (scan.running) return;
        scan.command = ["sh", "-c",
            "nmcli -t radio wifi; echo ---; " +
            "nmcli -t -f NAME,TYPE connection show; echo ---; " +
            "nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan " + (rescan ? "yes" : "no")];
        scan.running = true;
    }

    function run(cmd, stdin) {
        if (action.running) return;
        error = "";
        busy = true;
        action.pendingInput = stdin || "";
        action.command = cmd;
        action.running = true;
    }

    function setEnabled(on) { run(["nmcli", "radio", "wifi", on ? "on" : "off"]); }
    function disconnect(ssid) { run(["nmcli", "connection", "down", "id", ssid]); }

    function connect(net, password) {
        if (net.known)
            run(["nmcli", "connection", "up", "id", net.ssid]);
        else if (net.secure)
            // --ask reads the password from stdin, so it never shows up in `ps`
            run(["nmcli", "--ask", "device", "wifi", "connect", net.ssid], password + "\n");
        else
            run(["nmcli", "device", "wifi", "connect", net.ssid]);
    }

    Process {
        id: scan
        stdout: StdioCollector {
            onStreamFinished: {
                const [radio, conns, list] = text.split("---\n");
                root.enabled = radio.trim() === "enabled";

                const known = new Set();
                for (const line of (conns || "").split("\n")) {
                    const f = root.splitTerse(line);
                    if (f[1] === "802-11-wireless") known.add(f[0]);
                }

                const seen = {};
                for (const line of (list || "").split("\n")) {
                    if (!line) continue;
                    const f = root.splitTerse(line);
                    const ssid = f[3];
                    if (!ssid) continue; // hidden networks
                    const net = {
                        ssid: ssid,
                        signal: parseInt(f[1]) || 0,
                        secure: f[2] !== "" && f[2] !== "--",
                        active: f[0] === "*",
                        known: known.has(ssid)
                    };
                    const prev = seen[ssid];
                    if (!prev || net.active || (!prev.active && net.signal > prev.signal))
                        seen[ssid] = net;
                }
                root.networks = Object.values(seen).sort((a, b) =>
                    (b.active - a.active) || (b.known - a.known) || (b.signal - a.signal));
            }
        }
    }

    Process {
        id: action
        property string pendingInput: ""
        stdinEnabled: true
        onStarted: {
            if (pendingInput) write(pendingInput);
            pendingInput = "";
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim()) root.error = text.trim().split("\n").pop()
        }
        onExited: (code, status) => {
            root.busy = false;
            if (code !== 0 && !root.error) root.error = "nmcli failed (" + code + ")";
            root.refresh(false);
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh(false)
    }
}
