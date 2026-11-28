import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.modules.components
import "../../components/motion"

Rectangle {
    id: root
    required property var application
    property int revealOrder: 0
    opacity: entrance.progress
    transform: [
        Translate { y: entrance.offset },
        Translate {
            y: hover.hovered && Config.runtime.appearance.animations.enabled ? -1 : 0
            Behavior on y { enabled: Config.runtime.appearance.animations.enabled; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
    ]
    HoverHandler { id: hover }
    RevealMotion { id: entrance; shown: Volume.mixerOpen; order: root.revealOrder + 2 }
    readonly property real level: Volume.appVolume(application)
    readonly property bool muted: Volume.appMuted(application)
    readonly property string iconPath: application.icon ? Quickshell.iconPath(application.icon, true) : ""
    implicitHeight: 84
    radius: 12
    color: GlassStyle.tint(Appearance.m3colors.m3onSurface, hover.hovered ? 0.07 : Appearance.darkmode ? 0.06 : 0.035)
    Behavior on color { enabled: Config.runtime.appearance.animations.enabled; ColorAnimation { duration: 120 } }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 1
        RowLayout {
            Layout.fillWidth: true
            spacing: 9
            Rectangle {
                implicitWidth: 30
                implicitHeight: 30
                radius: 9
                color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.10)
                Image {
                    id: appIcon
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    source: root.iconPath
                    sourceSize.width: 22
                    sourceSize.height: 22
                    visible: status === Image.Ready
                }
                MaterialSymbol {
                    anchors.centerIn: parent
                    icon: "music_note"
                    iconSize: 20
                    visible: !appIcon.visible
                    color: Appearance.m3colors.m3primary
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                StyledText {
                    Layout.fillWidth: true
                    text: root.application.name
                    textFormat: Text.PlainText
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    animate: false
                }
                StyledText {
                    Layout.fillWidth: true
                    text: Volume.appDetail(root.application)
                    textFormat: Text.PlainText
                    font.pixelSize: 10
                    color: Appearance.m3colors.m3onSurfaceVariant
                    elide: Text.ElideRight
                    animate: false
                }
            }
            StyledText {
                text: Math.round(root.level * 100) + "%"
                font.pixelSize: 12
                color: Appearance.m3colors.m3onSurfaceVariant
                animate: false
            }
            MixerButton {
                symbol: root.muted ? "volume_off" : "volume_up"
                highlighted: root.muted
                hint: root.application.name + (root.muted ? "のミュートを解除" : "をミュート")
                onClicked: Volume.toggleAppMuted(root.application)
            }
        }
        MixerSlider {
            Layout.fillWidth: true
            value: root.level
            Accessible.name: root.application.name + "の音量"
            onMoved: Volume.setAppVolume(root.application, value)
        }
    }
}
