import "studio" as Studio
import QtQuick
import QtQuick.Layouts
import qs.modules.functions
import qs.config
import qs.modules.components
import qs.services

Studio.Page {
    id: root

    title: "Network"
    description: "Manage network connections."

    Studio.Card {
        Studio.RowCard {
            cardSpacing: 0
            cardMargin: 0

            Studio.Label {
                text: powerSwitch.checked ? "Wi-Fi: On" : "Wi-Fi: Off"
                font.pixelSize: Metrics.fontSize(16)
                font.weight: Font.Medium
            }

            Item { Layout.fillWidth: true }

            Studio.Switch {
                id: powerSwitch
                checked: Network.wifiEnabled
                onToggled: Network.enableWifi(checked)
            }
        }

        Studio.RowCard {
            visible: Network.wifiEnabled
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
                    text: "Find nearby Wi-Fi networks"
                    font.pixelSize: Metrics.fontSize(12)
                    color: Appearance.m3colors.m3onSurfaceVariant
                }
            }

            Item { Layout.fillWidth: true }

            Studio.Switch {
                checked: Network.scanning
                onToggled: if (checked) Network.rescan()
            }
        }
    }

    InfoCard {
        visible: Network.message !== "" && Network.message !== "ok"
        icon: "error"
        containerColor: Appearance.m3colors.m3errorContainer
        contentColor: Appearance.m3colors.m3onErrorContainer
        title: "Failed to connect to " + (Network.lastNetworkAttempt || "")
        description: Network.message
    }

    Studio.Card {
        visible: Network.active !== null

        Studio.Label {
            text: "Current connection"
            font.pixelSize: Metrics.fontSize(18)
            font.weight: Font.DemiBold
        }

        NetworkCard {
            connection: Network.active
            isActive: true
            showDisconnect: Network.active && Network.active.type === "wifi"
        }
    }

    Studio.Card {
        visible: (Network.connections || []).filter(c => c && c.type === "ethernet").length > 0

        Studio.Label {
            text: "Ethernet"
            font.pixelSize: Metrics.fontSize(18)
            font.weight: Font.DemiBold
        }

        Repeater {
            model: (Network.connections || []).filter(c => c && c.type === "ethernet" && !c.active)

            delegate: NetworkCard {
                connection: modelData
                showConnect: true
            }
        }
    }

    Studio.Card {
        visible: Network.wifiEnabled

        Studio.Label {
            text: "Available networks"
            font.pixelSize: Metrics.fontSize(18)
            font.weight: Font.DemiBold
        }

        Item {
            visible: (Network.connections || []).filter(c => c && c.type === "wifi").length === 0 && !Network.scanning
            width: parent.width
            height: 40

            Studio.Label {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                text: "No networks found"
                font.pixelSize: Metrics.fontSize(14)
                color: Appearance.m3colors.m3onSurfaceVariant
            }
        }

        Repeater {
            model: (Network.connections || []).filter(c => c && c.type === "wifi" && !c.active)

            delegate: NetworkCard {
                connection: modelData
                showConnect: true
            }
        }
    }

    Studio.Card {
        visible: (Network.savedNetworks || []).length > 0

        Studio.Label {
            text: "Remembered Networks"
            font.pixelSize: Metrics.fontSize(18)
            font.weight: Font.DemiBold
        }

        Item {
            visible: (Network.savedNetworks || []).length === 0
            width: parent.width
            height: 40

            Studio.Label {
                text: "No remembered networks"
                font.pixelSize: Metrics.fontSize(14)
                color: Appearance.m3colors.m3onSurfaceVariant
            }
        }

        Repeater {
            model: (Network.connections || []).filter(c => c && c.type === "wifi" && c.saved && !c.active)

            delegate: NetworkCard {
                connection: modelData
                showConnect: false
                showDisconnect: false
            }
        }
    }
}
