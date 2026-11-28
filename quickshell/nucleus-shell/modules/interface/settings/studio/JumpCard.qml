import QtQuick
import QtQuick.Controls as Controls
import qs.config
import qs.modules.components

Controls.Button {
    id: root
    property string symbol: "tune"
    property string detail: ""
    implicitHeight: 104; implicitWidth: 210
    hoverEnabled: true
    background: Rectangle {
        radius: 22
        color: GlassStyle.tint(Appearance.m3colors.m3primary, root.hovered ? 0.16 : 0.07)
        border.width: 1; border.color: root.activeFocus ? Appearance.m3colors.m3primary : GlassStyle.edge
    }
    contentItem: Item {
        MaterialSymbol { x: 12; y: 10; icon: root.symbol; iconSize: 25; color: Appearance.m3colors.m3primary }
        MaterialSymbol { anchors.right: parent.right; anchors.rightMargin: 10; y: 12; icon: "arrow_outward"; iconSize: 17; color: Appearance.m3colors.m3onSurfaceVariant }
        Label { x: 12; y: 43; text: root.text; font.pixelSize: 14; font.weight: Font.DemiBold }
        Label { x: 12; y: 66; width: parent.width - 24; text: root.detail; font.pixelSize: 10; elide: Text.ElideRight; color: Appearance.m3colors.m3onSurfaceVariant }
    }
}
