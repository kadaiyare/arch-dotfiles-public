import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.modules.components

Item {
    id: root
    required property int workspaceId
    required property var overviewWindow
    required property var stage
    required property real cardWidth
    required property real cardHeight
    readonly property var members: DesktopOverview.windows.filter(w => w.workspace.id === workspaceId)
    readonly property var monitor: {
        const info = Hyprland.workspaceById[workspaceId];
        return Hyprland.monitorsInfo.find(m => m.name === info?.monitor)
            || Hyprland.monitorsInfo.find(m => m.name === overviewWindow.screen.name)
            || {x:0,y:0,width:overviewWindow.width,height:overviewWindow.height,scale:1,transform:0};
    }
    readonly property real desktopWidth: (monitor.transform % 2 ? monitor.height : monitor.width) / monitor.scale
    readonly property real desktopHeight: (monitor.transform % 2 ? monitor.width : monitor.height) / monitor.scale
    readonly property real previewScale: Math.min(canvas.width / desktopWidth, canvas.height / desktopHeight)
    readonly property bool dropHovered: overviewWindow.dropWorkspace === workspaceId
    readonly property bool inViewport: y + height > stage.contentY && y < stage.contentY + stage.height
    readonly property bool validDrop: dropHovered && overviewWindow.dragEntry?.workspace.id !== workspaceId
    property real targetX: (width - cardWidth) / 2
    property real targetY: 10
    width: parent ? parent.width : cardWidth
    height: cardHeight + 24

    function windowAt(point) {
        let winner = null;
        for (let i = 0; i < minis.count; ++i) {
            const item = minis.itemAt(i);
            if (!item || item.entry.address === overviewWindow.dragAddress) continue;
            const local = item.mapFromItem(overviewWindow.contentItem, point.x, point.y);
            if (local.x >= 0 && local.y >= 0 && local.x <= item.width && local.y <= item.height
                && (!winner || item.z > winner.z)) winner = item;
        }
        return winner?.entry.address ?? "";
    }
    function containsPoint(point) {
        const local = surface.mapFromItem(overviewWindow.contentItem, point.x, point.y);
        return local.x >= 0 && local.y >= 0 && local.x <= surface.width && local.y <= surface.height;
    }
    function geometry() {
        const p = surface.mapToItem(overviewWindow.contentItem, 0, 0);
        const c = canvas.mapToItem(overviewWindow.contentItem, 0, 0);
        return {workspace:workspaceId,x:p.x,y:p.y,width:surface.width,height:surface.height,
            blank:{x:c.x+canvas.width-8,y:c.y+canvas.height-8},
            windows:Array.from({length:minis.count}, (_, index) => {
                const item = minis.itemAt(index);
                if (!item) return null;
                const a = item.mapToItem(overviewWindow.contentItem, 0, 0);
                return {address:item.entry.address,x:a.x,y:a.y,width:item.width,height:item.height,z:item.z,opaque:item.color.a === 1};
            }).filter(Boolean)};
    }
    function capturePreview(address, path, raw) {
        for (let i = 0; i < minis.count; ++i) {
            const item = minis.itemAt(i);
            if (item?.entry.address === address) { item.capturePreview(path, raw); return; }
        }
    }

    Rectangle {
        id: surface
        x: root.targetX; y: root.targetY
        width: root.cardWidth; height: root.cardHeight
        radius: 18
        color: GlassStyle.background
        border.width: root.validDrop ? 2 : 1
        border.color: root.validDrop ? Appearance.m3colors.m3primary : GlassStyle.edge
        Behavior on border.color { enabled: Config.runtime.appearance.animations.enabled; ColorAnimation { duration: 120 } }
        opacity: overviewWindow.progress
        scale: 0.93 + 0.07 * overviewWindow.progress
        MouseArea { anchors.fill: parent; onClicked: DesktopOverview.activateWorkspace(root.workspaceId) }
        RowLayout {
            x: 16; y: 5; width: parent.width - 32; height: 28
            StyledText { text: DesktopOverview.workspaceLabel(root.workspaceId); font.pixelSize: 14; font.weight: Font.DemiBold; animate: false }
            MaterialSymbol { visible: root.workspaceId === Hyprland.focusedWorkspaceId; icon: "circle"; iconSize: 7; color: Appearance.m3colors.m3primary }
            Item { Layout.fillWidth: true }
            MaterialSymbol { visible: root.validDrop; icon: overviewWindow.dropWindow ? "swap_horiz" : "move_down"; iconSize: 17; color: Appearance.m3colors.m3primary }
            StyledText { text: root.validDrop ? (overviewWindow.dropWindow ? "重ねて入れ替え" : "ここへ移動") : root.members.length + " ウィンドウ"; font.pixelSize: 10; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
        }
        Rectangle {
            id: canvas
            x: 6; y: 36; width: parent.width - 12; height: parent.height - 42
            radius: 12
            clip: true
            color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.05)
            Image {
                anchors.fill: parent
                readonly property string path: String(WorkspaceWallpapers.pathForWorkspace(String(root.workspaceId), overviewWindow.screen.name) || "")
                readonly property string prepared: WorkspaceWallpapers.preparedPaths[path] || path
                property bool useFallback: false
                readonly property string resolved: useFallback ? overviewWindow.backdropPath : prepared
                onPreparedChanged: useFallback = false
                source: resolved ? (resolved.includes("://") ? resolved : "file://" + resolved) : ""
                onStatusChanged: if (status === Image.Error && !useFallback) useFallback = true
                sourceSize: Qt.size(canvas.width, canvas.height)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            MouseArea { anchors.fill: parent; onClicked: DesktopOverview.activateWorkspace(root.workspaceId) }
            Repeater {
                id: minis
                model: ScriptModel { values: root.members.map(w => w.address) }
                delegate: Rectangle {
                    id: mini
                    required property int index
                    required property string modelData
                    readonly property var entry: root.members.find(w => w.address === modelData) ?? {address:"",title:"",class:"",size:[100,100],at:[0,0],workspace:{id:0}}
                    readonly property var handle: DesktopOverview.nativeWindow(entry.address)?.wayland ?? null
                    readonly property bool matches: DesktopOverview.entries.some(w => w.address === entry.address)
                    readonly property bool selected: DesktopOverview.selected?.address === entry.address
                    readonly property bool swapping: root.validDrop && overviewWindow.dropWindow === entry.address
                    property bool settled: false
                    Component.onCompleted: settled = true
                    property point pressPoint
                    property bool dragged: false
                    function capturePreview(path, raw) { (raw ? preview : mini).grabToImage(result => result.saveToFile(path)); }
                    x: (canvas.width - root.desktopWidth * root.previewScale) / 2 + ((entry.at?.[0] ?? root.monitor.x) - root.monitor.x) * root.previewScale
                    y: (canvas.height - root.desktopHeight * root.previewScale) / 2 + ((entry.at?.[1] ?? root.monitor.y) - root.monitor.y) * root.previewScale
                    width: Math.max(30, (entry.size?.[0] ?? 100) * root.previewScale)
                    height: Math.max(24, (entry.size?.[1] ?? 100) * root.previewScale)
                    radius: 5
                    // App surfaces retain their alpha; flatten them onto an opaque preview matte.
                    color: overviewWindow.previewBase
                    z: (entry.pinned ? 2000000 : 0) + (entry.floating ? 1000000 : 0) + 100000 - Math.min(99999, entry.focusHistoryID < 0 ? 99999 : entry.focusHistoryID ?? 99999)
                    border.width: selected || swapping ? 2 : 1
                    border.color: selected || swapping ? Appearance.m3colors.m3primary : GlassStyle.edge
                    opacity: overviewWindow.dragAddress === entry.address ? 0.3 : matches ? 1 : 0.25
                    clip: true
                    Behavior on x { enabled: mini.settled && overviewWindow.motion && overviewWindow.progress >= 1; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on y { enabled: mini.settled && overviewWindow.motion && overviewWindow.progress >= 1; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on width { enabled: mini.settled && overviewWindow.motion && overviewWindow.progress >= 1; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on height { enabled: mini.settled && overviewWindow.motion && overviewWindow.progress >= 1; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    ScreencopyView {
                        id: preview
                        // Isolate the exported RGBA surface so Qt blends it with the opaque matte.
                        layer.enabled: true
                        layer.smooth: true
                        anchors.fill: parent
                        anchors.margins: mini.border.width
                        captureSource: root.inViewport ? mini.handle : null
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
                    Image { anchors.centerIn: parent; width: 24; height: 24; source: AppRegistry.iconForAppMeta(mini.entry); visible: !preview.hasContent }
                    Rectangle { anchors.fill: parent; color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.25); visible: mini.swapping }
                    MouseArea {
                        id: miniMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: DesktopOverview.opened
                        preventStealing: true
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        onPressed: mouse => { mini.pressPoint = Qt.point(mouse.x, mouse.y); mini.dragged = false; }
                        onPositionChanged: mouse => {
                            if (!pressed) return;
                            const dx = mouse.x - mini.pressPoint.x, dy = mouse.y - mini.pressPoint.y;
                            if (!mini.dragged && dx * dx + dy * dy < 64) return;
                            mini.dragged = true;
                            overviewWindow.dragAddress = mini.entry.address;
                            overviewWindow.updateDrag(mini.mapToItem(overviewWindow.contentItem, mouse.x, mouse.y));
                        }
                        onReleased: mouse => {
                            if (mini.dragged) overviewWindow.finishDrag(mini.mapToItem(overviewWindow.contentItem, mouse.x, mouse.y));
                            else DesktopOverview.activate(mini.entry.address);
                        }
                        onCanceled: overviewWindow.cancelDrag()
                    }
                    ToolTip {
                        visible: miniMouse.containsMouse && !miniMouse.pressed && !overviewWindow.dragAddress && root.inViewport
                        delay: 550
                        text: mini.entry.title || mini.entry.class
                        background: Rectangle { radius: 9; color: overviewWindow.previewBase; border.width: 1; border.color: GlassStyle.edge }
                        contentItem: StyledText { text: mini.entry.title || mini.entry.class; width: Math.min(implicitWidth, 320); wrapMode: Text.Wrap; font.pixelSize: 11; animate: false }
                    }
                }
            }
            StyledText { anchors.centerIn: parent; visible: root.members.length === 0; text: "ここへウィンドウを移動"; font.pixelSize: 12; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
        }
    }
}
