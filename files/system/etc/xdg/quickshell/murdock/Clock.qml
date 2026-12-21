import QtQuick
import Quickshell

Label {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    text: Qt.formatDateTime(clock.date, "ddd dd MMM  HH:mm")
}
