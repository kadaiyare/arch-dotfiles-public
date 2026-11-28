pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire


Singleton {
    id: root
    property bool mixerOpen: false
    property string mixerScreen: ""
    property int mixerViewCount: 0
    readonly property bool mixerActive: mixerOpen || mixerViewCount > 0
    // Quickshell marks client playback streams as sinks (AudioOutStream).
    readonly property var playbackStreams: Pipewire.nodes.values.filter(node => node.audio && node.isStream && node.isSink)
    readonly property var applications: mixerActive ? groupApplications() : []

    PwObjectTracker {
        // Stream properties/controls are bound only while the mixer is open.
        objects: [root.defaultSource, root.defaultSink].concat(root.sinks || [], root.sources || [],
            root.mixerActive ? root.playbackStreams || [] : []).filter(node => !!node)
    }

    property var sinks: Pipewire.nodes.values.filter(node => node.isSink && !node.isStream && node.audio)
    property PwNode defaultSink: Pipewire.defaultAudioSink

    property var sources: Pipewire.nodes.values.filter(node => !node.isSink && !node.isStream && node.audio)
    property PwNode defaultSource: Pipewire.defaultAudioSource

    property real volume: defaultSink?.audio?.volume ?? 0
    property bool muted: defaultSink?.audio?.muted ?? false

    function setVolume(to: real): void {
        if (defaultSink?.ready && defaultSink?.audio) {
            defaultSink.audio.muted = false;
            defaultSink.audio.volume = Math.max(0, Math.min(1, to));
        }
    }

    function setSourceVolume(to: real): void {
        if (defaultSource?.ready && defaultSource?.audio) {
            defaultSource.audio.muted = false;
            defaultSource.audio.volume = Math.max(0, Math.min(1, to));
        }
    }

    function setDefaultSink(sink: PwNode): void {
        Pipewire.preferredDefaultAudioSink = sink;
    }

    function setDefaultSource(source: PwNode): void {
        Pipewire.preferredDefaultAudioSource = source;
    }

    function toggleMuted(node = defaultSink) {
        if (node?.ready && node.audio) node.audio.muted = !node.audio.muted;
    }

    function cleanName(value) { return String(value || "").replace(/[\r\n\t]/g, " ").slice(0, 120); }
    function appName(node) {
        const props = node.properties;
        return cleanName(props["application.name"] || props["application.process.binary"] || node.description || node.name)
            .replace(/^ALSA plug-in \[(.+)\]$/, "$1");
    }
    function appKey(node) {
        const props = node.properties;
        return cleanName(props["application.id"] || appName(node)).replace(/\.desktop$/, "").toLowerCase();
    }
    function groupApplications() {
        const groups = new Map();
        for (const node of playbackStreams) {
            if (!node.ready) continue;
            const key = appKey(node);
            if (!groups.has(key)) groups.set(key, {
                key: key, name: appName(node), nodes: [],
                icon: cleanName(node.properties["application.icon-name"] || node.properties["application.id"] || "")
            });
            groups.get(key).nodes.push(node);
        }
        return Array.from(groups.values()).sort((a, b) => a.name.localeCompare(b.name));
    }
    function appVolume(app) {
        const nodes = app.nodes.filter(node => node?.ready && node.audio);
        return nodes.length ? nodes.reduce((sum, node) => sum + node.audio.volume, 0) / nodes.length : 0;
    }
    function appMuted(app) {
        return app.nodes.length > 0 && app.nodes.every(node => !node?.ready || !node.audio || node.audio.muted);
    }
    function appDetail(app) {
        if (app.nodes.length > 1) return "再生中の音声 " + app.nodes.length + "件";
        const node = app.nodes[0];
        return node?.ready ? cleanName(node.properties["media.name"] || node.description || "") : "";
    }
    function setAppVolume(app, value) {
        if (!Number.isFinite(value)) return;
        for (const node of app.nodes) {
            if (!node?.ready || !node.audio) continue;
            node.audio.volume = Math.max(0, Math.min(1, value));
            node.audio.muted = false;
        }
    }
    function toggleAppMuted(app) {
        const muted = !appMuted(app);
        for (const node of app.nodes) if (node?.ready && node.audio) node.audio.muted = muted;
    }
    function openMixer(screenName) {
        mixerScreen = screenName || Quickshell.screens[0]?.name || "";
        mixerOpen = true;
    }
    function toggleMixer(screenName) {
        if (mixerOpen && mixerScreen === screenName) mixerOpen = false;
        else openMixer(screenName);
    }
    function closeMixer() { mixerOpen = false; }

    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (root.mixerOpen && !Quickshell.screens.some(s => s.name === root.mixerScreen)) root.closeMixer();
        }
    }

    IpcHandler {
        target: "audioMixer"
        function open(screenName: string) { root.openMixer(screenName); }
        function hide() { root.closeMixer(); }
        function status(): string {
            return JSON.stringify({open: root.mixerOpen, screen: root.mixerScreen,
                views: root.mixerViewCount,
                output: root.defaultSink?.id ?? -1,
                streams: Pipewire.nodes.values.filter(node => node.isStream).map(node => ({id: node.id, sink: node.isSink, audio: !!node.audio, ready: node.ready})),
                outputs: root.sinks.map(node => ({id: node.id, name: node.description || node.name})),
                apps: root.applications.map(app => ({key: app.key, name: app.name,
                    nodes: app.nodes.map(node => node.id), volume: root.appVolume(app), muted: root.appMuted(app)}))});
        }
        function setAppVolume(key: string, percent: int) {
            const app = root.applications.find(a => a.key === key);
            if (app) root.setAppVolume(app, percent / 100);
        }
        function toggleAppMute(key: string) {
            const app = root.applications.find(a => a.key === key);
            if (app) root.toggleAppMuted(app);
        }
        function selectOutput(id: int) {
            const sink = root.sinks.find(node => node.id === id);
            if (sink) root.setDefaultSink(sink);
        }
    }

    function init() {
    }
}
