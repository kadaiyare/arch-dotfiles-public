import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services

Scope {
    id: root
    property bool initialized: false
    property bool brightnessRefreshPending: false
    property string kind: ""

    Timer {
        interval: 500
        running: true
        onTriggered: root.initialized = true
    }
    Timer {
        id: hideTimer
        interval: 1800
        onTriggered: osd.visible = false
    }

    function show(kind, level, title, icon, valueText) {
        if (DesktopOverview.keepAlive || !Config.runtime.overlays.enabled || !Number.isFinite(level))
            return;
        root.kind = kind;
        const focusedName = Hyprland.focusedMonitor?.name ?? "";
        osd.screen = Quickshell.screens.find(screen => screen.name === focusedName) ?? Quickshell.screens[0];
        osd.position = kind === "volume"
            ? Config.runtime.overlays.volumeOverlayPosition
            : Config.runtime.overlays.brightnessOverlayPosition;
        osd.level = level;
        osd.title = title;
        osd.icon = icon;
        osd.valueText = valueText;
        osd.visible = true;
        hideTimer.restart();
    }

    function showVolume() {
        if (!root.initialized || !Config.runtime.overlays.volumeOverlayEnabled || !Volume.defaultSink?.ready)
            return;
        const muted = Volume.muted;
        const level = muted ? 0 : Volume.volume;
        show("volume", level, muted ? "ミュート" : "音量",
            muted || level === 0 ? "volume_off" : level > 0.5 ? "volume_up" : "volume_down",
            muted ? "—" : Math.round(level * 100) + "%");
    }

    function showBrightness(level) {
        if (!root.initialized || !Config.runtime.overlays.brightnessOverlayEnabled)
            return;
        show("brightness", level, "明るさ", level > 0.66 ? "brightness_high" : level > 0.33 ? "brightness_medium" : "brightness_low",
            Math.round(level * 100) + "%");
    }

    function refreshBrightness() {
        if (brightnessRead.running) {
            brightnessRefreshPending = true;
            return;
        }
        brightnessRead.running = true;
    }

    Connections {
        target: DesktopOverview
        function onKeepAliveChanged() {
            if (DesktopOverview.keepAlive) {
                osd.visible = false;
                hideTimer.stop();
            }
        }
    }

    Connections {
        target: Volume
        function onVolumeChanged() { root.showVolume(); }
        function onMutedChanged() { root.showVolume(); }
    }
    Connections {
        target: Brightness
        function onBrightnessChanged() {
            const focusedName = Hyprland.focusedMonitor?.name ?? "";
            const monitor = Brightness.monitors.find(m => m.screen.name === focusedName) ?? Brightness.monitors[0];
            if (monitor?.ready)
                root.showBrightness(monitor.multipliedBrightness);
        }
    }

    // The brightness keys use brightnessctl directly; read its actual hardware value.
    Process {
        id: brightnessRead
        command: ["brightnessctl", "-m"]
        stdout: SplitParser {
            onRead: data => {
                const fields = data.trim().split(",");
                const maximum = Number(fields[4]);
                if (fields.length >= 5 && maximum > 0)
                    root.showBrightness(Number(fields[2]) / maximum);
            }
        }
        onExited: {
            if (root.brightnessRefreshPending) {
                root.brightnessRefreshPending = false;
                root.refreshBrightness();
            }
        }
    }

    IpcHandler {
        target: "osd"
        function brightness() { root.refreshBrightness(); }
        function volume() { root.showVolume(); }
        function status(): string {
            return JSON.stringify({visible: osd.visible, kind: root.kind, level: osd.level,
                text: osd.valueText, screen: osd.screen?.name ?? ""});
        }
    }

    GlassOsd { id: osd }
}
