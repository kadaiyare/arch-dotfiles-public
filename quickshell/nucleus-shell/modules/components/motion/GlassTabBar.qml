import QtQuick
import QtQuick.Controls
import qs.config
import qs.modules.components

Item {
    id: root
    required property var tabs
    required property string selectedKey
    readonly property int selectedIndex: Math.max(0, tabs.findIndex(tab => tab.key === selectedKey))
    readonly property real tabWidth: (width - 8) / Math.max(1, tabs.length)
    signal activated(string key)
    implicitHeight: 42
    Rectangle { anchors.fill: parent; radius: 12; color: GlassStyle.tint(Appearance.m3colors.m3onSurface, 0.045) }
    Rectangle {
        x: 4 + root.selectedIndex * root.tabWidth
        y: 4
        width: root.tabWidth
        height: root.height - 8
        radius: 9
        color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.18)
        border.width: 1
        border.color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.18)
        Behavior on x {
            enabled: Config.runtime.appearance.animations.enabled
            NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 0.55 }
        }
        Behavior on width {
            enabled: Config.runtime.appearance.animations.enabled
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }
    Row {
        x: 4; y: 4
        Repeater {
            model: root.tabs
            delegate: ToolButton {
                id: tab
                required property var modelData
                required property int index
                width: root.tabWidth
                height: root.height - 8
                hoverEnabled: true
                Accessible.name: modelData.label
                scale: Config.runtime.appearance.animations.enabled && down ? 0.96 : 1
                Behavior on scale {
                    enabled: Config.runtime.appearance.animations.enabled
                    NumberAnimation { duration: tab.down ? 65 : 190; easing.type: Easing.OutBack; easing.overshoot: 0.7 }
                }
                background: Rectangle {
                    radius: 9
                    color: GlassStyle.tint(Appearance.m3colors.m3primary, tab.hovered ? 0.06 : 0)
                    border.width: tab.activeFocus ? 1 : 0
                    border.color: Appearance.m3colors.m3primary
                }
                contentItem: StyledText {
                    text: tab.modelData.label
                    textFormat: Text.PlainText
                    font.pixelSize: 13
                    font.weight: root.selectedIndex === tab.index ? Font.DemiBold : Font.Normal
                    color: root.selectedIndex === tab.index ? Appearance.m3colors.m3primary : Appearance.m3colors.m3onSurfaceVariant
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    animate: false
                }
                onClicked: { hoverIntent.stop(); root.activated(modelData.key); }
                HoverIntent {
                    id: hoverIntent
                    hovered: tab.hovered && (tab.modelData.hover ?? false)
                    onTriggered: root.activated(tab.modelData.key)
                }
            }
        }
    }
}
