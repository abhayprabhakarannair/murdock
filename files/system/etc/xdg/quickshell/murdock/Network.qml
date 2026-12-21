// Wi-Fi state and actions through nmcli (NetworkManager is in the base image).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool enabled: true
    // [{ ssid, signal, secure, active, known, iface }], strongest first, one per SSID;
    // known is the saved profile's UUID, or "" if there is none; iface is the
    // adapter that sees it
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
            "nmcli -t -f IN-USE,SIGNAL,SECURITY,DEVICE,SSID device wifi list --rescan " + (rescan ? "yes" : "no")];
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
    function disconnect(net) { attempt = null; run(["nmcli", "device", "disconnect", net.iface]); }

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
                // sections are split on a line that is exactly "---"; no data line
                // can be (profiles start with a UUID, scan lines with IN-USE:)
                const sections = [[]];
                for (const line of text.split("\n")) {
                    if (line === "---") sections.push([]);
                    else sections[sections.length - 1].push(line);
                }
                const [radio, conns, list] = sections;
                root.enabled = (radio || []).join("").trim() === "enabled";

                const known = new Map(); // Maps, so an SSID like "constructor" is just data
                for (const line of conns || []) {
                    if (line.length < 38) continue;
                    const ssid = line.slice(37).replace(/\\(.)/g, "$1");
                    known.set(ssid, line.slice(0, 36));
                }

                const seen = new Map();
                for (const line of list || []) {
                    if (!line) continue;
                    const f = root.splitTerse(line);
                    const ssid = f[4];
                    if (!ssid) continue; // hidden networks
                    const net = {
                        ssid: ssid,
                        signal: parseInt(f[1]) || 0,
                        // OWE ("Enhanced Open") encrypts without a password
                        secure: f[2].split(/\s+/).some(t => t && t !== "--" && !t.startsWith("OWE")),
                        active: f[0] === "*",
                        iface: f[3],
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
