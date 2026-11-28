import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services
import qs.modules.components

ClippingRectangle {
    id: root
    implicitHeight: 176
    radius: 22; clip: true
    color: Appearance.darkmode ? "#303047" : "#dce5f3"
    Rectangle { width: parent.width * 0.7; height: 200; x: -40; y: -95; radius: 100; rotation: -25; color: Appearance.darkmode ? "#575181" : "#c8c0f4" }
    Rectangle { width: parent.width * 0.6; height: 190; x: parent.width * 0.6; y: 55; radius: 95; color: Appearance.darkmode ? "#343e69" : "#b8d8eb" }
    Rectangle {
        x: 22; y: 20; width: parent.width - 44; height: 32; radius: 16
        color: GlassStyle.tint("#ffffff", GlassGadget.preferences.tint)
        border.width: 1; border.color: "#99ffffff"
        Row { x: 14; y: 13; spacing: 6; Repeater { model: 3; Rectangle { width: 6; height: 6; radius: 3; color: Appearance.m3colors.m3primary } } }
        Label { anchors.centerIn: parent; text: "10:24"; font.pixelSize: 10 }
    }
    Rectangle {
        x: 22; y: 64; width: parent.width * 0.56; height: 92; radius: 19
        color: GlassStyle.tint(Appearance.darkmode ? "#232637" : "#ffffff", GlassGadget.preferences.tint)
        border.width: 1; border.color: GlassStyle.edge
        Label { x: 16; y: 13; text: "Frost / " + (Appearance.darkmode ? "Mocha" : "Latte"); font.pixelSize: 14; font.weight: Font.DemiBold }
        Row { x: 16; y: 48; spacing: 8; Repeater { model: ["#7287fd", "#8839ef", "#1e66f5", "#179299"]; Rectangle { required property string modelData; width: 22; height: 22; radius: 8; color: modelData } } }
    }
    Rectangle {
        x: parent.width * 0.66; y: 64; width: parent.width * 0.25; height: 92; radius: 19
        color: GlassStyle.tint("#ffffff", GlassGadget.preferences.tint)
        border.width: 1; border.color: GlassStyle.edge
        MaterialSymbol { anchors.centerIn: parent; icon: "blur_on"; iconSize: 36; color: Appearance.m3colors.m3primary }
    }
}
