import QtQuick
import QtQuick.Controls
import qs.config
import qs.modules.components

ToolButton {
    id: root
    objectName: "glass-" + symbol
    property string symbol
    property bool selected: false
    implicitWidth: 36
    implicitHeight: 36
    Accessible.name: text || symbol
    scale: down ? 0.9 : 1
    Behavior on scale { enabled: Config.runtime.appearance.animations.enabled; NumberAnimation { duration: 170; easing.type: Easing.OutBack; easing.overshoot: 0.6 } }
    background: Rectangle {
        radius: height / 2
        color: GlassStyle.tint(Appearance.m3colors.m3primary, root.selected ? 0.18 : root.hovered ? 0.10 : 0.04)
        border.width: root.activeFocus ? 1 : 0
        border.color: Appearance.m3colors.m3primary
    }
    contentItem: MaterialSymbol { icon: root.symbol; iconSize: 21; color: Appearance.m3colors.m3onSurface; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
