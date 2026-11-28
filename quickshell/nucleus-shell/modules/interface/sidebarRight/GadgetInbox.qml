import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.config
import qs.services
import qs.modules.components
import "../settings/studio" as Studio

Item {
    id: root
    RowLayout {
        id: header; width: parent.width; height: 40
        Studio.Label { Layout.fillWidth: true; text: "Inbox"; font.pixelSize: 13; font.weight: Font.DemiBold }
        Studio.Label { text: NotifServer.history.length + " notifications"; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
        Studio.Button {
            implicitWidth: 38; implicitHeight: 36; icon: "clear_all"; secondary: true
            tooltipText: "Clear all"
            onClicked: { for (const entry of NotifServer.data.slice()) entry?.notification?.dismiss(); }
        }
    }
    ListView {
        id: list
        anchors { top: header.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; topMargin: 10 }
        model: NotifServer.history
        clip: true; spacing: 10; boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        delegate: Rectangle {
            required property var modelData
            width: list.width; implicitHeight: body.implicitHeight + 28
            radius: 19; color: GlassStyle.tint(Appearance.darkmode ? "#313244" : "#ffffff", 0.46)
            border.width: 1; border.color: GlassStyle.edge
            ColumnLayout {
                id: body; x: 14; y: 14; width: parent.width - 28; spacing: 8
                RowLayout {
                    Layout.fillWidth: true
                    Studio.Label { Layout.fillWidth: true; text: modelData.appName || "Notifications"; font.pixelSize: 10; color: Appearance.m3colors.m3primary; elide: Text.ElideRight }
                    Studio.Label { text: Qt.formatTime(modelData.time, "HH:mm"); font.pixelSize: 9; color: Appearance.m3colors.m3onSurfaceVariant }
                    Studio.Button { implicitWidth: 28; implicitHeight: 28; icon: "close"; iconSize: 15; secondary: true; onClicked: modelData.notification.dismiss() }
                }
                Studio.Label { Layout.fillWidth: true; text: modelData.summary || ""; font.pixelSize: 13; font.weight: Font.DemiBold; wrapMode: Text.WordWrap }
                Studio.Label { Layout.fillWidth: true; text: String(modelData.body || "").replace(/<[^>]*>/g, ""); visible: text !== ""; font.pixelSize: 11; wrapMode: Text.WordWrap; maximumLineCount: 5; elide: Text.ElideRight; color: Appearance.m3colors.m3onSurfaceVariant }
                Flow {
                    Layout.fillWidth: true; spacing: 6
                    Repeater {
                        model: modelData.actions || []
                        Studio.Button { required property var modelData; text: modelData.text; implicitHeight: 32; onClicked: modelData.invoke() }
                    }
                }
            }
        }
        Column {
            anchors.centerIn: parent; spacing: 12; visible: NotifServer.history.length === 0
            MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; icon: "notifications_none"; iconSize: 42; color: Appearance.m3colors.m3primary }
            Studio.Label { anchors.horizontalCenter: parent.horizontalCenter; text: "You're all caught up."; font.pixelSize: 15; color: Appearance.m3colors.m3onSurfaceVariant }
        }
    }
}
