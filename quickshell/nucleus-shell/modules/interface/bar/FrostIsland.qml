import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services
import qs.modules.components
import "content"

PanelWindow {
    id: window
    required property var targetScreen
    required property var barWindow
    screen: targetScreen
    readonly property string displayName: targetScreen.name
    readonly property bool expanded: ShellMotion.expanded && ShellMotion.displayName === displayName
    readonly property bool interactive: expanded && ShellMotion.mode !== "notification"
    readonly property bool motion: Config.runtime.appearance.animations.enabled
    readonly property int barHeight: ConfigResolver.bar(displayName).density
    readonly property real compactWidth: Math.min(Mpris.activePlayer ? 484 : 420, screen.width - ShellMotion.leftWidth - ShellMotion.rightWidth - 100)
    property real progress: expanded ? 1 : 0
    property date calendarDate: new Date()
    readonly property int firstDay: new Date(calendarDate.getFullYear(), calendarDate.getMonth(), 1).getDay()
    readonly property int monthDays: new Date(calendarDate.getFullYear(), calendarDate.getMonth() + 1, 0).getDate()
    readonly property bool showingMedia: ShellMotion.bodyMode === "media"
    readonly property bool showingNotification: ShellMotion.bodyMode === "notification"
    readonly property real targetWidth: showingNotification ? 560 : 620
    readonly property real bodyHeight: showingNotification ? 136 : showingMedia ? 346 : 388
    property real panelWidth: Math.min(targetWidth, width - 40)
    property real panelHeight: bodyHeight
    Behavior on panelWidth { enabled: window.motion && window.progress > 0.99; NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
    Behavior on panelHeight { enabled: window.motion && window.progress > 0.99; NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
    implicitWidth: screen.width
    implicitHeight: Math.min(screen.height, 560)
    anchors.top: true
    anchors.left: true
    anchors.right: true
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "nucleus:frostIsland"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: interactive ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    visible: Config.initialized && ConfigResolver.bar(displayName).enabled && ConfigResolver.bar(displayName).position === "top" && !DesktopOverview.keepAlive
    mask: Region { item: glass }

    Binding { target: ShellMotion; property: "centerProgress"; value: window.progress; when: ShellMotion.displayName === window.displayName }
    IpcHandler {
        target: "glassIsland-" + window.displayName
        function status(): string {
            return JSON.stringify({expanded:window.expanded,progress:window.progress,
                rect:{x:glass.x,y:glass.y,width:glass.width,height:glass.height},
                cover:{x:artwork.x,y:artwork.y,width:artwork.width,visible:artwork.visible},
                focus:glass.Window.window?.activeFocusItem?.objectName || "",
                pressed:glass.Window.window?.activeFocusItem?.down ?? false,
                player:Mpris.currentPlayerName,canToggle:Mpris.activePlayer?.canTogglePlaying ?? false});
        }
    }
    Behavior on progress { enabled: window.motion; NumberAnimation { duration: window.expanded ? 430 : 290; easing.type: Easing.OutQuint } }
    onInteractiveChanged: {
        if (interactive) Qt.callLater(() => { if (window.interactive) { grab.active = true; glass.forceActiveFocus(); } });
        else grab.active = false;
    }
    HyprlandFocusGrab {
        id: grab
        windows: [window, window.barWindow]
        onCleared: if (window.interactive) ShellMotion.close()
    }
    function shiftMonth(delta) { calendarDate = new Date(calendarDate.getFullYear(), calendarDate.getMonth() + delta, 1); }
    function timeLabel(seconds) { const n = Math.max(0, Math.floor(seconds || 0)); return Math.floor(n / 60) + ":" + String(n % 60).padStart(2, "0"); }

    Rectangle {
        id: glass
        x: (window.width - width) / 2
        y: 12 + 6 * window.progress
        width: Math.max(220, window.compactWidth) + (window.panelWidth - Math.max(220, window.compactWidth)) * window.progress
        height: window.barHeight + (window.panelHeight - window.barHeight) * window.progress
        radius: 22 + 8 * window.progress
        color: GlassStyle.background
        border.width: 1
        border.color: GlassStyle.edge
        clip: true
        focus: true
        Keys.onEscapePressed: ShellMotion.close()

        Rectangle { x: 28; y: 1; width: parent.width - 56; height: 1; color: Qt.rgba(1, 1, 1, 0.6) }

        Row {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: (window.barHeight - glass.height) / 2
            spacing: 14
            opacity: 1 - Math.min(1, window.progress * 3)
            visible: opacity > 0
            Item {
                width: 143; height: window.barHeight
                SpectrumBars { visible: !Mpris.activePlayer; mirrored: true; anchors.centerIn: parent }
                StyledText { visible: !!Mpris.activePlayer; x: 20; width: 123; height: parent.height; text: Mpris.title; elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter; font.pixelSize: 11; animate: false }
            }
            StyledText { text: Time.format("MM/dd  HH:mm"); height: window.barHeight; verticalAlignment: Text.AlignVCenter; font.weight: Font.DemiBold; font.pixelSize: 14; animate: false }
            Item { width: 143; height: window.barHeight; SpectrumBars { anchors.centerIn: parent } }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !window.expanded
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => ShellMotion.toggle(mouse.button === Qt.RightButton || (Mpris.activePlayer && mouse.x < 180) ? "media" : "calendar", window.displayName)
            onWheel: wheel => { if (Mpris.activePlayer) { if (wheel.angleDelta.y > 0) Mpris.next(); else Mpris.previous(); } }
        }

        RowLayout {
            x: 18; y: 8
            width: parent.width - 36; height: 36
            opacity: Math.max(0, (window.progress - 0.35) / 0.65)
            enabled: window.interactive
            visible: opacity > 0 && !window.showingNotification
            IslandButton { symbol: "calendar_month"; text: "カレンダー"; selected: !window.showingMedia; onClicked: ShellMotion.open("calendar", window.displayName) }
            IslandButton { symbol: "music_note"; text: "音楽"; selected: window.showingMedia; onClicked: ShellMotion.open("media", window.displayName) }
            Item { Layout.fillWidth: true }
            ToolButton {
                objectName: "glass-clock-toggle"
                text: Time.format("HH:mm")
                Accessible.name: "時計・パネルを収納"
                implicitWidth: 100
                implicitHeight: 36
                background: Rectangle {
                    radius: 18
                    color: GlassStyle.tint(Appearance.m3colors.m3primary, parent.hovered ? 0.08 : 0)
                }
                contentItem: StyledText {
                    text: parent.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    animate: false
                }
                onClicked: ShellMotion.close()
            }
            Item { Layout.fillWidth: true }
            IslandButton { symbol: "notifications"; text: "通知履歴"; onClicked: DesktopHub.openSidebar("right") }
            IslandButton { symbol: "close"; text: "閉じる"; onClicked: ShellMotion.close() }
        }

        // The same cover moves from the bar into the large player; it isn't recreated.
        Rectangle {
            id: artwork
            property real coverProgress: window.showingMedia && !window.showingNotification ? window.progress : 0
            x: 16 + 8 * coverProgress
            y: (window.barHeight - 28) / 2 + (76 - (window.barHeight - 28) / 2) * coverProgress
            width: 28 + 166 * coverProgress
            height: width
            radius: 10 + 12 * coverProgress
            color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.12)
            visible: (!!Mpris.activePlayer && window.progress < 0.05) || (window.showingMedia && !window.showingNotification && window.progress > 0)
            clip: true
            Image { anchors.fill: parent; source: Mpris.artUrl; fillMode: Image.PreserveAspectCrop; asynchronous: true }
            MaterialSymbol { anchors.centerIn: parent; visible: !Mpris.artUrl; icon: "album"; iconSize: artwork.width * 0.55; color: Appearance.m3colors.m3primary }
            MouseArea { anchors.fill: parent; enabled: !window.expanded; cursorShape: Qt.PointingHandCursor; onClicked: ShellMotion.open("media", window.displayName) }
        }

        Loader {
            x: 24; y: 64
            width: parent.width - 48
            height: 300
            active: window.progress > 0 && !window.showingMedia && !window.showingNotification
            opacity: Math.max(0, (window.progress - 0.3) / 0.7)
            enabled: window.interactive && window.progress > 0.7
            sourceComponent: ColumnLayout {
                spacing: 12
                RowLayout {
                    Layout.fillWidth: true
                    IslandButton { symbol: "chevron_left"; text: "前月"; onClicked: window.shiftMonth(-1) }
                    StyledText { Layout.fillWidth: true; text: Qt.formatDate(window.calendarDate, "yyyy年 M月"); horizontalAlignment: Text.AlignHCenter; font.pixelSize: 22; font.weight: Font.DemiBold; animate: false }
                    IslandButton { symbol: "today"; text: "今月"; onClicked: window.calendarDate = new Date() }
                    IslandButton { symbol: "chevron_right"; text: "翌月"; onClicked: window.shiftMonth(1) }
                }
                GridLayout {
                    Layout.fillWidth: true
                    columns: 7
                    columnSpacing: 6; rowSpacing: 4
                    Repeater {
                        model: ["日", "月", "火", "水", "木", "金", "土"]
                        StyledText { required property string modelData; text: modelData; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
                    }
                    Repeater {
                        model: 42
                        Rectangle {
                            required property int index
                            readonly property int day: index - window.firstDay + 1
                            readonly property bool valid: day >= 1 && day <= window.monthDays
                            readonly property bool today: valid && day === Time.date.getDate() && window.calendarDate.getMonth() === Time.date.getMonth() && window.calendarDate.getFullYear() === Time.date.getFullYear()
                            Layout.fillWidth: true
                            implicitHeight: 31
                            radius: 12
                            color: today ? GlassStyle.tint(Appearance.m3colors.m3primary, 0.24) : "transparent"
                            StyledText { anchors.centerIn: parent; text: parent.valid ? String(parent.day) : ""; font.pixelSize: 14; font.weight: parent.today ? Font.Bold : Font.Normal; animate: false }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            x: 242; y: 80
            width: parent.width - 266
            spacing: 12
            visible: window.showingMedia && !window.showingNotification && window.progress > 0
            opacity: Math.max(0, (window.progress - 0.35) / 0.65)
            enabled: window.interactive && window.progress > 0.7
            StyledText { text: Mpris.currentPlayerName || "MUSIC"; font.pixelSize: 10; font.letterSpacing: 1.5; color: Appearance.m3colors.m3primary; animate: false }
            StyledText { Layout.fillWidth: true; text: Mpris.activePlayer ? Mpris.title : "音楽を再生すると\nここに表示されます"; font.pixelSize: 22; font.weight: Font.DemiBold; maximumLineCount: 2; wrapMode: Text.Wrap; elide: Text.ElideRight; animate: false }
            StyledText { Layout.fillWidth: true; text: Mpris.artist; font.pixelSize: 13; elide: Text.ElideRight; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
            RowLayout {
                Layout.topMargin: 6
                spacing: 12
                IslandButton { symbol: "skip_previous"; text: "前の曲"; enabled: Mpris.activePlayer?.canGoPrevious ?? false; onClicked: Mpris.previous() }
                IslandButton { symbol: Mpris.isPlaying ? "pause" : "play_arrow"; text: "再生・一時停止"; selected: true; implicitWidth: 52; implicitHeight: 52; enabled: Mpris.activePlayer?.canTogglePlaying ?? false; onClicked: Mpris.playPause() }
                IslandButton { symbol: "skip_next"; text: "次の曲"; enabled: Mpris.activePlayer?.canGoNext ?? false; onClicked: Mpris.next() }
                IslandButton { symbol: "swap_horiz"; text: "プレイヤー切替"; visible: Mpris.playerCount > 1; onClicked: Mpris.selectNextPlayer() }
            }
        }
        Column {
            x: 26; y: 286; width: parent.width - 52; spacing: 8
            visible: window.showingMedia && !window.showingNotification && window.progress > 0
            opacity: Math.max(0, (window.progress - 0.45) / 0.55)
            Rectangle {
                width: parent.width; height: 6; radius: 3
                color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.1)
                Rectangle { height: parent.height; radius: 3; width: parent.width * Math.max(0, Math.min(1, Mpris.length > 0 ? Mpris.position / Mpris.length : 0)); color: Appearance.m3colors.m3primary }
                MouseArea { anchors.fill: parent; anchors.margins: -6; enabled: window.interactive && (Mpris.activePlayer?.canSeek ?? false) && Mpris.length > 0; onClicked: mouse => Mpris.setPosition(Math.max(0, Math.min(1, (mouse.x - 6) / (width - 12))) * Mpris.length) }
            }
            RowLayout {
                width: parent.width
                StyledText { text: window.timeLabel(Mpris.position); font.pixelSize: 11; animate: false }
                Item { Layout.fillWidth: true }
                StyledText { text: window.timeLabel(Mpris.length); font.pixelSize: 11; animate: false }
            }
        }

        RowLayout {
            x: 22; y: 18; width: parent.width - 44; height: 96
            spacing: 16
            visible: window.showingNotification && window.progress > 0
            opacity: Math.max(0, (window.progress - 0.25) / 0.75)
            MaterialSymbol { icon: ShellMotion.notification?.urgency === 2 ? "priority_high" : "notifications_active"; iconSize: 30; color: Appearance.m3colors.m3primary }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 4
                StyledText { text: ShellMotion.notification?.appName ?? "通知"; font.pixelSize: 10; color: Appearance.m3colors.m3primary; animate: false }
                StyledText { Layout.fillWidth: true; text: ShellMotion.notification?.summary ?? ""; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight; animate: false }
                StyledText { Layout.fillWidth: true; text: ShellMotion.notification?.body ?? ""; font.pixelSize: 12; maximumLineCount: 2; wrapMode: Text.Wrap; elide: Text.ElideRight; animate: false }
            }
            IslandButton { symbol: "open_in_full"; text: "通知履歴"; onClicked: DesktopHub.openSidebar("right") }
            IslandButton { symbol: "close"; text: "通知を閉じる"; onClicked: { if (ShellMotion.notification) ShellMotion.notification.popup = false; ShellMotion.close(); } }
        }
    }
}
