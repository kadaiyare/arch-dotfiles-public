import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import qs.config
import qs.services
import qs.modules.components
import "studio" as Studio

Studio.Page {
    title: "Appearance"
    description: "Choose a light or dark appearance."
    symbol: "palette"
    Studio.Card {
        Studio.Label { text: "Theme"; font.pixelSize: 16; font.weight: Font.DemiBold }
        GridLayout {
            Layout.fillWidth: true; columns: 2; columnSpacing: 14
            Repeater {
                model: [{mode:"light",name:"Latte",detail:"Light / Frosted glass",base:"#e6e9ef",panel:"#ffffff",ink:"#4c4f69",accent:"#7287fd"},{mode:"dark",name:"Mocha",detail:"Dark / Frosted glass",base:"#181825",panel:"#313244",ink:"#cdd6f4",accent:"#b4befe"}]
                Controls.Button {
                    id: theme
                    required property var modelData
                    objectName: "studio-theme-" + modelData.mode
                    Layout.fillWidth: true; implicitHeight: 178
                    enabled: !SystemTheme.busy
                    hoverEnabled: true
                    readonly property bool selected: Config.runtime.appearance.theme === modelData.mode
                    background: Rectangle {
                        radius: 23; color: theme.modelData.base
                        border.width: theme.selected ? 2 : 1
                        border.color: theme.selected ? Appearance.m3colors.m3primary : GlassStyle.edge
                    }
                    contentItem: Item {
                        Rectangle { x: 12; y: 10; width: parent.width - 24; height: 24; radius: 10; color: theme.modelData.panel; opacity: 0.8; Studio.Label { anchors.centerIn: parent; text: "10:24"; font.pixelSize: 9; color: theme.modelData.ink } }
                        Rectangle {
                            x: 12; y: 42; width: parent.width * 0.57; height: 62; radius: 14; color: theme.modelData.panel; opacity: 0.85
                            Rectangle { x: 12; y: 15; width: parent.width * 0.65; height: 5; radius: 3; color: theme.modelData.accent }
                            Rectangle { x: 12; y: 30; width: parent.width * 0.46; height: 4; radius: 2; color: theme.modelData.ink; opacity: 0.25 }
                            Rectangle { x: 12; y: 43; width: parent.width * 0.57; height: 4; radius: 2; color: theme.modelData.ink; opacity: 0.15 }
                        }
                        Rectangle { x: parent.width * 0.68; y: 42; width: parent.width * 0.25 - 8; height: 62; radius: 14; color: theme.modelData.panel; MaterialSymbol { anchors.centerIn: parent; icon: theme.modelData.mode === "light" ? "light_mode" : "dark_mode"; iconSize: 25; color: theme.modelData.accent } }
                        Studio.Label { x: 14; y: 119; text: theme.modelData.name; font.pixelSize: 18; font.weight: Font.DemiBold; color: theme.modelData.ink }
                        Studio.Label { x: 14; y: 145; text: theme.modelData.detail; font.pixelSize: 10; color: theme.modelData.ink; opacity: 0.7 }
                        MaterialSymbol { anchors.right: parent.right; anchors.rightMargin: 14; y: 122; icon: "check_circle"; iconSize: 24; visible: theme.selected; color: theme.modelData.accent }
                    }
                    onClicked: SystemTheme.setMode(modelData.mode)
                }
            }
        }
        Studio.Label { Layout.fillWidth: true; text: SystemTheme.error ? "Could not switch theme." : (SystemTheme.busy ? "Updating app themes..." : "Also applies to foot, Zed and other supported apps."); font.pixelSize: 11; wrapMode: Text.WordWrap; color: Appearance.m3colors.m3onSurfaceVariant }
    }
    Studio.Card {
        RowLayout {
            Layout.fillWidth: true
            Studio.Label { text: "Palette"; font.pixelSize: 16; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            Studio.Label { text: "LAVENDER"; font.pixelSize: 10; font.letterSpacing: 1.5; color: Appearance.m3colors.m3primary }
        }
        RowLayout {
            Layout.fillWidth: true; spacing: 10
            Repeater {
                model: Appearance.darkmode ? ["#b4befe","#cba6f7","#89b4fa","#94e2d5","#a6e3a1","#f9e2af","#fab387","#f38ba8"] : ["#7287fd","#8839ef","#1e66f5","#179299","#40a02b","#df8e1d","#fe640b","#ea76cb"]
                Rectangle { required property string modelData; Layout.fillWidth: true; implicitHeight: 34; radius: 12; color: modelData }
            }
        }
        Studio.Label { text: "A consistent palette across your desktop and apps."; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
    }
    Studio.Card {
        Studio.SwitchOption { title: "Animations"; description: "Animate transitions"; prefField: "appearance.animations.enabled" }
        Studio.PreferenceRow { title: "Glass and controls"; detail: "Opacity, refraction, handset size and motion"; Studio.Button { text: "Customize"; icon: "blur_on"; onClicked: GlassGadget.settingsIndex = 14 } }
    }
}
