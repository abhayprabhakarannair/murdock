import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: bar
    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.bg

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 0
        anchors.rightMargin: 8
        spacing: 0

        Tags {
            monitor: bar.modelData.name
            Layout.fillHeight: true
        }

        Item { Layout.fillWidth: true }

        RowLayout {
            spacing: 14
            Layout.fillHeight: true

            Tray { window: bar }
            Wifi {}
            Battery {}
            Clock {}
        }
    }
}
