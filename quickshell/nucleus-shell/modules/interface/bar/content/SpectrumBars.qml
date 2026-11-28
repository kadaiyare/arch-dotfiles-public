import QtQuick
import qs.config
import qs.services

Item {
    id: root
    property bool mirrored: false
    readonly property bool active: LumaSpectrum.shouldRun && LumaSpectrum.running && LumaSpectrum.hasFrames
    readonly property real unitScale: Math.max(0.8, Config.runtime.appearance.font.scale)
    readonly property color lavender: Appearance.darkmode ? "#b4befe" : "#7287fd"

    width: active ? 109 * unitScale : 0
    height: 32 * unitScale
    opacity: active ? 1 : 0
    clip: true
    // Two equal wings keep the date/time exactly at the screen centre.
    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 220 } }

    Row {
        width: 109 * root.unitScale
        height: parent.height
        spacing: 3 * root.unitScale
        Repeater {
            model: 16
            Rectangle {
                required property int index
                readonly property int band: root.mirrored ? 15 - index : index
                readonly property real level: LumaSpectrum.levels[band] ?? 0
                width: 4 * root.unitScale
                height: (3 + 27 * level) * root.unitScale
                anchors.verticalCenter: parent.verticalCenter
                radius: width / 2
                color: root.lavender
                opacity: 0.96 - band * 0.012
                antialiasing: true
                Behavior on height {
                    NumberAnimation { duration: 35; easing.type: Easing.OutQuad }
                }
            }
        }
    }
}
