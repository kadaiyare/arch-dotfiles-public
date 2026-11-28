import QtQuick
import QtQuick.Controls as Controls
import qs.config
import qs.modules.components

Controls.ComboBox {
    id: root
    property string label: "Select"
    signal selectedIndexChanged(int index)
    implicitWidth: 200; implicitHeight: 44
    font.family: "Noto Sans"; font.pixelSize: 12
    // Only user activation writes preferences. Constructing a page must not
    // change an output device, reset an option, or break a currentIndex binding.
    onActivated: index => selectedIndexChanged(index)
    background: Rectangle { radius: 14; color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.06); border.width: 1; border.color: root.activeFocus ? Appearance.m3colors.m3primary : GlassStyle.edge }
    contentItem: Label { leftPadding: 14; rightPadding: 32; text: root.currentIndex >= 0 ? root.currentText : root.label; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
    indicator: MaterialSymbol { x: root.width - width - 12; y: (root.height - height) / 2; icon: "expand_more"; iconSize: 18; color: Appearance.m3colors.m3onSurfaceVariant }
    delegate: Controls.ItemDelegate {
        required property int index
        width: root.width; height: 42
        contentItem: Label { text: root.textAt(index); elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter }
        background: Rectangle { radius: 10; color: parent.highlighted ? GlassStyle.tint(Appearance.m3colors.m3primary, 0.14) : "transparent" }
        highlighted: root.highlightedIndex === index
    }
    popup: Controls.Popup {
        y: root.height + 6; width: root.width; padding: 6
        implicitHeight: Math.min(290, entries.contentHeight + 12)
        background: Rectangle { radius: 18; color: Appearance.m3colors.m3surface; border.width: 1; border.color: GlassStyle.edge }
        contentItem: ListView { id: entries; clip: true; model: root.popup.visible ? root.delegateModel : null; currentIndex: root.highlightedIndex; Controls.ScrollBar.vertical: Controls.ScrollBar {} }
    }
}
