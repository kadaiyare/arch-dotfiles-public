import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import "studio" as Studio

Item {
    id: root
    property int section: 0
    Studio.Label { x: 24; y: 8; text: "Connections"; font.pixelSize: 22; font.weight: Font.DemiBold }
    Studio.Label { x: 24; y: 43; text: "Networks and nearby devices."; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
    RowLayout {
        id: tabs; x: 24; y: 86; width: parent.width - 48; spacing: 12
        Studio.JumpCard { Layout.fillWidth: true; text: "Network"; symbol: Network.icon; detail: Network.label + " / " + Network.status; onClicked: root.section = 0 }
        Studio.JumpCard { Layout.fillWidth: true; text: "Bluetooth"; symbol: Bluetooth.icon; detail: Bluetooth.activeDevice?.name || (Bluetooth.defaultAdapter?.enabled ? "No device connected" : "Off"); onClicked: root.section = 1 }
    }
    Rectangle { x: root.section === 0 ? tabs.x + 20 : tabs.x + tabs.width / 2 + 20; y: tabs.y + tabs.height - 5; width: tabs.width / 2 - 40; height: 3; radius: 2; color: Appearance.m3colors.m3primary; Behavior on x { NumberAnimation { duration: 180 } } }
    Loader {
        anchors { top: tabs.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; topMargin: 18 }
        source: root.section === 0 ? "NetworkConfig.qml" : "BluetoothConfig.qml"
        onLoaded: if (item) item.showHeader = false
    }
}
