import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.modules.components
import "studio" as Studio

Studio.Page {
    title: "Sound"
    description: "Output, microphone and per-app volume."
    symbol: "graphic_eq"
    Component.onCompleted: Volume.mixerViewCount++
    Component.onDestruction: Volume.mixerViewCount = Math.max(0, Volume.mixerViewCount - 1)
    Studio.Card {
        RowLayout {
            Layout.fillWidth: true; spacing: 16
            Rectangle { width: 58; height: 58; radius: 21; color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.12); MaterialSymbol { anchors.centerIn: parent; icon: "headphones"; iconSize: 30; color: Appearance.m3colors.m3primary } }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 5
                Studio.Label { text: "Output"; font.pixelSize: 23; font.weight: Font.DemiBold }
                Studio.Label { Layout.fillWidth: true; text: GlassGadget.deviceLabel(Volume.defaultSink?.description) || "No output device"; elide: Text.ElideRight; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
            }
            Studio.Label { text: Math.round(Volume.volume * 100) + "%"; font.pixelSize: 28; font.weight: Font.Light; color: Appearance.m3colors.m3primary }
            Studio.Button { text: Volume.muted ? "Muted" : "Mute"; icon: Volume.muted ? "volume_off" : "volume_up"; secondary: true; onClicked: Volume.toggleMuted() }
        }
        Studio.Slider { objectName: "studio-output-volume"; Layout.fillWidth: true; from: 0; to: 1; stepSize: 0.01; value: Volume.volume; onMoved: Volume.setVolume(value) }
        Studio.PreferenceRow {
            title: "Output device"
            detail: "Choose where audio plays"
            Studio.DropDown { Layout.preferredWidth: 380; model: Volume.sinks.map(node => GlassGadget.deviceLabel(node.description)); currentIndex: Volume.sinks.findIndex(node => node.name === Volume.defaultSink?.name); onSelectedIndexChanged: index => { if (Volume.sinks[index]) Volume.setDefaultSink(Volume.sinks[index]); } }
        }
    }
    Studio.Card {
        Studio.PreferenceRow {
            title: "Microphone"
            detail: GlassGadget.deviceLabel(Volume.defaultSource?.description) || "No input device"
            valueText: Math.round((Volume.defaultSource?.audio?.volume || 0) * 100) + "%"
            Studio.Button { text: Volume.defaultSource?.audio?.muted ? "Unmute microphone" : "Mute microphone"; icon: Volume.defaultSource?.audio?.muted ? "mic_off" : "mic"; secondary: true; enabled: !!Volume.defaultSource; onClicked: Volume.toggleMuted(Volume.defaultSource) }
        }
        Studio.Slider { objectName: "studio-input-volume"; Layout.fillWidth: true; from: 0; to: 1; stepSize: 0.01; value: Volume.defaultSource?.audio?.volume || 0; enabled: !!Volume.defaultSource; onMoved: Volume.setSourceVolume(value) }
        Studio.PreferenceRow { title: "Input device"; Studio.DropDown { Layout.preferredWidth: 380; model: Volume.sources.map(node => GlassGadget.deviceLabel(node.description)); currentIndex: Volume.sources.findIndex(node => node.name === Volume.defaultSource?.name); onSelectedIndexChanged: index => { if (Volume.sources[index]) Volume.setDefaultSource(Volume.sources[index]); } } }
    }
    Studio.Card {
        Studio.Label { text: "App volume"; font.pixelSize: 17; font.weight: Font.DemiBold }
        Studio.Label { visible: Volume.applications.length === 0; text: "Apps appear here when they play audio."; font.pixelSize: 12; color: Appearance.m3colors.m3onSurfaceVariant }
        Repeater {
            model: Volume.applications
            delegate: Studio.PreferenceRow {
                required property var modelData
                title: modelData.name; detail: modelData.nodes.length > 1 ? modelData.nodes.length + " audio streams" : Volume.appDetail(modelData)
                valueText: Math.round(Volume.appVolume(modelData) * 100) + "%"
                Studio.Slider { Layout.preferredWidth: 200; from: 0; to: 1; stepSize: 0.01; value: Volume.appVolume(modelData); onMoved: Volume.setAppVolume(modelData, value) }
                Studio.Button { implicitWidth: 42; icon: Volume.appMuted(modelData) ? "volume_off" : "volume_up"; secondary: true; onClicked: Volume.toggleAppMuted(modelData) }
            }
        }
    }
}
