import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.components
import qs.services

Item {
    id: root
    implicitWidth: 28
    implicitHeight: ConfigResolver.bar(screen?.name ?? "").modules.height

    MaterialSymbol {
        anchors.centerIn: parent
        icon: "monitor_heart"
        iconSize: 20
        color: Appearance.m3colors.m3onSurface
    }

    HoverHandler { id: hover }

    // A separate layer surface lets all rows extend below the bar.
    StyledPopout {
        hoverTarget: hover
        hoverDelay: 350
        hCenterOnItem: true
        interactable: true

        Component {
            GridLayout {
                Layout.preferredWidth: Math.max(280 * Metrics.fontScale, implicitWidth)
                columns: 2
                columnSpacing: Metrics.spacing(20)
                rowSpacing: Metrics.spacing(8)

                StyledText {
                    text: "CPU"
                    color: Appearance.m3colors.m3onSurfaceVariant
                }
                StyledText {
                    text: SystemDetails.cpuLoad
                    color: Appearance.m3colors.m3onSurface
                    animate: false
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                }

                StyledText {
                    text: "メモリ"
                    color: Appearance.m3colors.m3onSurfaceVariant
                }
                StyledText {
                    text: SystemDetails.ramUsage
                    color: Appearance.m3colors.m3onSurface
                    animate: false
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                }

                StyledText {
                    text: "温度"
                    color: Appearance.m3colors.m3onSurfaceVariant
                }
                StyledText {
                    text: SystemDetails.cpuTemp
                    color: Appearance.m3colors.m3onSurface
                    animate: false
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }
}
