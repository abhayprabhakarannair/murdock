// StatusNotifier tray: left click activates, right click opens the app's menu.
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Widgets

RowLayout {
    id: root
    required property var window
    spacing: 6

    Repeater {
        model: SystemTray.items

        MouseArea {
            id: area
            required property SystemTrayItem modelData
            implicitWidth: 16
            implicitHeight: 16
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

            onClicked: event => {
                if (event.button === Qt.LeftButton && !modelData.onlyMenu) {
                    modelData.activate();
                } else if (event.button === Qt.MiddleButton) {
                    modelData.secondaryActivate();
                } else if (modelData.hasMenu) {
                    const pos = area.mapToItem(null, 0, area.height);
                    modelData.display(root.window, pos.x, pos.y);
                }
            }
            onWheel: event => modelData.scroll(event.angleDelta.y / 120, false)

            IconImage {
                anchors.fill: parent
                source: area.modelData.icon
            }
        }
    }
}
