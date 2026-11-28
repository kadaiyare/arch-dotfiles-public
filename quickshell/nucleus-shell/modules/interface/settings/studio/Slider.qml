import QtQuick
import QtQuick.Controls as Controls
import qs.config

Controls.Slider {
    id: root
    property string icon: ""
    property bool useAnim: true
    from: 0; to: 100
    implicitWidth: 180; implicitHeight: 32
    background: Rectangle {
        x: root.leftPadding; y: (root.height - height) / 2
        width: root.availableWidth; height: 7; radius: 4
        color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.11)
        Rectangle { width: root.visualPosition * parent.width; height: parent.height; radius: 4; color: Appearance.m3colors.m3primary }
    }
    handle: Rectangle {
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: (root.height - height) / 2
        width: root.pressed ? 21 : 18; height: width; radius: width / 2
        color: "#ffffff"; border.width: 2; border.color: Appearance.m3colors.m3primary
    }
}
