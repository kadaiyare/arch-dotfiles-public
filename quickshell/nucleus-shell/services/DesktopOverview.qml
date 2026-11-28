pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland as Hypr
import qs.config

Singleton {
    id: root
    property bool opened: false
    property bool keepAlive: false
    property string displayName: ""
    property string query: ""
    property int workspaceFilter: 0
    property int selectedIndex: 0
    property string exitAddress: ""
    property int exitWorkspace: 0
    property int viewCount: 0
    property int previewCount: 0
    property var openingOrder: []
    property string lastAction: ""
    readonly property bool motion: Config.runtime.appearance.animations.enabled
    readonly property var windows: {
        return Hyprland.windowList.filter(w => w.mapped && !w.hidden && w.workspace?.id !== 0)
            .sort((a, b) => {
                const ai = openingOrder.indexOf(a.address), bi = openingOrder.indexOf(b.address);
                return (ai < 0 ? 100000 : ai) - (bi < 0 ? 100000 : bi)
                    || (a.focusHistoryID < 0 ? 100000 : a.focusHistoryID) - (b.focusHistoryID < 0 ? 100000 : b.focusHistoryID)
                    || a.address.localeCompare(b.address);
            });
    }
    readonly property var entries: {
        const words = normalized(query).split(/\s+/).filter(Boolean);
        return windows.filter(w => (workspaceFilter === 0 || w.workspace.id === workspaceFilter)
            && words.every(word => normalized((w.title || "") + " " + (w.class || "") + " " + (w.initialClass || "")).includes(word)));
    }
    readonly property var workspaceIds: {
        const values = new Set([1, 2, 3, 4, 5, 6]);
        for (const w of windows) values.add(w.workspace.id);
        for (const w of Hyprland.workspacesInfo) if (w.id > 0) values.add(w.id);
        return Array.from(values).sort((a, b) => (a < 0) - (b < 0) || a - b);
    }
    readonly property var selected: entries[selectedIndex] ?? null
    onEntriesChanged: selectedIndex = Math.max(0, Math.min(selectedIndex, entries.length - 1))
    onQueryChanged: selectedIndex = 0
    onWorkspaceFilterChanged: selectedIndex = 0

    function normalized(text) { return String(text).normalize("NFKC").toLocaleLowerCase().trim(); }
    function addressKey(address) { return String(address).replace(/^0x/, "").toLowerCase(); }
    function nativeWindow(address) {
        return Hypr.Hyprland.toplevels.values.find(w => addressKey(w.address) === addressKey(address)) ?? null;
    }
    function workspaceLabel(id) {
        if (id === 0) return "すべて";
        if (id > 0) return String(id);
        return String(windows.find(w => w.workspace.id === id)?.workspace.name ?? "特別").replace(/^special:/, "");
    }
    function countFor(id) { return id === 0 ? windows.length : windows.filter(w => w.workspace.id === id).length; }
    function open(screenName) {
        release.stop();
        displayName = screenName || Hyprland.focusedMonitor?.name || Quickshell.screens[0]?.name || "";
        query = "";
        workspaceFilter = 0;
        selectedIndex = 0;
        exitAddress = "";
        exitWorkspace = 0;
        lastAction = "";
        openingOrder = Hyprland.windowList.slice().sort((a, b) =>
            (a.focusHistoryID < 0 ? 100000 : a.focusHistoryID) - (b.focusHistoryID < 0 ? 100000 : b.focusHistoryID))
            .map(w => w.address);
        Globals.visiblility.sidebarLeft = false;
        Globals.visiblility.sidebarRight = false;
        ShellMotion.close();
        Volume.closeMixer();
        DesktopHub.appsOpen = false;
        Hyprland.updateAll();
        keepAlive = true;
        opened = true;
    }
    function hide() {
        if (!opened && !keepAlive) return;
        exitAddress = "";
        exitWorkspace = 0;
        opened = false;
        release.restart();
    }
    function toggle() { if (opened) hide(); else open(""); }
    function activate(address) {
        if (!opened || !windows.some(w => w.address === address)) return;
        exitAddress = address;
        exitWorkspace = 0;
        opened = false;
        release.restart();
    }
    function activateSelected() {
        if (selected) activate(selected.address);
        else if (workspaceFilter > 0) activateWorkspace(workspaceFilter);
    }
    function activateWorkspace(workspace) {
        if (!opened) return;
        if (workspace > 0) {
            exitWorkspace = workspace;
            exitAddress = "";
            opened = false;
            release.restart();
        } else {
            const member = windows.find(w => w.workspace.id === workspace);
            if (member) activate(member.address);
        }
    }
    function moveSelection(delta) {
        if (entries.length) selectedIndex = (selectedIndex + delta + entries.length * 10) % entries.length;
    }
    function workspaceArgument(id) {
        if (Number.isInteger(id) && id > 0) return String(id);
        const name = windows.find(w => w.workspace.id === id)?.workspace.name;
        return name && name.startsWith("special:") ? JSON.stringify(name) : "";
    }
    function moveWindow(address, workspace) {
        const source = windows.find(w => w.address === address);
        const destination = workspaceArgument(workspace);
        if (!opened || !source || !destination || source.workspace.id === workspace || !/^0x[0-9a-f]+$/i.test(address)) return false;
        Hyprland.dispatch('hl.dsp.window.move({window="address:' + address + '",workspace=' + destination + ',follow=false})');
        lastAction = workspaceLabel(source.workspace.id) + " → " + workspaceLabel(workspace) + " へ移動";
        Hyprland.updateAll();
        return true;
    }
    function swapWindows(firstAddress, secondAddress) {
        const first = windows.find(w => w.address === firstAddress);
        const second = windows.find(w => w.address === secondAddress);
        if (!opened || !first || !second || first.workspace.id === second.workspace.id
            || !/^0x[0-9a-f]+$/i.test(firstAddress) || !/^0x[0-9a-f]+$/i.test(secondAddress)) return false;
        const firstWorkspace = workspaceArgument(first.workspace.id), secondWorkspace = workspaceArgument(second.workspace.id);
        if (!firstWorkspace || !secondWorkspace) return false;
        Hyprland.dispatch('hl.dsp.window.move({window="address:' + secondAddress + '",workspace=' + firstWorkspace + ',follow=false})');
        Hyprland.dispatch('hl.dsp.window.move({window="address:' + firstAddress + '",workspace=' + secondWorkspace + ',follow=false})');
        lastAction = workspaceLabel(first.workspace.id) + " ↔ " + workspaceLabel(second.workspace.id) + " のウィンドウを入れ替え";
        Hyprland.updateAll();
        return true;
    }
    Timer {
        id: release
        interval: root.motion ? 300 : 0
        onTriggered: {
            const address = root.exitAddress, workspace = root.exitWorkspace;
            root.keepAlive = false;
            Qt.callLater(() => {
                if (root.opened) return;
                if (address && root.windows.some(w => w.address === address)) {
                    const handle = root.nativeWindow(address)?.wayland;
                    if (handle) handle.activate();
                    else if (/^0x[0-9a-f]+$/i.test(address))
                        Hyprland.dispatch('hl.dsp.focus({window="address:' + address + '"})');
                } else if (workspace > 0) Hyprland.changeWorkspace(workspace);
            });
        }
    }
    Connections {
        target: Globals.visiblility
        function onSidebarLeftChanged() { if (Globals.visiblility.sidebarLeft && root.opened) root.hide(); }
        function onSidebarRightChanged() { if (Globals.visiblility.sidebarRight && root.opened) root.hide(); }
        function onPowermenuChanged() { if (Globals.visiblility.powermenu && root.opened) root.hide(); }
        function onLauncherChanged() { if (Globals.visiblility.launcher && root.opened) root.hide(); }
    }
    Connections { target: Volume; function onMixerOpenChanged() { if (Volume.mixerOpen && root.opened) root.hide(); } }
    Connections { target: DesktopHub; function onAppsOpenChanged() { if (DesktopHub.appsOpen && root.opened) root.hide(); } }
    IpcHandler {
        target: "overview"
        function toggle() { root.toggle(); }
        function open(screenName: string) { root.open(screenName); }
        function hide() { root.hide(); }
        function search(text: string) { root.query = text; }
        function workspace(id: int) { root.workspaceFilter = id; }
        function activate(address: string) { root.activate(address); }
        function move(address: string, workspace: int) { root.moveWindow(address, workspace); }
        function swap(first: string, second: string) { root.swapWindows(first, second); }
        function status(): string {
            return JSON.stringify({open:root.opened,loaded:root.keepAlive,screen:root.displayName,query:root.query,
                workspace:root.workspaceFilter,selected:root.selected?.address ?? "",views:root.viewCount,previews:root.previewCount,
                windows:root.entries.map(w => ({address:w.address,title:w.title,app:w.class,workspace:w.workspace.id,
                    capture:!!root.nativeWindow(w.address)?.wayland}))});
        }
    }
}
