import QtQuick
import QtQuick.Layouts
import qs.config

RowLayout {
    id: root
    width: parent ? parent.width : 600
    Layout.fillWidth: true
    property string title: ""
    property string detail: ""
    property string valueText: ""
    spacing: 18
    ColumnLayout {
        Layout.fillWidth: true; spacing: 4
        Label { Layout.fillWidth: true; text: root.title; font.weight: Font.Medium; wrapMode: Text.WordWrap }
        Label { Layout.fillWidth: true; visible: text !== ""; text: root.detail; font.pixelSize: 10; color: Appearance.m3colors.m3onSurfaceVariant; wrapMode: Text.WordWrap }
    }
    Label { visible: text !== ""; text: root.valueText; font.pixelSize: 11; color: Appearance.m3colors.m3primary }
}
