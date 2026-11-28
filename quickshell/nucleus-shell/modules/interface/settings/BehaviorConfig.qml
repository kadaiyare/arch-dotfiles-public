import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import "studio" as Studio

Studio.Page {
    title: "Controls & motion"
    description: "Quick controls on the right. Settings in the center."
    symbol: "gesture"
    Studio.Card {
        Item {
            Layout.fillWidth: true; implicitHeight: 150
            Rectangle { anchors.fill: parent; radius: 20; color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.07) }
            Rectangle {
                x: 20; y: 17; width: parent.width - 40; height: 18; radius: 9; color: GlassStyle.tint("#ffffff", 0.66)
            }
            Rectangle {
                anchors.right: parent.right; anchors.rightMargin: 24; anchors.bottom: parent.bottom; anchors.bottomMargin: 12
                width: 45 + (GlassGadget.preferences.width - 320) * 0.18; height: 86 + (GlassGadget.preferences.height - 640) * 0.15
                radius: 12; color: GlassStyle.tint("#ffffff", 0.70); border.width: 1; border.color: Appearance.m3colors.m3primary
            }
            Studio.Label { x: 30; y: 65; text: "Quick access on the right"; font.pixelSize: 20; font.weight: Font.DemiBold }
            Studio.Label { x: 30; y: 102; text: "Settings expand in the center."; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
        }
        Studio.PreferenceRow { title: "Handset width"; valueText: GlassGadget.preferences.width + " px"; Studio.Slider { objectName: "studio-handset-width"; Layout.preferredWidth: 240; from: 320; to: 440; stepSize: 4; value: GlassGadget.preferences.width; onMoved: GlassGadget.updatePreference("width", Math.round(value)) } }
        Studio.PreferenceRow { title: "Handset height"; valueText: GlassGadget.preferences.height + " px"; Studio.Slider { Layout.preferredWidth: 240; from: 640; to: 850; stepSize: 10; value: GlassGadget.preferences.height; onMoved: GlassGadget.updatePreference("height", Math.round(value)) } }
    }
    Studio.Card {
        Studio.Label { text: "Motion"; font.pixelSize: 17; font.weight: Font.DemiBold }
        Studio.SwitchOption { title: "Enable animations"; description: "Turn off for instant transitions"; prefField: "appearance.animations.enabled" }
        Studio.PreferenceRow { title: "Opening duration"; detail: "Lower values respond faster"; valueText: GlassGadget.preferences.openDuration + " ms"; Studio.Slider { Layout.preferredWidth: 240; from: 180; to: 650; stepSize: 10; value: GlassGadget.preferences.openDuration; onMoved: GlassGadget.updatePreference("openDuration", Math.round(value)) } }
        Studio.PreferenceRow { title: "Rotation duration"; valueText: GlassGadget.preferences.rotationDuration + " ms"; Studio.Slider { Layout.preferredWidth: 240; from: 200; to: 700; stepSize: 10; value: GlassGadget.preferences.rotationDuration; onMoved: GlassGadget.updatePreference("rotationDuration", Math.round(value)) } }
    }
}
