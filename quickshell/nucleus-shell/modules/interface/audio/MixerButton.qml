import QtQuick
import QtQuick.Controls
import qs.config
import qs.modules.components

ToolButton {
    id: root
    property string symbol: "volume_up"
    property string hint: ""
    implicitWidth: 34
    implicitHeight: 34
    hoverEnabled: true
    scale: Config.runtime.appearance.animations.enabled && down ? 0.94 : 1
    Behavior on scale {
        enabled: Config.runtime.appearance.animations.enabled
        NumberAnimation { duration: root.down ? 65 : 190; easing.type: Easing.OutBack; easing.overshoot: 0.65 }
    }
    Accessible.name: hint
    ToolTip.visible: hovered && hint !== ""
    ToolTip.delay: 600
    ToolTip.text: hint
    background: Rectangle {
        radius: 10
        color: GlassStyle.tint(Appearance.m3colors.m3primary,
            root.down ? 0.22 : root.hovered || root.activeFocus || root.highlighted ? 0.13 : 0)
        border.width: root.activeFocus ? 1 : 0
        border.color: Appearance.m3colors.m3primary
        Behavior on color { enabled: Config.runtime.appearance.animations.enabled; ColorAnimation { duration: 100 } }
    }
    contentItem: MaterialSymbol {
        icon: root.symbol
        iconSize: 21
        color: root.highlighted ? Appearance.m3colors.m3primary : Appearance.m3colors.m3onSurface
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
