import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.modules.components

PanelWindow {
    id: root
    property string icon: "volume_up"
    property string title: "音量"
    property real level: 0
    property string valueText: Math.round(level * 100) + "%"
    property string position: "bottom"

    visible: false
    implicitWidth: 320
    implicitHeight: 76
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    WlrLayershell.namespace: "nucleus:osd"
    WlrLayershell.layer: WlrLayer.Overlay
    anchors.top: position.startsWith("top")
    anchors.bottom: !position.startsWith("top")
    anchors.left: position.endsWith("left")
    anchors.right: position.endsWith("right")
    margins {
        top: 64
        bottom: 64
        left: 24
        right: 24
    }
    // Display only: pointer input passes through to the application below.
    mask: Region {}

    Rectangle {
        anchors.fill: parent
        color: GlassStyle.background
        radius: 18
        border.width: 1
        border.color: GlassStyle.edge

        RowLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 14

            Rectangle {
                implicitWidth: 36
                implicitHeight: 36
                radius: 12
                color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.14)
                MaterialSymbol {
                    anchors.centerIn: parent
                    icon: root.icon
                    iconSize: 24
                    color: Appearance.m3colors.m3onSurface
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10
                RowLayout {
                    Layout.fillWidth: true
                    StyledText {
                        text: root.title
                        animate: false
                        font.pixelSize: 14
                        color: Appearance.m3colors.m3onSurface
                        Layout.fillWidth: true
                    }
                    StyledText {
                        text: root.valueText
                        animate: false
                        font.pixelSize: 14
                        color: Appearance.m3colors.m3onSurface
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 4
                    radius: 2
                    color: GlassStyle.tint(Appearance.m3colors.m3onSurface, 0.12)
                    Rectangle {
                        height: parent.height
                        width: parent.width * Math.max(0, Math.min(1, root.level))
                        radius: 2
                        color: Appearance.m3colors.m3primary
                        Behavior on width {
                            enabled: Config.runtime.appearance.animations.enabled && root.visible
                            NumberAnimation {
                                duration: Metrics.chronoDuration(100)
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
        }
    }
}
