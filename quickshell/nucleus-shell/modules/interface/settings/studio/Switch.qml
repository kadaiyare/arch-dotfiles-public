import QtQuick
import QtQuick.Controls as Controls
import qs.config

Controls.Switch {
    id: root
    implicitWidth: 48; implicitHeight: 30
    padding: 0
    Accessible.name: text
    indicator: Rectangle {
        width: 46; height: 28; radius: 14
        color: root.checked ? Appearance.m3colors.m3primary : GlassStyle.tint(Appearance.m3colors.m3onSurface, 0.12)
        border.width: 1; border.color: root.checked ? "transparent" : GlassStyle.tint(Appearance.m3colors.m3onSurface, 0.10)
        Rectangle {
            x: root.checked ? 22 : 4; y: 4; width: 20; height: 20; radius: 10; color: "#ffffff"
            Behavior on x { enabled: Config.runtime.appearance.animations.enabled; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
    }
}
