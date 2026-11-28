import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.config
import qs.services
import qs.modules.components
import "../bar"
import "."

PanelWindow {
    id: window
    screen: Quickshell.screens.find(s => s.name === DesktopOverview.displayName) || Quickshell.screens[0]
    anchors { top: true; left: true; right: true; bottom: true }
    // A fully opaque base keeps applications out of view, even while the image loads.
    color: Appearance.m3colors.m3surface
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "nucleus:overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: DesktopOverview.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    readonly property bool allMode: DesktopOverview.workspaceFilter === 0
    property string dragAddress: ""
    property point dragPoint: Qt.point(0, 0)
    property int dropWorkspace: 0
    property string dropWindow: ""
    readonly property var dragEntry: DesktopOverview.windows.find(w => w.address === dragAddress) ?? null
    property real progress: 0
    readonly property bool motion: Config.runtime.appearance.animations.enabled
    readonly property color previewBase: Qt.rgba(Appearance.m3colors.m3surface.r, Appearance.m3colors.m3surface.g, Appearance.m3colors.m3surface.b, 1)
    readonly property real backdropBlur: 0
    readonly property string backdropPath: String(WorkspaceWallpapers.renderPathFor(screen.name) || "")
    Behavior on progress { enabled: window.motion; NumberAnimation { duration: DesktopOverview.opened ? 390 : 280; easing.type: Easing.OutQuint } }
    Component.onCompleted: {
        DesktopOverview.viewCount++;
        Qt.callLater(() => { progress = DesktopOverview.opened ? 1 : 0; search.forceActiveFocus(); });
    }
    Component.onDestruction: DesktopOverview.viewCount = Math.max(0, DesktopOverview.viewCount - 1)
    Connections {
        target: DesktopOverview
        function onOpenedChanged() {
            window.progress = DesktopOverview.opened ? 1 : 0;
            if (!DesktopOverview.opened) window.cancelDrag();
            if (DesktopOverview.opened) Qt.callLater(() => search.forceActiveFocus());
        }
        function onSelectedIndexChanged() {
            if (!DesktopOverview.opened) return;
            if (window.allMode && DesktopOverview.selected) {
                const index = DesktopOverview.workspaceIds.indexOf(DesktopOverview.selected.workspace.id);
                if (index >= 0) workspaceGrid.positionViewAtIndex(index, GridView.Contain);
            } else if (!window.allMode) grid.positionViewAtIndex(DesktopOverview.selectedIndex, GridView.Contain);
        }
    }
    function handleKey(event) {
        if (event.key === Qt.Key_Escape) {
            DesktopOverview.hide(); event.accepted = true; return;
        }
        if (search.preeditText.length > 0) return;
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            DesktopOverview.activateSelected(); event.accepted = true;
        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            DesktopOverview.moveSelection((event.modifiers & Qt.ShiftModifier) || event.key === Qt.Key_Backtab ? -1 : 1); event.accepted = true;
        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Up) {
            DesktopOverview.moveSelection(event.key === Qt.Key_Down ? grid.columns : -grid.columns); event.accepted = true;
        } else if (!search.text && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
            DesktopOverview.moveSelection(event.key === Qt.Key_Right ? 1 : -1); event.accepted = true;
        }
    }
    function focusSearch() { search.forceActiveFocus(); }
    function cancelDrag() { dragAddress = ""; dropWorkspace = 0; dropWindow = ""; }
    function updateDrag(point) {
        dragPoint = point;
        dropWorkspace = 0;
        dropWindow = "";
        for (let i = 0; i < workspaceGrid.count; ++i) {
            const card = workspaceGrid.itemAtIndex(i);
            if (card && card.containsPoint(point)) {
                dropWorkspace = card.workspaceId;
                dropWindow = card.windowAt(point);
                break;
            }
        }
    }
    function finishDrag(point) {
        updateDrag(point);
        const source = dragAddress, target = dropWindow, workspace = dropWorkspace;
        cancelDrag();
        if (source && target) DesktopOverview.swapWindows(source, target);
        else if (source && workspace) DesktopOverview.moveWindow(source, workspace);
        search.forceActiveFocus();
    }
    Timer {
        interval: 20
        repeat: true
        running: !!window.dragAddress && workspaceGrid.contentHeight > workspaceGrid.height
        onTriggered: {
            const top = workspaceGrid.mapToItem(window.contentItem, 0, 0).y;
            const y = window.dragPoint.y;
            const delta = y < top + 36 ? -14 : y > top + workspaceGrid.height - 36 ? 14 : 0;
            if (!delta) return;
            workspaceGrid.contentY = Math.max(0, Math.min(workspaceGrid.contentHeight - workspaceGrid.height, workspaceGrid.contentY + delta));
            window.updateDrag(window.dragPoint);
        }
    }
    IpcHandler {
        target: "overviewView"
        function capturePreview(address: string, path: string, raw: bool) {
            for (let i = 0; i < workspaceGrid.count; ++i) workspaceGrid.itemAtIndex(i)?.capturePreview(address, path, raw);
        }
        function status(): string {
            return JSON.stringify({progress:window.progress,mode:window.allMode ? "workspaces" : "windows",columns:window.allMode ? workspaceGrid.columns : grid.columns,rows:window.allMode ? workspaceGrid.rows : grid.rows,focus:search.activeFocus,
                backdrop:{ready:backdrop.status === Image.Ready,opaque:window.color.a === 1,blur:window.backdropBlur},
                workspaces:Array.from({length:workspaceGrid.count}, (_, index) => workspaceGrid.itemAtIndex(index)?.geometry()).filter(Boolean),
                dragging:window.dragAddress,dropWorkspace:window.dropWorkspace,dropWindow:window.dropWindow,
                cards:DesktopOverview.entries.map((entry, index) => {
                    const item = grid.itemAtIndex(index);
                    const point = item ? item.mapToItem(window.contentItem, item.targetX, item.targetY) : Qt.point(-1,-1);
                    return {address:entry.address,x:point.x,y:point.y,width:grid.previewWidth,height:grid.previewHeight};
                })});
        }
    }

    Image {
        id: backdrop
        anchors.fill: parent
        source: window.backdropPath ? (window.backdropPath.includes("://") ? window.backdropPath : "file://" + window.backdropPath) : ""
        sourceSize: Qt.size(window.width, window.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle { anchors.fill: parent; color: GlassStyle.tint(Appearance.m3colors.m3surface, 0.04) }
    MouseArea { anchors.fill: parent; enabled: DesktopOverview.opened; onClicked: DesktopOverview.hide() }

    IslandButton {
        x: parent.width - 76; y: 28
        symbol: "close"; text: "一覧を閉じる"
        opacity: window.progress
        onClicked: DesktopOverview.hide()
    }

    Item {
        id: stage
        clip: window.progress >= 1
        x: Math.max(32, (parent.width - 1720) / 2); y: 64
        width: Math.min(1720, parent.width - 64)
        height: Math.max(200, parent.height - 204)
        GridView {
            id: workspaceGrid
            readonly property var fitted: {
                const count = Math.max(1, DesktopOverview.workspaceIds.length), aspect = window.width / window.height;
                let best = {columns:1,width:200,score:0};
                for (let columns = 1; columns <= (width >= 1100 ? 4 : 3); columns++) {
                    const rows = Math.ceil(count / columns);
                    const w = Math.max(140, Math.min(width / columns - 28, (stage.height / Math.min(rows, 3) - 66) * aspect));
                    const score = w * w * Math.min(1, 3 / rows);
                    if (score > best.score) best = {columns:columns,width:w,score:score};
                }
                return best;
            }
            readonly property int columns: fitted.columns
            readonly property int rows: Math.max(1, Math.ceil(DesktopOverview.workspaceIds.length / columns))
            readonly property real previewWidth: fitted.width
            readonly property real previewHeight: previewWidth * window.height / window.width + 42
            anchors.centerIn: parent
            width: parent.width
            height: Math.min(parent.height, rows * cellHeight)
            cellWidth: width / columns
            cellHeight: previewHeight + 24
            model: ScriptModel { values: window.allMode ? DesktopOverview.workspaceIds : [] }
            visible: window.allMode
            interactive: !window.dragAddress
            clip: false
            cacheBuffer: 0
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            move: Transition { NumberAnimation { properties: "x,y"; duration: window.motion ? 220 : 0; easing.type: Easing.OutCubic } }
            moveDisplaced: Transition { NumberAnimation { properties: "x,y"; duration: window.motion ? 220 : 0; easing.type: Easing.OutCubic } }
            addDisplaced: Transition { NumberAnimation { properties: "x,y"; duration: window.motion ? 220 : 0; easing.type: Easing.OutCubic } }
            delegate: WorkspaceCard {
                required property int modelData
                workspaceId: modelData
                stage: workspaceGrid
                overviewWindow: window
                width: workspaceGrid.cellWidth
                cardWidth: workspaceGrid.previewWidth
                cardHeight: workspaceGrid.previewHeight
            }
        }
        GridView {
            id: grid
            visible: !window.allMode
            readonly property int columns: DesktopOverview.entries.length <= 1 ? 1 : DesktopOverview.entries.length <= 4 ? 2 : width >= 1300 ? 3 : 2
            readonly property int rows: Math.max(1, Math.ceil(DesktopOverview.entries.length / columns))
            readonly property real previewWidth: Math.min(900, width / columns - 28)
            readonly property real previewHeight: Math.max(150, Math.min(500, previewWidth * 0.56 + 54, stage.height / Math.min(2, rows) - 24))
            anchors.centerIn: parent
            width: parent.width
            height: Math.min(parent.height, rows * cellHeight)
            cellWidth: width / columns
            cellHeight: previewHeight + 24
            model: window.allMode ? 0 : DesktopOverview.entries.length
            clip: false
            cacheBuffer: 0
            boundsBehavior: Flickable.StopAtBounds
            enabled: DesktopOverview.opened
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: WindowCard {
                required property int index
                entry: DesktopOverview.entries[index] ?? ({address:"",title:"",class:"",workspace:{id:0},size:[100,100],at:[0,0]})
                entryIndex: index
                stage: grid
                overviewWindow: window
                openProgress: window.progress
                cardWidth: grid.previewWidth
                cardHeight: grid.previewHeight
            }
        }
        Column {
            anchors.centerIn: parent
            spacing: 16
            opacity: window.progress
            visible: !window.allMode && DesktopOverview.entries.length === 0
            MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; icon: "search_off"; iconSize: 48; color: Appearance.m3colors.m3primary }
            StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: DesktopOverview.query ? "一致するウィンドウがありません" : "このワークスペースにウィンドウはありません"; font.pixelSize: 18; animate: false }
            StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: DesktopOverview.workspaceFilter > 0 ? "Enterでこのワークスペースへ移動" : "検索語やワークスペースを変えてみてください"; font.pixelSize: 12; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
        }
    }

    TextField {
        id: search
        objectName: "overview-search"
        x: (parent.width - width) / 2; y: parent.height - 106
        width: Math.min(640, parent.width - 96); height: 56
        opacity: window.progress
        transform: Translate { y: (1 - window.progress) * 24 }
        enabled: DesktopOverview.opened
        text: DesktopOverview.query
        placeholderText: "タイトル・アプリ名でウィンドウを検索…"
        Accessible.name: "ウィンドウを検索"
        leftPadding: 22; rightPadding: 22
        color: Appearance.m3colors.m3onSurface
        placeholderTextColor: Appearance.m3colors.m3onSurfaceVariant
        font.family: Metrics.fontFamily("main")
        font.pixelSize: 15
        selectByMouse: true
        background: Rectangle { radius: 22; color: GlassStyle.background; border.width: 1; border.color: Appearance.m3colors.m3primary }
        onTextEdited: DesktopOverview.query = text
        Keys.priority: Keys.BeforeItem
        Keys.onPressed: event => window.handleKey(event)
    }
    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 36
        opacity: window.progress
        text: window.dragAddress ? (window.dropWindow ? "ここへ重ねるとウィンドウを入れ替え" : "空いている場所へドロップして移動") : DesktopOverview.lastAction || "ドラッグで移動 · ウィンドウに重ねて入れ替え    Enter で開く    Esc で戻る"
        font.pixelSize: 11
        color: Appearance.m3colors.m3onSurfaceVariant
        animate: false
    }
    Rectangle {
        x: window.dragPoint.x - width / 2; y: window.dragPoint.y - height / 2
        width: 220; height: 148
        z: 1000
        visible: !!window.dragAddress
        radius: 14
        color: window.previewBase
        border.width: 2; border.color: Appearance.m3colors.m3primary
        clip: true
        Loader {
            anchors.fill: parent; anchors.margins: 4
            active: !!window.dragAddress
            sourceComponent: ScreencopyView {
                layer.enabled: true
                layer.smooth: true
                captureSource: DesktopOverview.nativeWindow(window.dragAddress)?.wayland ?? null
                constraintSize: Qt.size(width, height)
                live: false
                paintCursor: false
            }
        }
        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
            height: 24
        color: window.previewBase
            StyledText { anchors.centerIn: parent; width: parent.width - 16; text: window.dragEntry?.title ?? ""; elide: Text.ElideRight; font.pixelSize: 10; animate: false }
        }
    }

}
