import "studio" as Studio
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import QtQuick.Controls
import Quickshell.Widgets
import qs.config
import qs.modules.components
import qs.services

Studio.Page {
    property string barKey: "bar"
    readonly property var selectedBar: {
        let value = Config.runtime;
        for (const key of barKey.split(".")) value = value?.[key];
        return value || Config.runtime.bar;
    }
    title: "Bar"
    description: "Adjust the bar's look."

    Studio.Card {
        id: monitorSelectorCard

        Studio.Label {
            text: "Monitor Bar Configuration"
            font.pixelSize: Metrics.fontSize(20)
            font.bold: true
        }

        Studio.Label {
            text: (Config.runtime.monitors?.[monitorSelector.model[monitorSelector.currentIndex]]?.bar)
                ? "This monitor has its own bar configuration."
                : "This monitor currently uses the global bar."
            wrapMode: Text.WordWrap
        }

        RowLayout {
            spacing: Metrics.spacing("normal")

            Studio.DropDown {
                id: monitorSelector
                Layout.preferredWidth: 220
                model: Xrandr.monitors.map(m => m.name)
                currentIndex: 0
                onCurrentIndexChanged: monitorSelectorCard.updateMonitorProperties()
            }

            Item { Layout.fillWidth: true }

            Studio.Button {
                id: createButton
                icon: "add"
                text: "Override Bar: (" + monitorSelector.model[monitorSelector.currentIndex] + ")"
                Layout.preferredWidth: 280
                onClicked: {
                    const monitorName = monitorSelector.model[monitorSelector.currentIndex]
                    if (!monitorName) return
                    if (!Config.runtime.monitors) Config.runtime.monitors = {}
                    if (!Config.runtime.monitors[monitorName])
                        Config.runtime.monitors[monitorName] = {}

                    const defaultBar = {
                        density: 50,
                        enabled: true,
                        floating: false,
                        gothCorners: true,
                        margins: 16,
                        merged: false,
                        modules: {
                            height: 34,
                            paddingColor: "#1f1f1f",
                            radius: 17,
                            statusIcons: {
                                bluetoothStatusEnabled: true,
                                enabled: true,
                                networkStatusEnabled: true
                            },
                            systemUsage: {
                                cpuStatsEnabled: true,
                                enabled: true,
                                memoryStatsEnabled: true,
                                tempStatsEnabled: true
                            },
                            workspaces: {
                                enabled: true,
                                showAppIcons: true,
                                showJapaneseNumbers: false,
                                workspaceIndicators: 8
                            }
                        },
                        position: "top",
                        radius: 23
                    }

                    Config.updateKey("monitors." + monitorName + ".bar", defaultBar)
                    monitorSelectorCard.updateMonitorProperties()
                }
            }

            Studio.Button {
                id: deleteButton
                icon: "delete"
                text: "Use Global Bar: (" + monitorSelector.model[monitorSelector.currentIndex] + ")"
                secondary: true
                Layout.preferredWidth: 280
                onClicked: {
                    const monitorName = monitorSelector.model[monitorSelector.currentIndex]
                    if (!monitorName) return
                    Config.updateKey("monitors." + monitorName + ".bar", undefined)
                    monitorSelectorCard.updateMonitorProperties()
                }
            }
        }

        function updateMonitorProperties() {
            const monitorName = monitorSelector.model[monitorSelector.currentIndex]
            const monitorBar = Config.runtime.monitors?.[monitorName]?.bar
            barKey = monitorBar ? "monitors." + monitorName + ".bar" : "bar"

            createButton.enabled = !monitorBar
            deleteButton.enabled = !!monitorBar

            monitorSelector.model = Xrandr.monitors.map(m => m.name)
            monitorSelector.currentIndex = Xrandr.monitors.findIndex(m => m.name === monitorName)
        }
    }

    Studio.Card {
        Studio.Label {
            text: "Bar"
            font.pixelSize: Metrics.fontSize(20)
            font.bold: true
        }

        ColumnLayout {
            Studio.Label {
                text: "Position"
                font.pixelSize: Metrics.fontSize(16)
            }

            RowLayout {
                spacing: Metrics.spacing(8)
                Repeater {
                    model: ["Top", "Bottom", "Left", "Right"]
                    delegate: Studio.Button {
                        property string pos: modelData.toLowerCase()
                        text: modelData
                        Layout.fillWidth: true
                        checked: ConfigResolver.bar(monitorSelector.model[monitorSelector.currentIndex]).position === pos
                        topLeftRadius: Metrics.radius("normal")
                        topRightRadius: Metrics.radius("normal")
                        bottomLeftRadius: Metrics.radius("normal")
                        bottomRightRadius: Metrics.radius("normal")
                        onClicked: Config.updateKey(barKey + ".position", pos)
                    }
                }
            }
        }

        Studio.SwitchOption {
            title: "Enabled"
            description: "Toggle the bar visibility on/off"
            prefField: barKey + ".enabled"
        }
        Studio.SwitchOption {
            title: "Floating Bar"
            description: "Make the bar float above other windows instead of being part of the desktop"
            prefField: barKey + ".floating"
        }
        Studio.SwitchOption {
            title: "Goth Corners"
            description: "Apply gothic-style corner cutouts to the bar"
            prefField: barKey + ".gothCorners"
        }
        Studio.SwitchOption {
            title: "Merged Layout"
            description: "Merge all modules into a single continuous layout"
            prefField: barKey + ".merged"
        }
    }

    Studio.Card {
        Studio.Label {
            text: "Bar Rounding & Size"
            font.pixelSize: Metrics.fontSize(20)
            font.bold: true
        }

        NumberStepper {
            label: "Bar Density"
            prefField: barKey + ".density"
            description: "Modify the bar's density"
            minimum: 40
            maximum: 128
        }
        NumberStepper {
            label: "Bar Radius"
            prefField: barKey + ".radius"
            description: "Modify the bar's radius"
            minimum: 10
            maximum: 128
        }
        NumberStepper {
            label: "Module Container Radius"
            prefField: barKey + ".modules.radius"
            description: "Modify the bar's module.radius"
            minimum: 10
            maximum: 128
        }
        NumberStepper {
            label: "Module Height"
            prefField: barKey + ".modules.height"
            description: "Modify the bar's module.height"
            minimum: 10
            maximum: 128
        }
        NumberStepper {
            label: "Workspace Indicators"
            prefField: barKey + ".modules.workspaces.workspaceIndicators"
            description: "Adjust how many workspace indicators to show."
            minimum: 1
            maximum: 10
        }
    }

    Studio.Card {
        Studio.Label {
            text: "Bar Modules"
            font.pixelSize: Metrics.fontSize(20)
            font.bold: true
        }

        Studio.Label {
            text: "Workspaces"
            font.pixelSize: Metrics.fontSize(18)
            font.bold: true
        }
        Studio.SwitchOption {
            title: "Enabled"
            description: "Show workspace indicator module"
            prefField: barKey + ".modules.workspaces.enabled"
        }
        Studio.SwitchOption {
            title: "Show App Icons"
            description: "Display application icons in workspace indicators"
            prefField: barKey + ".modules.workspaces.showAppIcons"
            enabled: !selectedBar.modules?.workspaces?.showJapaneseNumbers && Compositor.require("hyprland")
            opacity: !selectedBar.modules?.workspaces?.showJapaneseNumbers && Compositor.require("hyprland") ? 1 : 0.8
        }
        Studio.SwitchOption {
            title: "Show Japanese Numbers"
            description: "Use Japanese-style numbers instead of standard numerals"
            prefField: barKey + ".modules.workspaces.showJapaneseNumbers"
            enabled: !selectedBar.modules?.workspaces?.showAppIcons
            opacity: !selectedBar.modules?.workspaces?.showAppIcons ? 1 : 0.8
        }

        Studio.Label {
            text: "Status Icons"
            font.pixelSize: Metrics.fontSize(18)
            font.bold: true
        }
        Studio.SwitchOption {
            title: "Enabled"
            description: "Show status icons module (wifi, bluetooth)"
            prefField: barKey + ".modules.statusIcons.enabled"
        }
        Studio.SwitchOption {
            title: "Show Wifi Status"
            description: "Display wifi connection status and signal strength"
            prefField: barKey + ".modules.statusIcons.networkStatusEnabled"
        }
        Studio.SwitchOption {
            title: "Show Bluetooth Status"
            description: "Display bluetooth connection status"
            prefField: barKey + ".modules.statusIcons.bluetoothStatusEnabled"
        }

        Studio.Label {
            text: "System Stats"
            font.pixelSize: Metrics.fontSize(18)
            font.bold: true
        }
        Studio.SwitchOption {
            title: "Enabled"
            description: "Show system resource monitoring module"
            prefField: barKey + ".modules.systemUsage.enabled"
        }
        Studio.SwitchOption {
            title: "Show Cpu Usage Stats"
            description: "Display CPU usage percentage and load"
            prefField: barKey + ".modules.systemUsage.cpuStatsEnabled"
        }
        Studio.SwitchOption {
            title: "Show Memory Usage Stats"
            description: "Display RAM usage and available memory"
            prefField: barKey + ".modules.systemUsage.memoryStatsEnabled"
        }
        Studio.SwitchOption {
            title: "Show Cpu Temperature Stats"
            description: "Display CPU temperature readings"
            prefField: barKey + ".modules.systemUsage.tempStatsEnabled"
        }
    }
}
