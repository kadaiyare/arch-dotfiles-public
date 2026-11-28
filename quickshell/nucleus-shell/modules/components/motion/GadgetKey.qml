import QtQuick
import QtQuick.Controls
import qs.config
import qs.modules.components

Button {
    id: root
    objectName: "gadget-" + symbol
    property string symbol: ""
    property string detail: ""
    property bool selected: false
    property bool compact: false
    implicitWidth: compact ? 44 : 160
    implicitHeight: compact ? 44 : 88
    Accessible.name: text || symbol
    hoverEnabled: true
    scale: down ? 0.95 : 1
    transform: Translate { y: root.down ? 2 : 0 }
    Behavior on scale { enabled: Config.runtime.appearance.animations.enabled; NumberAnimation { duration: 160; easing.type: Easing.OutBack; easing.overshoot: 0.7 } }
    background: Rectangle {
        radius: root.compact ? 16 : 23
        color: root.selected ? GlassStyle.tint(Appearance.m3colors.m3primary, 0.20)
            : GlassStyle.tint(Appearance.darkmode ? "#313244" : "#ffffff", root.hovered ? 0.60 : 0.35)
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Appearance.m3colors.m3primary : GlassStyle.edge
        Rectangle { x: 12; y: 1; width: parent.width - 24; height: 1; color: "#80ffffff" }
    }
    contentItem: Item {
        MaterialSymbol {
            x: root.compact ? (parent.width - width) / 2 : 14
            y: root.compact ? (parent.height - height) / 2 : 8
            icon: root.symbol; iconSize: root.compact ? 21 : 25
            color: root.selected ? Appearance.m3colors.m3primary : Appearance.m3colors.m3onSurface
        }
        StyledText { font.family: "Noto Sans";
            visible: !root.compact; x: 14; y: 39; width: parent.width - 28
            text: root.text; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; animate: false
            color: Appearance.m3colors.m3onSurface
        }
        StyledText { font.family: "Noto Sans";
            visible: !root.compact; x: 14; y: 57; width: parent.width - 28
            text: root.detail; font.pixelSize: 10; elide: Text.ElideRight; animate: false
            color: Appearance.m3colors.m3onSurfaceVariant
        }
    }
}
