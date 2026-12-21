// rofi-style app launcher. Toggle with: qs ipc -c murdock call launcher toggle
// (mango binds it to Super+D). Type to filter, Up/Down or Tab to move,
// Enter to launch, Esc to close.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root
    visible: false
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
    WlrLayershell.namespace: "murdock-launcher"

    readonly property var apps: Array.from(DesktopEntries.applications.values)
        .filter(a => !a.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))

    function score(app, q) {
        const name = app.name.toLowerCase();
        if (name.startsWith(q)) return 0;
        if (name.includes(q)) return 1;
        const extra = (app.genericName + " " + Array.from(app.keywords).join(" ") + " " + app.id).toLowerCase();
        if (extra.includes(q)) return 2;
        // subsequence match, like rofi's fuzzy mode: "ffx" -> "firefox"
        let i = 0;
        for (const ch of name) if (ch === q[i]) i++;
        return i === q.length ? 3 : -1;
    }

    readonly property var results: {
        const q = input.text.trim().toLowerCase();
        if (!q) return apps;
        return apps
            .map(a => ({ app: a, s: score(a, q) }))
            .filter(r => r.s >= 0)
            .sort((a, b) => a.s - b.s)
            .map(r => r.app);
    }

    function open() {
        input.text = "";
        list.currentIndex = 0;
        visible = true;
        input.forceActiveFocus();
    }

    function launch(app) {
        if (!app) return;
        visible = false;
        if (app.runInTerminal)
            Quickshell.execDetached(["ghostty", "-e"].concat(Array.from(app.command)));
        else
            app.execute();
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            if (root.visible) root.visible = false;
            else root.open();
        }
    }

    // click outside the box closes it
    MouseArea {
        anchors.fill: parent
        onClicked: root.visible = false
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.2
        width: Math.min(600, parent.width - 40)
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

            Item {
                width: parent.width
                height: 32

                Label {
                    id: prompt
                    x: 10
                    height: parent.height
                    text: "run:"
                    color: Theme.accent
                }

                TextInput {
                    id: input
                    anchors.left: prompt.right
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.fg
                    selectionColor: Theme.accent
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    focus: true

                    onTextChanged: list.currentIndex = 0
                    Keys.onEscapePressed: root.visible = false
                    Keys.onReturnPressed: root.launch(root.results[list.currentIndex])
                    Keys.onEnterPressed: root.launch(root.results[list.currentIndex])
                    Keys.onUpPressed: list.decrementCurrentIndex()
                    Keys.onDownPressed: list.incrementCurrentIndex()
                    Keys.onTabPressed: list.incrementCurrentIndex()
                    Keys.onBacktabPressed: list.decrementCurrentIndex()
                }
            }

            Rectangle { width: parent.width; height: 1; color: Theme.dim }

            ListView {
                id: list
                width: parent.width
                height: Math.min(contentHeight, 12 * 26)
                clip: true
                model: root.results
                highlightMoveDuration: 0
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 26
                    color: ListView.isCurrentItem ? Theme.accent : Theme.bg

                    Label {
                        x: 10
                        height: parent.height
                        width: parent.width - 20
                        elide: Text.ElideRight
                        text: parent.modelData.name
                        color: parent.ListView.isCurrentItem ? Theme.bg : Theme.fg
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: list.currentIndex = parent.index
                        onClicked: root.launch(parent.modelData)
                    }
                }
            }
        }
    }
}
