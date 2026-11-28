import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.modules.components

Item {
    id: root
    required property var entry
    required property int entryIndex
    required property var stage
    required property var overviewWindow
    required property real openProgress
    required property real cardWidth
    required property real cardHeight
    property point origin: Qt.point(0, 0)
    readonly property bool selected: DesktopOverview.selected?.address === entry.address
    readonly property bool launching: DesktopOverview.exitAddress === entry.address
    readonly property var nativeWindow: DesktopOverview.nativeWindow(entry.address)
    readonly property var handle: nativeWindow?.wayland ?? null
    readonly property bool inViewport: y + height >= stage.contentY && y <= stage.contentY + stage.height
    readonly property real sourceWidth: Math.max(100, entry.size?.[0] ?? cardWidth)
    readonly property real sourceHeight: Math.max(100, entry.size?.[1] ?? cardHeight)
    readonly property real sourceX: Math.max(0, Math.min(overviewWindow.width - 100, (entry.at?.[0] ?? 0) - (overviewWindow.screen?.x ?? 0)))
    readonly property real sourceY: Math.max(0, Math.min(overviewWindow.height - 100, (entry.at?.[1] ?? 0) - (overviewWindow.screen?.y ?? 0)))
    readonly property real targetX: (width - cardWidth) / 2
    readonly property real targetY: 10
    width: stage.cellWidth
    height: stage.cellHeight
    z: launching ? 100 : selected ? 2 : 1
    function updateOrigin() { Qt.callLater(() => { origin = root.mapToItem(overviewWindow.contentItem, 0, 0); }); }
    Component.onCompleted: updateOrigin()
    onXChanged: updateOrigin()
    onYChanged: updateOrigin()
    onWidthChanged: updateOrigin()
    onHeightChanged: updateOrigin()
    Connections { target: root.stage; function onContentYChanged() { root.updateOrigin(); } }

    Rectangle {
        id: card
        objectName: "overview-card-" + root.entry.address
        x: root.targetX + (1 - root.openProgress) * (root.sourceX - root.origin.x - root.targetX)
        y: root.targetY + (1 - root.openProgress) * (root.sourceY - root.origin.y - root.targetY)
        width: root.cardWidth
        height: root.cardHeight
        transformOrigin: Item.TopLeft
        transform: Scale {
            xScale: 1 + (root.sourceWidth / root.cardWidth - 1) * (1 - root.openProgress)
            yScale: 1 + (root.sourceHeight / root.cardHeight - 1) * (1 - root.openProgress)
        }
        opacity: root.launching ? 1 : root.openProgress
        radius: 20
        color: GlassStyle.tint(Appearance.m3colors.m3surface, 0.92)
        border.width: root.selected ? 2 : 1
        border.color: root.selected ? Appearance.m3colors.m3primary : GlassStyle.edge
        clip: true

        Rectangle {
            x: 6; y: 6; width: parent.width - 12; height: parent.height - 12 - 48 * root.openProgress
            radius: 15
            color: root.overviewWindow.previewBase
            clip: true
            Loader {
                id: captureLoader
                anchors.fill: parent
                active: root.inViewport && !!root.handle
                sourceComponent: ScreencopyView {
                    id: preview
                    layer.enabled: true
                    layer.smooth: true
                    captureSource: root.handle
                    constraintSize: Qt.size(width, height)
                    live: DesktopOverview.opened && root.inViewport
                    paintCursor: false
                    property bool counted: false
                    onHasContentChanged: {
                        if (hasContent !== counted) {
                            DesktopOverview.previewCount += hasContent ? 1 : -1;
                            counted = hasContent;
                        }
                    }
                    Component.onDestruction: if (counted) DesktopOverview.previewCount = Math.max(0, DesktopOverview.previewCount - 1)
                }
            }
            Column {
                anchors.centerIn: parent
                spacing: 10
                visible: !captureLoader.item?.hasContent
                Image { anchors.horizontalCenter: parent.horizontalCenter; width: 48; height: 48; source: AppRegistry.iconForAppMeta(root.entry) }
                StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: root.handle ? "プレビューを準備中" : "プレビュー未対応"; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
            }
        }
        RowLayout {
            x: 16; y: parent.height - 48; width: parent.width - 32; height: 40
            opacity: root.openProgress
            spacing: 10
            Image { Layout.preferredWidth: 26; Layout.preferredHeight: 26; source: AppRegistry.iconForAppMeta(root.entry); asynchronous: true }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 1
                StyledText { Layout.fillWidth: true; text: root.entry.title || root.entry.class; elide: Text.ElideRight; font.pixelSize: 12; font.weight: Font.DemiBold; animate: false }
                StyledText { Layout.fillWidth: true; text: (root.entry.class || "アプリ") + "  ·  " + DesktopOverview.workspaceLabel(root.entry.workspace.id); elide: Text.ElideRight; font.pixelSize: 10; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
            }
            MaterialSymbol { icon: root.selected ? "arrow_outward" : ""; iconSize: 19; color: Appearance.m3colors.m3primary }
        }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            enabled: DesktopOverview.opened
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: if (containsMouse && root.openProgress >= 1) DesktopOverview.selectedIndex = root.entryIndex
            onClicked: DesktopOverview.activate(root.entry.address)
        }
    }
}
