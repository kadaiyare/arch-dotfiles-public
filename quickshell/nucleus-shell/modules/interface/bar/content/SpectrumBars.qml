import QtQuick
import qs.config
import qs.services

Item {
    id: root
    property bool mirrored: false
    readonly property int bands: LumaSpectrum.bandCount
    readonly property bool active: LumaSpectrum.shouldRun && LumaSpectrum.running && LumaSpectrum.hasFrames
    readonly property real unitScale: Math.max(0.8, Config.runtime.appearance.font.scale)
    readonly property int barWidth: Math.max(1, Math.round(2 * unitScale))
    readonly property int barGap: Math.max(1, Math.round(1 * unitScale))
    readonly property int fullWidth: bands * barWidth + (bands - 1) * barGap

    property var peaks: Array(bands).fill(0)
    property var hold: Array(bands).fill(0)
    property var vel: Array(bands).fill(0)

    width: active ? fullWidth : 0
    height: Math.round(28 * unitScale)
    opacity: active ? 1 : 0
    clip: true

    // Two equal wings keep the date/time exactly at the screen centre.
    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 220 } }

    function resetPeaks() {
        for (let i = 0; i < bands; i++) {
            peaks[i] = 0;
            hold[i] = 0;
            vel[i] = 0;
        }
        canvas.requestPaint();
    }

    onActiveChanged: {
        if (!active)
            resetPeaks();
        else
            canvas.requestPaint();
    }

    Connections {
        target: LumaSpectrum
        function onLevelsChanged() {
            const levels = LumaSpectrum.levels;
            if (!levels || levels.length !== root.bands)
                return;
            for (let i = 0; i < root.bands; i++) {
                const v = levels[i] ?? 0;
                if (v >= root.peaks[i]) {
                    root.peaks[i] = v;
                    root.hold[i] = 14;
                    root.vel[i] = 0;
                } else if (root.hold[i] > 0) {
                    root.hold[i] -= 1;
                } else {
                    root.vel[i] += 0.0022;
                    root.peaks[i] = Math.max(v, root.peaks[i] - root.vel[i]);
                }
            }
            if (root.active || root.opacity > 0.01)
                canvas.requestPaint();
        }
        function onHasFramesChanged() {
            if (!LumaSpectrum.hasFrames)
                root.resetPeaks();
        }
    }

    Connections {
        target: Appearance
        function onDarkmodeChanged() {
            canvas.requestPaint();
        }
    }

    Canvas {
        id: canvas
        x: 0
        y: 0
        width: root.fullWidth
        height: root.height
        antialiasing: false

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            const n = root.bands;
            const bw = root.barWidth;
            const step = bw + root.barGap;
            const padTop = 3;
            const padBottom = 3;
            const baseY = Math.floor(height - padBottom);
            const maxH = Math.max(4, baseY - padTop);
            const dark = Appearance.darkmode;

            // Subtle 1px horizontal baseline.
            ctx.fillStyle = dark
                ? "rgba(180, 190, 254, 0.22)"
                : "rgba(114, 135, 253, 0.22)";
            ctx.fillRect(0, baseY, width, 1);

            const grad = ctx.createLinearGradient(0, baseY, 0, padTop);
            if (dark) {
                grad.addColorStop(0.0, "rgba(180, 190, 254, 0.40)");
                grad.addColorStop(0.6, "rgba(180, 190, 254, 0.86)");
                grad.addColorStop(1.0, "rgba(137, 220, 235, 0.98)");
            } else {
                grad.addColorStop(0.0, "rgba(114, 135, 253, 0.42)");
                grad.addColorStop(0.6, "rgba(114, 135, 253, 0.88)");
                grad.addColorStop(1.0, "rgba(30, 102, 245, 0.98)");
            }

            const levels = LumaSpectrum.levels;
            ctx.fillStyle = grad;
            for (let i = 0; i < n; i++) {
                const band = root.mirrored ? (n - 1 - i) : i;
                const v = Math.max(0, Math.min(1, levels[band] ?? 0));
                const bh = Math.round(v * maxH);
                if (bh >= 1) {
                    ctx.fillRect(i * step, baseY - bh, bw, bh);
                }
            }

            // Razor-sharp 1px peak-hold caps with gravity fall.
            for (let i = 0; i < n; i++) {
                const band = root.mirrored ? (n - 1 - i) : i;
                const pk = Math.max(0, Math.min(1, root.peaks[band] ?? 0));
                if (pk > 0.015) {
                    const py = Math.max(padTop - 1, baseY - Math.round(pk * maxH) - 1);
                    const alpha = Math.min(0.95, 0.35 + pk * 0.65);
                    ctx.fillStyle = dark
                        ? "rgba(239, 241, 245, " + alpha.toFixed(2) + ")"
                        : "rgba(30, 32, 48, " + alpha.toFixed(2) + ")";
                    ctx.fillRect(i * step, py, bw, 1);
                }
            }
        }
    }
}
