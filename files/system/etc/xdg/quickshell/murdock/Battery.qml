import QtQuick
import Quickshell.Services.UPower

Label {
    readonly property var dev: UPower.displayDevice
    readonly property int pct: Math.round(dev.percentage * 100)
    readonly property bool charging: dev.state === UPowerDeviceState.Charging
                                     || dev.state === UPowerDeviceState.FullyCharged

    visible: dev.isLaptopBattery
    text: "bat " + pct + "%" + (charging ? "+" : "")
    color: !charging && pct <= 15 ? Theme.accent : Theme.fg
}
