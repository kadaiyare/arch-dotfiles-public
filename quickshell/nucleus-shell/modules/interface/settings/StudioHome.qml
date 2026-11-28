import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import "studio" as Studio

Studio.Page {
    title: "Overview"
    description: "Appearance, sound and connections in one place."
    symbol: "space_dashboard"
    Studio.Card {
        Item {
            Layout.fillWidth: true; implicitHeight: 176
            ColumnLayout {
                anchors { left: parent.left; right: hero.left; top: parent.top; bottom: parent.bottom; rightMargin: 22 }
                spacing: 10
                Studio.Label { text: "FROST STUDIO"; font.pixelSize: 10; font.letterSpacing: 2; color: Appearance.m3colors.m3primary }
                Studio.Label { text: Appearance.darkmode ? "Dark glass" : "Light glass"; font.pixelSize: 23; font.weight: Font.DemiBold }
                Studio.Label { text: "Catppuccin " + (Appearance.darkmode ? "Mocha" : "Latte") + " / Lavender"; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
                Studio.Button { text: "Customize glass"; icon: "tune"; onClicked: GlassGadget.settingsIndex = 14 }
            }
            Studio.GlassPreview { id: hero; width: 290; height: 176; anchors.right: parent.right }
        }
    }
    GridLayout {
        width: parent.width; columns: 2; columnSpacing: 12; rowSpacing: 12
        Studio.JumpCard { objectName: "studio-home-appearance"; Layout.fillWidth: true; text: "Appearance"; symbol: "palette"; detail: "Themes and colors"; onClicked: GlassGadget.settingsIndex = 3 }
        Studio.JumpCard { objectName: "studio-home-audio"; Layout.fillWidth: true; text: "Sound"; symbol: "volume_up"; detail: GlassGadget.deviceLabel(Volume.defaultSink?.description) || "Choose an output device"; onClicked: GlassGadget.settingsIndex = 2 }
        Studio.JumpCard { objectName: "studio-home-network"; Layout.fillWidth: true; text: "Network"; symbol: Network.icon; detail: Network.label + " / " + Network.status; onClicked: GlassGadget.settingsIndex = 17 }
        Studio.JumpCard { objectName: "studio-home-wallpaper"; Layout.fillWidth: true; text: "Workspaces"; symbol: "wallpaper"; detail: "Wallpaper for each workspace"; onClicked: GlassGadget.settingsIndex = 16 }
    }
    Studio.Card {
        Studio.PreferenceRow { title: "Notifications"; detail: Config.runtime.notifications.doNotDisturb ? "Do not disturb is on" : "Delivered to your handset"; valueText: NotifServer.history.length + " notifications"; Studio.Button { text: "Configure"; secondary: true; onClicked: GlassGadget.settingsIndex = 8 } }
    }
}
