import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import "studio" as Studio

Studio.Page {
    title: "Glass material"
    description: "Changes apply immediately."
    symbol: "blur_on"
    Studio.Card {
        Item {
            Layout.fillWidth: true; implicitHeight: 176
            Studio.GlassPreview { id: preview; width: 310; height: 176; anchors.left: parent.left }
            ColumnLayout {
                anchors { left: preview.right; right: parent.right; top: parent.top; bottom: parent.bottom; leftMargin: 24 }
                spacing: 10
                Studio.Label { text: "Make glass your own"; font.pixelSize: 19; font.weight: Font.DemiBold }
                Studio.Label { Layout.fillWidth: true; text: "Balance transparency and refraction for a clear, comfortable view."; wrapMode: Text.WordWrap; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant }
                Studio.Switch { objectName: "studio-glass-enabled"; text: "Enable glass refraction"; checked: GlassGadget.preferences.glassEnabled; onToggled: GlassGadget.updatePreference("glassEnabled", checked) }
            }
        }
    }
    Studio.Card {
        Studio.Label { text: "Material"; font.pixelSize: 16; font.weight: Font.DemiBold }
        Studio.PreferenceRow { title: "Glass opacity"; detail: "Balance readability and transparency"; valueText: Math.round(GlassGadget.preferences.tint * 100) + "%"; Studio.Slider { objectName: "studio-tint"; Layout.preferredWidth: 210; from: 0.25; to: 0.8; value: GlassGadget.preferences.tint; onMoved: GlassGadget.updatePreference("tint", value) } }
        Studio.PreferenceRow { title: "Edge refraction"; detail: "How strongly the background bends at the edges"; valueText: GlassGadget.preferences.refraction.toFixed(2); Studio.Slider { objectName: "studio-refraction"; Layout.preferredWidth: 210; from: 0; to: 1.2; value: GlassGadget.preferences.refraction; onMoved: GlassGadget.updatePreference("refraction", value) } }
        Studio.PreferenceRow { title: "Blur"; detail: "Soften details behind the glass"; valueText: GlassGadget.preferences.blur.toFixed(2); Studio.Slider { Layout.preferredWidth: 210; from: 0.2; to: 1.6; value: GlassGadget.preferences.blur; onMoved: GlassGadget.updatePreference("blur", value) } }
        Studio.PreferenceRow { title: "Color dispersion"; detail: "Subtle color separation along the edges"; valueText: Math.round(GlassGadget.preferences.fringe * 100) + "%"; Studio.Slider { Layout.preferredWidth: 210; from: 0; to: 0.35; value: GlassGadget.preferences.fringe; onMoved: GlassGadget.updatePreference("fringe", value) } }
    }
    Studio.Card {
        Studio.PreferenceRow { title: "Size and motion"; detail: "Adjust handset dimensions and transition timing"; Studio.Button { text: "Open controls"; icon: "gesture"; onClicked: GlassGadget.settingsIndex = 18 } }
    }
}
