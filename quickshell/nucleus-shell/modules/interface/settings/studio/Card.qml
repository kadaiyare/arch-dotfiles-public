import QtQuick
import QtQuick.Layouts
import qs.config

Item {
    id: root
    width: parent ? parent.width : 600
    Layout.fillWidth: true
    implicitHeight: contents.implicitHeight + verticalPadding
    property alias color: plate.color
    property alias radius: plate.radius
    property int cardMargin: 18
    property int cardSpacing: 14
    property int verticalPadding: cardMargin * 2
    property bool useAnims: true
    default property alias content: contents.data
    Rectangle {
        id: plate; anchors.fill: parent; radius: 24
        color: GlassStyle.tint(Appearance.darkmode ? "#313244" : "#ffffff", Appearance.darkmode ? 0.66 : 0.52)
        border.width: 1; border.color: GlassStyle.edge
        Rectangle { x: 20; y: 1; width: parent.width - 40; height: 1; color: "#66ffffff" }
    }
    ColumnLayout {
        id: contents; anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.cardMargin }
        spacing: root.cardSpacing
    }
}
