import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services
import qs.modules.components
import "../../components/motion"
import "../settings"
import "content"

PanelWindow {
    id: root
    readonly property bool opened: GlassGadget.opened
    readonly property bool peeking: GlassGadget.peeking
    readonly property bool landscape: GlassGadget.landscape
    readonly property bool motion: Config.runtime.appearance.animations.enabled
    property var targetScreen: Quickshell.screens[0]
    property real reveal: opened || peeking ? 1 : 0
    property real turn: landscape ? 1 : 0
    property real extension: opened ? 1 : 0
    readonly property real portraitWidth: Math.min(GlassGadget.preferences.width, screen.width - 48)
    readonly property real portraitHeight: Math.min(GlassGadget.preferences.height, screen.height - 120)
    readonly property real landscapeWidth: Math.min(1200, screen.width - 80)
    readonly property real landscapeHeight: Math.min(780, screen.height - 140)
    readonly property real boundsWidth: portraitWidth + (landscapeWidth - portraitWidth) * turn
    readonly property real boundsHeight: portraitHeight + (landscapeHeight - portraitHeight) * turn
    screen: targetScreen
    implicitWidth: screen.width; implicitHeight: screen.height
    anchors { top: true; left: true; right: true }
    color: "transparent"
    visible: Config.initialized && !DesktopOverview.keepAlive && (opened || peeking || reveal > 0)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "nucleus:glassGadget"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region { item: hitBounds }
    Behavior on reveal { enabled: root.motion; NumberAnimation { duration: root.opened || root.peeking ? GlassGadget.preferences.openDuration : 260; easing.type: root.opened || root.peeking ? Easing.OutBack : Easing.InCubic; easing.overshoot: 0.45 } }
    Behavior on turn { enabled: root.motion; NumberAnimation { duration: GlassGadget.preferences.rotationDuration; easing.type: Easing.InOutCubic } }
    Behavior on extension { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutQuint } }
    Binding { target: ShellMotion; property: "rightProgress"; value: root.opened ? root.reveal : 0 }
    function prepare() {
        const name = Hyprland.focusedMonitor?.name;
        targetScreen = Quickshell.screens.find(s => s.name === name) || Quickshell.screens[0];
        ShellMotion.rightScreen = targetScreen.name;
        if (opened) {
            ShellMotion.close(); Volume.closeMixer();
            Qt.callLater(() => { if (root.opened) { grab.active = true; face.forceActiveFocus(); } });
        }
    }
    onOpenedChanged: { if (opened) prepare(); else grab.active = false; }
    onPeekingChanged: if (peeking) prepare()
    HyprlandFocusGrab { id: grab; windows: [root]; onCleared: if (root.opened && !WorkspaceWallpapers.choosing) GlassGadget.close() }
    Connections {
        target: WorkspaceWallpapers
        function onChoosingChanged() { if (WorkspaceWallpapers.choosing) grab.active = false; else if (root.opened) root.prepare(); }
    }
    Item {
        id: hitBounds
        x: (root.width - root.portraitWidth - 24) * (1 - root.turn) + (root.width - root.landscapeWidth) / 2 * root.turn
        y: ((root.height - 28 - root.boundsHeight) * (1 - root.turn) + (root.height - root.boundsHeight) / 2 * root.turn) * root.extension
            + (root.height - 160) * (1 - root.extension) + (1 - root.reveal) * (root.boundsHeight + 100)
        width: root.boundsWidth; height: root.boundsHeight
        Rectangle {
            id: chassis
            anchors.centerIn: parent
            width: root.portraitWidth + (root.landscapeHeight - root.portraitWidth) * root.turn
            height: root.portraitHeight + (root.landscapeWidth - root.portraitHeight) * root.turn
            rotation: -90 * root.turn + (1 - root.reveal) * 6
            scale: 1 - 0.16 * Math.sin(root.turn * Math.PI)
            radius: 44
            color: GlassStyle.tint(Appearance.darkmode ? "#232637" : "#ffffff", GlassGadget.preferences.tint)
            border.width: 2; border.color: Appearance.darkmode ? "#809394c8" : "#ddffffff"
            Rectangle { x: -3; y: 132; width: 4; height: 46; radius: 2; color: "#a6a7b6ff" }
            Rectangle { x: -3; y: 186; width: 4; height: 46; radius: 2; color: "#a6a7b6ff" }
            Rectangle { x: parent.width - 1; y: 160; width: 4; height: 62; radius: 2; color: "#b3a7b6ff" }
            Rectangle {
                anchors.fill: parent; anchors.margins: 7; radius: 38
                color: "transparent"; border.width: 1; border.color: Appearance.darkmode ? "#407287fd" : "#887287fd"
            }
            Item {
                id: face
                anchors.centerIn: parent
                width: (root.turn < 0.5 ? root.portraitWidth : root.landscapeWidth) - 40
                height: (root.turn < 0.5 ? root.portraitHeight : root.landscapeHeight) - 40
                rotation: 90 * root.turn
                opacity: 1 - Math.sin(root.turn * Math.PI)
                clip: true; focus: true
                Keys.onEscapePressed: GlassGadget.close()
                Item {
                    id: header; width: parent.width; height: 62
                    Rectangle { width: 50; height: 5; radius: 3; anchors.horizontalCenter: parent.horizontalCenter; y: 0; color: GlassStyle.tint(Appearance.m3colors.m3onSurface, 0.22) }
                    GadgetKey { x: 0; y: 12; compact: true; symbol: root.landscape || GlassGadget.page === "notifications" ? "arrow_back" : "blur_on"; text: "Back to controls"; onClicked: GlassGadget.controls() }
                    Column {
                        x: 56; y: 17; spacing: 2
                        StyledText { font.family: "Noto Sans"; text: root.peeking ? (GlassGadget.notice?.appName || "Notifications") : root.landscape ? "FROST / STUDIO" : GlassGadget.page === "notifications" ? "FROST / INBOX" : "FROST / CONTROL"; font.pixelSize: 10; font.letterSpacing: 2; font.weight: Font.DemiBold; animate: false; color: Appearance.m3colors.m3onSurface }
                        StyledText { font.family: "Noto Sans"; text: root.peeking ? (GlassGadget.notice?.summary || "") : root.landscape ? "Desktop settings" : "Quick controls"; width: face.width - 118; elide: Text.ElideRight; font.pixelSize: 10; animate: false; color: Appearance.m3colors.m3onSurfaceVariant }
                    }
                    GadgetKey { x: parent.width - width; y: 12; compact: true; symbol: "close"; text: "Close"; onClicked: GlassGadget.close() }
                    MouseArea { anchors.fill: parent; visible: root.peeking; cursorShape: Qt.PointingHandCursor; onClicked: { GlassGadget.controls(); GlassGadget.page = "notifications"; } }
                }
                Loader {
                    id: content
                    x: 0; y: 70; width: parent.width; height: parent.height - 134
                    active: root.opened || root.extension > 0.01
                    enabled: root.opened && Math.abs(root.turn - (root.landscape ? 1 : 0)) < 0.03
                    sourceComponent: root.turn >= 0.5 ? settingsPage : GlassGadget.page === "notifications" ? notificationPage : controlsPage
                }
                Row {
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 10; anchors.horizontalCenter: parent.horizontalCenter; spacing: 24
                    visible: root.extension > 0.5
                    GadgetKey { compact: true; symbol: "tune"; text: "Controls"; selected: !root.landscape && GlassGadget.page === "controls"; onClicked: GlassGadget.controls() }
                    GadgetKey { compact: true; symbol: "notifications"; text: "Notifications"; selected: !root.landscape && GlassGadget.page === "notifications"; onClicked: { GlassGadget.controls(); GlassGadget.page = "notifications"; } }
                    GadgetKey { compact: true; symbol: "settings"; text: "Settings"; selected: root.landscape; onClicked: GlassGadget.settings() }
                    GadgetKey { compact: true; symbol: "power_settings_new"; text: "Power"; onClicked: { GlassGadget.close(); Globals.visiblility.powermenu = true; } }
                }
            }
        }
    }
    Component { id: controlsPage; GadgetControls {} }
    Component { id: notificationPage; GadgetInbox {} }
    Component { id: settingsPage; SettingsContent {} }
    IpcHandler {
        target: "glassHandset"
        function status(): string {
            const buttons = [];
            function visit(item) {
                if (!item || !item.visible) return;
                if (item.objectName?.startsWith("gadget-")) {
                    const point = item.mapToItem(root.contentItem, item.width / 2, item.height / 2);
                    buttons.push({name:item.objectName,text:item.text,x:point.x,y:point.y,enabled:item.enabled});
                }
                for (const child of item.children || []) visit(child);
            }
            visit(face);
            return JSON.stringify({opened:root.opened,peeking:root.peeking,reveal:root.reveal,turn:root.turn,extension:root.extension,loaded:content.active,screen:root.screen.name,rect:{x:hitBounds.x,y:hitBounds.y,width:hitBounds.width,height:hitBounds.height},buttons:buttons,player:Mpris.currentPlayerName,mixerViews:Volume.mixerViewCount,focus:root.contentItem.Window.window?.activeFocusItem?.objectName || ""});
        }
    }
}
