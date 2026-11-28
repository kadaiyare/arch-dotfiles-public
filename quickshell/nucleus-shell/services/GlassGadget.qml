pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root
    readonly property bool landscape: Globals.states.settingsOpen
    readonly property bool opened: Globals.visiblility.sidebarRight || landscape
    property string page: "controls"
    property int settingsIndex: 13
    property string settingsMenu: ""
    property var notice: null
    onNoticeChanged: if (!notice) peekTimer.stop()
    readonly property bool peeking: notice !== null && !opened
    property alias preferences: preferencesData
    property bool preferencesReady: false
    property bool glassPending: false
    function deviceLabel(value) {
        return String(value || "").replace(/アナログステレオ/g, "Analog Stereo")
            .replace(/デジタルステレオ/g, "Digital Stereo").replace(/サラウンド/g, "Surround")
            .replace(/ステレオ/g, "Stereo").replace(/モニター/g, "Monitor");
    }
    function updatePreference(key, value) {
        const limits = {width:[320,440],height:[640,850],openDuration:[180,650],rotationDuration:[200,700],refraction:[0,1.2],blur:[0.2,1.6],fringe:[0,0.35],tint:[0.25,0.8]};
        if (key === "glassEnabled") preferencesData.glassEnabled = !!value;
        else if (limits[key] && Number.isFinite(Number(value))) preferencesData[key] = Math.max(limits[key][0], Math.min(limits[key][1], Number(value)));
        else return;
        preferenceFile.writeAdapter();
        applyGlass();
    }
    function applyGlass() { glassPending = true; applyTimer.restart(); }
    FileView {
        id: preferenceFile
        path: Directories.shellConfig + "/config/glass-gadget.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { root.preferencesReady = true; root.applyGlass(); }
        onLoadFailed: error => { if (error === FileViewError.FileNotFound) writeAdapter(); }
        JsonAdapter {
            id: preferencesData
            property int width: 360
            property int height: 720
            property int openDuration: 420
            property int rotationDuration: 450
            property bool glassEnabled: true
            property real refraction: 0.55
            property real blur: 0.65
            property real fringe: 0.08
            property real tint: 0.47
        }
    }
    Timer {
        id: applyTimer; interval: 120
        onTriggered: {
            if (glassProcess.running) { restart(); return; }
            root.glassPending = false;
            glassProcess.command = ["hyprctl", "eval", 'if hl.plugin.hyprglass then local g=hl.plugin.hyprglass; g.config({default_theme="' + (Appearance.darkmode ? "dark" : "light") + '",layers={enabled=' + (preferencesData.glassEnabled ? "true" : "false") + '}}); g.preset("frost-shell",{refraction_strength=' + preferencesData.refraction.toFixed(3) + ',blur_strength=' + preferencesData.blur.toFixed(3) + ',chromatic_aberration=' + preferencesData.fringe.toFixed(3) + '}) end'];
            if (!glassProcess.running) glassProcess.running = true;
        }
    }
    Process { id: glassProcess; onExited: if (root.glassPending) applyTimer.restart() }
    Connections { target: Appearance; function onDarkmodeChanged() { root.applyGlass(); } }

    function controls() {
        applyGlass();
        page = "controls";
        Globals.visiblility.sidebarRight = true;
        Globals.states.settingsOpen = false;
    }
    function settings(menu = "") {
        settingsMenu = menu;
        Globals.states.settingsOpen = true;
        Globals.visiblility.sidebarRight = false;
    }
    function close() {
        notice = null;
        peekTimer.stop();
        Globals.visiblility.sidebarRight = false;
        Globals.states.settingsOpen = false;
    }
    function peek(entry) {
        if (opened || DesktopOverview.keepAlive || Globals.visiblility.sidebarLeft
                || ShellMotion.expanded || Volume.mixerOpen || Globals.visiblility.powermenu) return false;
        notice = entry;
        peekTimer.restart();
        return true;
    }
    Connections {
        target: root.notice
        function onPopupChanged() { if (root.notice && !root.notice.popup) root.notice = null; }
    }
    Timer { id: peekTimer; interval: 4200; onTriggered: root.notice = null }
    Connections {
        target: Globals.states
        function onSettingsOpenChanged() {
            if (!root.landscape) return;
            Globals.visiblility.sidebarLeft = false;
            ShellMotion.close();
            Volume.closeMixer();
            if (DesktopOverview.opened) DesktopOverview.hide();
        }
    }
    Connections {
        target: Globals.visiblility
        function onSidebarLeftChanged() { if (Globals.visiblility.sidebarLeft) root.close(); }
        function onPowermenuChanged() { if (Globals.visiblility.powermenu) root.close(); }
    }
    Connections { target: Volume; function onMixerOpenChanged() { if (Volume.mixerOpen) root.close(); } }
    Connections { target: DesktopOverview; function onOpenedChanged() { if (DesktopOverview.opened) root.close(); } }
    IpcHandler {
        target: "glassGadget"
        function open(page: string) {
            if (page === "settings") root.settings();
            else { root.controls(); root.page = page === "notifications" ? page : "controls"; }
        }
        function hide() { root.close(); }
        function status(): string { return JSON.stringify({opened:root.opened,landscape:root.landscape,page:root.page,settingsIndex:root.settingsIndex,peeking:root.peeking}); }
    }
}
