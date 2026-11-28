import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.config
import qs.services
import qs.modules.components
import "../../components/motion"
import "content"

Flickable {
    id: root
    clip: true
    contentWidth: width
    contentHeight: body.implicitHeight + 8
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick
    ColumnLayout {
        id: body
        width: root.width
        spacing: 14
        Item {
            Layout.fillWidth: true
            implicitHeight: 72
            Column {
                spacing: 0
                StyledText { font.family: "Noto Sans"; text: Qt.formatDateTime(Time.date, "HH:mm"); font.pixelSize: 40; font.weight: Font.Light; animate: false; color: Appearance.m3colors.m3onSurface }
                StyledText { font.family: "Noto Sans"; text: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][Time.date.getDay()] + ", " + ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][Time.date.getMonth()] + " " + Time.date.getDate(); font.pixelSize: 12; animate: false; color: Appearance.m3colors.m3onSurfaceVariant }
            }
            Rectangle {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                width: 60; height: 60; radius: 22; color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.12)
                MaterialSymbol { anchors.centerIn: parent; icon: "blur_on"; iconSize: 32; color: Appearance.m3colors.m3primary }
            }
        }
        GridLayout {
            Layout.fillWidth: true; columns: 2; rowSpacing: 10; columnSpacing: 10
            GadgetKey { Layout.fillWidth: true; symbol: Network.icon; text: Network.label; detail: Network.status; selected: Network.wifiEnabled; onClicked: Network.toggleWifi() }
            GadgetKey { Layout.fillWidth: true; symbol: Bluetooth.icon; text: "Bluetooth"; detail: Bluetooth.activeDevice?.name || (Bluetooth.defaultAdapter?.enabled ? "On" : "Off"); selected: Bluetooth.defaultAdapter?.enabled ?? false; onClicked: { if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled; } }
            GadgetKey { Layout.fillWidth: true; symbol: "do_not_disturb_on"; text: "Do not disturb"; detail: Config.runtime.notifications.doNotDisturb ? "Enabled" : "Receive notifications"; selected: Config.runtime.notifications.doNotDisturb; onClicked: Config.updateKey("notifications.doNotDisturb", !Config.runtime.notifications.doNotDisturb) }
            GadgetKey { Layout.fillWidth: true; symbol: Appearance.darkmode ? "dark_mode" : "light_mode"; text: Appearance.darkmode ? "Mocha" : "Latte"; detail: "Switch theme"; selected: !Appearance.darkmode; onClicked: SystemTheme.toggle() }
        }
        Rectangle {
            Layout.fillWidth: true; implicitHeight: 120; radius: 24; color: GlassStyle.tint("#ffffff", Appearance.darkmode ? 0.06 : 0.32); border.width: 1; border.color: GlassStyle.edge
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 14; spacing: 2
                RowLayout {
                    GadgetKey { compact: true; symbol: Volume.muted ? "volume_off" : "volume_up"; text: "Mute"; onClicked: Volume.toggleMuted() }
                    VolumeSlider { Layout.fillWidth: true }
                    StyledText { font.family: "Noto Sans"; text: Math.round(Volume.volume * 100) + "%"; Layout.preferredWidth: 36; horizontalAlignment: Text.AlignRight; font.pixelSize: 11; animate: false }
                }
                RowLayout {
                    MaterialSymbol { icon: "brightness_6"; iconSize: 22; Layout.preferredWidth: 44; horizontalAlignment: Text.AlignHCenter; color: Appearance.m3colors.m3onSurface }
                    BrightnessSlider { id: brightness; Layout.fillWidth: true }
                    StyledText { font.family: "Noto Sans"; text: Math.round(brightness.level) + "%"; Layout.preferredWidth: 36; horizontalAlignment: Text.AlignRight; font.pixelSize: 11; animate: false }
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true; implicitHeight: 108; radius: 24; color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.08); border.width: 1; border.color: GlassStyle.edge
            Rectangle {
                id: cover; x: 14; y: 14; width: 60; height: 60; radius: 18; clip: true; color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.12)
                Image { anchors.fill: parent; source: Mpris.artUrl; fillMode: Image.PreserveAspectCrop; asynchronous: true }
                MaterialSymbol { anchors.centerIn: parent; visible: !Mpris.artUrl; icon: "album"; iconSize: 30; color: Appearance.m3colors.m3primary }
            }
            StyledText { font.family: "Noto Sans"; x: 86; y: 19; width: parent.width - 100 - (Mpris.playerCount > 1 ? 36 : 0); text: Mpris.activePlayer ? Mpris.title : "Nothing playing"; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; animate: false }
            StyledText { font.family: "Noto Sans"; x: 86; y: 43; width: parent.width - 100 - (Mpris.playerCount > 1 ? 36 : 0); text: Mpris.artist || "Luma Music"; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant; elide: Text.ElideRight; animate: false }
            GadgetKey { compact: true; width: 28; height: 28; x: parent.width - 40; y: 16; symbol: "swap_horiz"; text: "Switch player"; visible: Mpris.playerCount > 1; onClicked: Mpris.selectNextPlayer() }
            Row {
                anchors.bottom: parent.bottom; anchors.bottomMargin: 5; anchors.horizontalCenter: parent.horizontalCenter; spacing: 14
                GadgetKey { compact: true; symbol: "skip_previous"; text: "Previous track"; enabled: Mpris.activePlayer?.canGoPrevious ?? false; onClicked: Mpris.previous() }
                GadgetKey { compact: true; symbol: Mpris.isPlaying ? "pause" : "play_arrow"; text: "Play / pause"; enabled: Mpris.activePlayer?.canTogglePlaying ?? false; selected: true; onClicked: Mpris.playPause() }
                GadgetKey { compact: true; symbol: "skip_next"; text: "Next track"; enabled: Mpris.activePlayer?.canGoNext ?? false; onClicked: Mpris.next() }
            }
        }
    }
}
