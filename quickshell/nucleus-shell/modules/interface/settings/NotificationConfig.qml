import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import "studio" as Studio
import "../sidebarRight" as Handset

Studio.Page {
    title: "Notifications"
    description: "Manage notifications and on-screen indicators."
    symbol: "notifications"
    Studio.Card {
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                Layout.fillWidth: true; spacing: 8
                Studio.Label { text: Config.runtime.notifications.doNotDisturb ? "Do not disturb" : "Stay up to date"; font.pixelSize: 23; font.weight: Font.DemiBold }
                Studio.Label { text: "New notifications appear on your handset."; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
            }
            Studio.Button { text: "Send test notification"; icon: "send"; secondary: true; onClicked: Quickshell.execDetached(["notify-send", "--app-name=Frost", "Frost notification", "Your test notification has arrived."] ) }
        }
        Studio.SwitchOption { title: "Enable notifications"; prefField: "notifications.enabled" }
        Studio.SwitchOption { title: "Do not disturb"; description: "Keep notifications in your inbox without pop-ups"; prefField: "notifications.doNotDisturb" }
    }
    Studio.Card {
        Handset.GadgetInbox { Layout.fillWidth: true; Layout.preferredHeight: 270 }
    }
    Studio.Card {
        Studio.Label { text: "On-screen indicators"; font.pixelSize: 17; font.weight: Font.DemiBold }
        Studio.SwitchOption { title: "Enable indicators"; description: "Show feedback when volume or brightness changes"; prefField: "overlays.enabled" }
        Studio.SwitchOption { title: "Volume indicator"; prefField: "overlays.volumeOverlayEnabled" }
        Studio.SwitchOption { title: "Brightness indicator"; prefField: "overlays.brightnessOverlayEnabled" }
    }
}
