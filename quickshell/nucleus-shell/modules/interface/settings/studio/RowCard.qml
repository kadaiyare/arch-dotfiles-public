import QtQuick
import QtQuick.Layouts
import qs.config

Item {
    id: root
    width: parent ? parent.width : 600
    Layout.fillWidth: true
    implicitHeight: contents.implicitHeight + padding * 2
    property int cardMargin: 0
    property int cardSpacing: 12
    property int padding: cardMargin
    property alias radius: plate.radius
    default property alias content: contents.data
    Rectangle { id: plate; anchors.fill: parent; radius: 18; color: "transparent" }
    RowLayout { id: contents; anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.padding } spacing: root.cardSpacing }
}
