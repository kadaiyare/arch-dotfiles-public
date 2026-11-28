pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root
    property string mode: "compact"
    property string bodyMode: "calendar"
    property string displayName: Quickshell.screens[0]?.name ?? ""
    property var notification: null
    onNotificationChanged: if (!notification && mode === "notification") close()
    property string leftScreen: ""
    property string rightScreen: ""
    property real centerProgress: 0
    property real leftProgress: 0
    property real rightProgress: 0
    property bool rightReturnBlocked: false
    property real leftWidth: 380
    property real rightWidth: 480
    readonly property bool integrated: Config.runtime.bar.enabled && ConfigResolver.bar(displayName).position === "top"
    readonly property bool expanded: mode !== "compact"

    function close() { mode = "compact"; }
    function open(next, screenName) {
        if (!["calendar", "media"].includes(next)) return;
        if (DesktopOverview.opened) DesktopOverview.hide();
        displayName = screenName || Hyprland.focusedMonitor?.name || Quickshell.screens[0]?.name || "";
        Globals.visiblility.sidebarLeft = false;
        Globals.visiblility.sidebarRight = false;
        Volume.closeMixer();
        GlassGadget.close();
        bodyMode = next;
        mode = next;
    }
    function toggle(next, screenName) {
        if (mode === next && displayName === screenName) close();
        else open(next, screenName);
    }
    Connections {
        target: Globals.visiblility
        function onSidebarLeftChanged() { if (Globals.visiblility.sidebarLeft) root.close(); }
        function onSidebarRightChanged() { if (Globals.visiblility.sidebarRight) root.close(); }
        function onPowermenuChanged() { if (Globals.visiblility.powermenu) root.close(); }
    }
    Connections { target: Volume; function onMixerOpenChanged() { if (Volume.mixerOpen) root.close(); } }
    Connections {
        target: NotifServer
        function onReceived(entry) {
            if (DesktopOverview.keepAlive) return;
            if (!root.integrated || !Config.runtime.notifications.enabled || Config.runtime.notifications.doNotDisturb) return;
            if (GlassGadget.opened || Globals.visiblility.sidebarLeft || Globals.visiblility.powermenu) return;
            if (root.mode !== "compact" && root.mode !== "notification") return;
            if (GlassGadget.peek(entry)) return;
            root.displayName = Hyprland.focusedMonitor?.name || Quickshell.screens[0]?.name || "";
            root.notification = entry;
            root.bodyMode = "notification";
            root.mode = "notification";
        }
    }
    Connections {
        target: root.notification
        function onPopupChanged() { if (root.notification && !root.notification.popup && root.mode === "notification") root.close(); }
    }
    IpcHandler {
        target: "glassShell"
        function open(page: string, screenName: string) { root.open(page, screenName); }
        function hide() { root.close(); }
        function status(): string {
            return JSON.stringify({mode:root.mode,body:root.bodyMode,screen:root.displayName,
                left:Globals.visiblility.sidebarLeft,right:Globals.visiblility.sidebarRight,
                leftProgress:root.leftProgress,rightProgress:root.rightProgress,
                leftWidth:root.leftWidth,rightWidth:root.rightWidth,integrated:root.integrated});
        }
    }
}
