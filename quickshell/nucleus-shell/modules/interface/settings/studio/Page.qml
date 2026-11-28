import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.config
import qs.modules.components

Item {
    id: root
    Layout.fillWidth: true; Layout.fillHeight: true
    property string title: ""
    property string description: ""
    property string symbol: "tune"
    property bool showHeader: true
    default property alias content: sections.data
    Item {
        id: header
        anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 24; rightMargin: 24 }
        height: root.showHeader ? 86 : 0
        visible: root.showHeader
        Rectangle {
            width: 44; height: 44; y: 10; radius: 17
            color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.12)
            MaterialSymbol { anchors.centerIn: parent; icon: root.symbol; iconSize: 23; color: Appearance.m3colors.m3primary }
        }
        Label { x: 58; y: 8; text: root.title; font.pixelSize: 22; font.weight: Font.DemiBold }
        Label { x: 58; y: 43; width: parent.width - 58; text: root.description; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant; elide: Text.ElideRight }
    }
    Flickable {
        id: scroll
        anchors { top: header.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 24; rightMargin: 20 }
        clip: true; contentWidth: width; contentHeight: sections.implicitHeight + 20
        flickableDirection: Flickable.VerticalFlick; boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        Column { id: sections; width: scroll.width - 8; spacing: 16 }
    }
}
