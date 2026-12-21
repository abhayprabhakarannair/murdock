// Wi-Fi name and signal in the bar; click opens the Wi-Fi menu.
import QtQuick

Label {
    text: !Network.enabled ? "wifi off"
        : Network.current ? "wifi " + Network.current.ssid + " " + Network.current.signal + "%"
        : "wifi --"
    color: Network.current ? Theme.fg : Theme.dim

    MouseArea {
        anchors.fill: parent
        onClicked: Network.menuOpen = !Network.menuOpen
    }
}
