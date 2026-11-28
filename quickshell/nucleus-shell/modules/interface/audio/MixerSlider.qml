import QtQuick
import QtQuick.Controls
import qs.config

Slider {
    id: root
    implicitWidth: 200
    implicitHeight: 30
    from: 0
    to: 1
    stepSize: 0.01
    wheelEnabled: true
    background: Rectangle {
        x: root.leftPadding
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: root.availableWidth
        height: 6
        radius: 3
        color: GlassStyle.tint(Appearance.m3colors.m3onSurface, 0.12)
        Rectangle {
            width: parent.width * root.visualPosition
            height: parent.height
            radius: 3
            color: Appearance.m3colors.m3primary
        }
    }
    handle: Rectangle {
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + root.availableHeight / 2 - height / 2
        implicitWidth: root.pressed ? 16 : 13
        implicitHeight: width
        radius: width / 2
        color: Appearance.m3colors.m3primary
        border.width: root.activeFocus ? 2 : 1
        border.color: GlassStyle.edge
        Behavior on implicitWidth {
            enabled: Config.runtime.appearance.animations.enabled
            NumberAnimation { duration: root.pressed ? 70 : 170; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }
    }
}
