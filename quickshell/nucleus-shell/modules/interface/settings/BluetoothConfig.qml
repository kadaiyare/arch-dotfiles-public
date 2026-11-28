import "studio" as Studio
import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.components
import qs.modules.functions
import qs.services
import Quickshell.Bluetooth as QsBluetooth

Studio.Page {
    id: root

    title: "Bluetooth"
    description: "Manage Bluetooth devices and connections."

    readonly property var adapter: Bluetooth.defaultAdapter

    Studio.Card {
        Studio.RowCard {
            cardSpacing: 0
            cardMargin: 0

            Studio.Label {
                text: powerSwitch.checked ? "Bluetooth on" : "Bluetooth off"
                font.pixelSize: Metrics.fontSize(16)
                font.weight: Font.Medium
            }

            Item { Layout.fillWidth: true }

            Studio.Switch {
                id: powerSwitch
                checked: root.adapter ? root.adapter.enabled : false
                onToggled: if (root.adapter) root.adapter.enabled = checked
            }
        }

        Studio.RowCard {
            visible: root.adapter && root.adapter.enabled
            cardSpacing: 0
            cardMargin: 0

            ColumnLayout {
                spacing: 2

                Studio.Label {
                    text: "Discoverable"
                    font.pixelSize: Metrics.fontSize(15)
                    font.weight: Font.Medium
                }

                Studio.Label {
                    text: "Allow nearby devices to find this computer"
                    font.pixelSize: Metrics.fontSize(12)
                    color: Appearance.m3colors.m3onSurfaceVariant
                }
            }

            Item { Layout.fillWidth: true }

            Studio.Switch {
                checked: root.adapter ? root.adapter.discoverable : false
                onToggled: if (root.adapter) root.adapter.discoverable = checked
            }
        }

        Studio.RowCard {
            visible: root.adapter && root.adapter.enabled
            cardSpacing: 0
            cardMargin: 0

            ColumnLayout {
                spacing: 2

                Studio.Label {
                    text: "Scan for devices"
                    font.pixelSize: Metrics.fontSize(15)
                    font.weight: Font.Medium
                }

                Studio.Label {
                    text: "Find nearby Bluetooth devices"
                    font.pixelSize: Metrics.fontSize(12)
                    color: Appearance.m3colors.m3onSurfaceVariant
                }
            }

            Item { Layout.fillWidth: true }

            Studio.Switch {
                checked: root.adapter ? root.adapter.discovering : false
                onToggled: if (root.adapter) root.adapter.discovering = checked
            }
        }
    }

    Studio.Card {
        visible: connectedDevices.count > 0

        Studio.Label {
            text: "Connected devices"
            font.pixelSize: Metrics.fontSize(18)
            font.weight: Font.DemiBold
        }

        Repeater {
            id: connectedDevices
            model: (Bluetooth.devices || []).filter(d => d && d.connected)

            delegate: BluetoothDeviceCard {
                device: modelData
                statusText: modelData && modelData.batteryAvailable
                    ? "Connected • " + Math.floor(modelData.battery * 100) + "%"
                    : "Connected"
                showDisconnect: true
                showRemove: true
                usePrimary: true
            }
        }
    }

    Studio.Card {
        visible: root.adapter && root.adapter.enabled

        Studio.Label {
            text: "Paired devices"
            font.pixelSize: Metrics.fontSize(18)
            font.weight: Font.DemiBold
        }

        Item {
            visible: pairedDevices.count === 0
            width: parent.width
            height: 40

            Studio.Label {
                text: "No paired devices"
                font.pixelSize: Metrics.fontSize(14)
                color: Appearance.m3colors.m3onSurfaceVariant
            }
        }

        Repeater {
            id: pairedDevices
            model: (Bluetooth.devices || []).filter(d => d && !d.connected && d.paired)

            delegate: BluetoothDeviceCard {
                device: modelData
                statusText: "Not connected"
                showConnect: true
                showRemove: true
            }
        }
    }

    Studio.Card {
        visible: root.adapter && root.adapter.enabled

        Studio.Label {
            text: "Nearby devices"
            font.pixelSize: Metrics.fontSize(18)
            font.weight: Font.DemiBold
        }

        Item {
            visible: discoveredDevices.count === 0 && !(root.adapter && root.adapter.discovering)
            width: parent.width
            height: 40

            Studio.Label {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.left: parent.left
                text: "No new devices found"
                font.pixelSize: Metrics.fontSize(14)
                color: Appearance.m3colors.m3onSurfaceVariant
            }
        }

        Repeater {
            id: discoveredDevices
            model: (Bluetooth.devices || []).filter(d => d && !d.paired && !d.connected)

            delegate: BluetoothDeviceCard {
                device: modelData
                statusText: "Discovered"
                showConnect: true
                showPair: true
            }
        }
    }
}
