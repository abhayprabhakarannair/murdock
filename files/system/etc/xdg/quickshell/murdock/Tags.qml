// i3-style workspace buttons: shows tags that are active or have windows.
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    required property string monitor
    spacing: 0

    Repeater {
        model: (Mango.tags[root.monitor] || []).filter(t => t.is_active || t.client_count > 0)

        Rectangle {
            required property var modelData
            Layout.fillHeight: true
            implicitWidth: Math.max(Theme.barHeight, num.implicitWidth + 12)
            color: modelData.is_active ? Theme.accent : modelData.is_urgent ? Theme.urgent : Theme.bg

            Label {
                id: num
                anchors.centerIn: parent
                text: parent.modelData.index
                color: parent.modelData.is_active || parent.modelData.is_urgent ? Theme.bg : Theme.fg
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Mango.view(parent.modelData.index)
            }
        }
    }
}
