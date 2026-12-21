// Wi-Fi state and actions through nmcli (NetworkManager is in the base image).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool enabled: true
    // [{ ssid, signal, secure, active, known }], strongest first, one per SSID;
    // known is the saved profile's UUID, or "" if there is none
    property string iface: ""
    property var networks: []
    readonly property var current: networks.find(n => n.active) || null
    property bool busy: false
    property bool menuOpen: false
    // a saved secured network whose stored password just failed; the menu asks again
    property var needsPassword: null
    property var attempt: null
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
            // saved Wi-Fi profiles as "<uuid>:<ssid>"; a profile's name can differ from its SSID
            "for u in $(nmcli -t -f UUID,TYPE connection show | sed -n 's/:802-11-wireless$//p'); do " +
            "echo \"$u:$(nmcli -g 802-11-wireless.ssid connection show uuid $u)\"; done; echo ---; " +
            "nmcli -t -f DEVICE,TYPE device | sed -n 's/:wifi$//p' | head -n1; echo ---; " +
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

    function setEnabled(on) { attempt = null; run(["nmcli", "radio", "wifi", on ? "on" : "off"]); }
    // device disconnect (unlike connection down) also stops NetworkManager from
    // auto-joining another saved network until you pick one
    function disconnect() { attempt = null; if (iface) run(["nmcli", "device", "disconnect", iface]); }

    function connect(net, password) {
        attempt = net;
        needsPassword = null;
        if (net.known && password)
            run(["nmcli", "--ask", "connection", "up", "uuid", net.known], password + "\n");
        else if (net.known)
            run(["nmcli", "connection", "up", "uuid", net.known]);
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
                const [radio, conns, dev, list] = text.split("---\n");
                root.enabled = radio.trim() === "enabled";
                root.iface = (dev || "").trim();

                const known = new Map(); // Maps, so an SSID like "constructor" is just data
                for (const line of (conns || "").split("\n")) {
                    if (line.length < 38) continue;
                    const ssid = line.slice(37).replace(/\\(.)/g, "$1");
                    known.set(ssid, line.slice(0, 36));
                }

                const seen = new Map();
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
                        known: known.get(ssid) || ""
                    };
                    const prev = seen.get(ssid);
                    if (!prev || net.active || (!prev.active && net.signal > prev.signal))
                        seen.set(ssid, net);
                }
                root.networks = Array.from(seen.values()).sort((a, b) =>
                    (b.active - a.active) || (!!b.known - !!a.known) || (b.signal - a.signal));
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
            if (code !== 0 && root.attempt && root.attempt.known && root.attempt.secure)
                root.needsPassword = root.attempt;
            root.attempt = null;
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
