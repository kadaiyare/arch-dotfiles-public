pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris as Media
import qs.config

Singleton {
    id: root

    readonly property int bandCount: 48
    readonly property var lumaPlayer: {
        const players = Media.Mpris.players.values.filter(p => p.dbusName.startsWith("org.mpris.MediaPlayer2.luma.instance"));
        return players.find(p => p.playbackState === Media.MprisPlaybackState.Playing) ?? players[0] ?? null;
    }
    readonly property string playerName: lumaPlayer?.dbusName ?? ""
    readonly property string processId: playerName.match(/\.instance(\d+)$/)?.[1] ?? ""
    readonly property bool playing: lumaPlayer?.playbackState === Media.MprisPlaybackState.Playing
    readonly property bool shouldRun: Config.initialized && Config.runtime.bar.enabled
        && Config.runtime.appearance.animations.enabled && playing && processId !== ""
    readonly property bool running: analyzer.running
    property var levels: Array(bandCount).fill(0)
    property bool hasFrames: false
    property double lastFrame: 0
    property int receivedFrames: 0
    property string error: ""
    property int failures: 0

    function reset() {
        levels = Array(bandCount).fill(0);
        hasFrames = false;
        lastFrame = 0;
    }
    function sync() {
        retry.stop();
        analyzer.running = false;
        reset();
        failures = 0;
        error = "";
        // Wait until an old child has exited before launching a different PID.
        startDelay.restart();
    }
    function readFrame(text) {
        const line = text.trim();
        if (line === "@idle") {
            reset();
            return;
        }
        const parts = line.split(";");
        if (parts.length !== root.bandCount)
            return;
        const values = parts.map(value => Number(value));
        if (values.some(value => !Number.isFinite(value) || value < 0 || value > 1000))
            return;
        levels = values.map(value => value / 1000);
        lastFrame = Date.now();
        receivedFrames += 1;
        hasFrames = true;
        failures = 0;
        error = "";
    }

    onShouldRunChanged: sync()
    onProcessIdChanged: sync()
    Component.onCompleted: sync()

    Timer {
        id: startDelay
        interval: 100
        onTriggered: {
            if (root.shouldRun && !analyzer.running) {
                analyzer.command = [Quickshell.env("HOME") + "/.local/lib/luma-spectrum/luma-spectrum", "--pid", root.processId];
                analyzer.running = true;
            }
        }
    }
    Timer {
        id: retry
        interval: Math.min(30000, 1000 * Math.pow(2, root.failures))
        onTriggered: startDelay.restart()
    }
    Timer {
        interval: 1000
        repeat: true
        running: analyzer.running
        onTriggered: {
            if (root.hasFrames && Date.now() - root.lastFrame > 1500)
                root.reset();
        }
    }
    Process {
        id: analyzer
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: text => root.readFrame(text)
        }
        stderr: SplitParser {
            splitMarker: "\n"
            onRead: text => { root.error = text.trim(); }
        }
        onExited: (code, status) => {
            root.reset();
            if (root.shouldRun) {
                root.failures += 1;
                retry.restart();
            }
        }
    }
    IpcHandler {
        target: "lumaSpectrum"
        function status(): string {
            return JSON.stringify({player: root.playerName, playing: root.playing,
                running: root.running, hasFrames: root.hasFrames,
                bands: root.bandCount,
                frames: root.receivedFrames, levels: root.levels,
                error: root.error, analyzerPid: analyzer.processId});
        }
    }
}
