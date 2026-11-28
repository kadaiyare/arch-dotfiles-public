import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.services
import "studio" as Studio

Studio.Page {
    id: root
    title: "Workspaces"
    description: "Personalize your workspaces and top bar."
    symbol: "view_quilt"
    property string chosen: WorkspaceWallpapers.workspaceFor(Hyprland.focusedMonitor?.name || "") || "1"
    readonly property string display: Hyprland.focusedMonitor?.name || ""
    Studio.Card {
        ClippingRectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 220; radius: 20; color: "#c7d5ea"
            Image { anchors.fill: parent; source: WorkspaceWallpapers.pathForWorkspace(root.chosen, root.display); fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(1000, 400) }
            Rectangle {
                x: 18; y: 15; width: parent.width - 36; height: 25; radius: 12
                color: GlassStyle.tint("#ffffff", 0.66)
                Studio.Label { anchors.centerIn: parent; text: "FROST / " + root.chosen; font.pixelSize: 10; font.letterSpacing: 2 }
            }
            Rectangle {
                x: 35; y: 65; width: parent.width * 0.57; height: 130; radius: 20
                color: GlassStyle.tint(Appearance.darkmode ? "#232637" : "#ffffff", GlassGadget.preferences.tint)
                border.width: 1; border.color: GlassStyle.edge
                Studio.Label { x: 22; y: 22; text: "Your workspace"; font.pixelSize: 22; font.weight: Font.DemiBold }
                Studio.Label { x: 22; y: 65; text: "WORKSPACE " + root.chosen; font.pixelSize: 10; font.letterSpacing: 2; color: Appearance.m3colors.m3primary }
            }
        }
        RowLayout {
            Layout.fillWidth: true; spacing: 10
            Repeater {
                model: 6
                Studio.Button { required property int index; text: String(index + 1); checked: root.chosen === text; implicitWidth: 38; implicitHeight: 38; onClicked: root.chosen = text }
            }
            Item { Layout.fillWidth: true }
            Studio.Button { objectName: "studio-choose-wallpaper"; text: "Choose wallpaper"; icon: "add_photo_alternate"; onClicked: WorkspaceWallpapers.chooseWorkspace(root.chosen) }
        }
        Studio.Label { text: "Editing workspace " + root.chosen + ". Your active workspace stays the same."; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
    }
    Studio.Card {
        Studio.Label { text: "Top bar"; font.pixelSize: 17; font.weight: Font.DemiBold }
        Studio.SwitchOption { title: "Show app icons in workspaces"; description: "See which apps are open in each workspace"; prefField: "bar.modules.workspaces.showAppIcons" }
        Studio.SwitchOption { title: "Network status"; description: "Click the status icons to open quick controls"; prefField: "bar.modules.statusIcons.networkStatusEnabled" }
        Studio.SwitchOption { title: "Bluetooth status"; prefField: "bar.modules.statusIcons.bluetoothStatusEnabled" }
    }
}
