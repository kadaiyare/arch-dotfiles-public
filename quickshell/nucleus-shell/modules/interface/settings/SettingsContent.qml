import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import qs.config
import qs.services
import qs.modules.components
import "studio" as Studio

Item {
    id: root
    readonly property int selectedIndex: GlassGadget.settingsIndex
    readonly property var pages: ["BluetoothConfig.qml", "NetworkConfig.qml", "AudioConfig.qml", "AppearanceConfig.qml", "BarConfig.qml", "DockConfig.qml", "WallpaperConfig.qml", "LauncherConfig.qml", "NotificationConfig.qml", "Plugins.qml", "Store.qml", "MiscConfig.qml", "About.qml", "StudioHome.qml", "GlassConfig.qml", "AppearanceAdvanced.qml", "SpaceConfig.qml", "ConnectionsConfig.qml", "BehaviorConfig.qml"]
    readonly property var menuModel: [
        {page:13,icon:"space_dashboard",label:"Studio",alias:"Home",detail:"Personalize your desktop.",keywords:"home ホーム"},
        {page:14,icon:"blur_on",label:"Material",alias:"Glass",detail:"Adjust the look and feel of glass.",keywords:"glass opacity blur ガラス 素材 透明 ぼかし"},
        {page:3,icon:"palette",label:"Theme",alias:"Appearance",detail:"Catppuccin colors for day and night.",keywords:"theme colors light dark テーマ 色 外観"},
        {page:16,icon:"view_quilt",label:"Space",alias:"Space",detail:"Personalize your workspaces and top bar.",keywords:"wallpaper background workspace bar 壁紙 背景 空間 バー"},
        {page:2,icon:"graphic_eq",label:"Sound",alias:"Audio",detail:"Output, microphone and per-app volume.",keywords:"sound volume output input mic 音量 サウンド マイク 出力 入力"},
        {page:17,icon:"hub",label:"Connections",alias:"Connections",detail:"Networks and nearby devices.",keywords:"wifi bluetooth network internet 接続 通信 ネットワーク"},
        {page:8,icon:"notifications",label:"Notifications",alias:"Notifications",detail:"Choose which notifications to receive.",keywords:"notification dnd osd 通知 音量 表示"},
        {page:18,icon:"gesture",label:"Controls",alias:"Behavior",detail:"Quick controls on the right. Settings in the center.",keywords:"motion animation size interface 動き 操作 サイズ 振る舞い"}
    ]
    readonly property var selected: menuModel.find(item => item.page === selectedIndex) || menuModel[0]
    readonly property var filtered: menuModel.filter(item => !search.text || (item.label + " " + item.alias + " " + item.keywords).toLowerCase().includes(search.text.toLowerCase()))
    function selectMenu() {
        if (!GlassGadget.settingsMenu) return;
        const name = GlassGadget.settingsMenu.toLowerCase();
        const alias = {network:"connections",bluetooth:"connections",wallpapers:"space",bar:"space",colors:"appearance"}[name] || name;
        const found = menuModel.find(item => item.label.toLowerCase() === alias || item.alias.toLowerCase() === alias);
        if (found) GlassGadget.settingsIndex = found.page;
    }
    Component.onCompleted: selectMenu()
    Connections { target: GlassGadget; function onSettingsMenuChanged() { root.selectMenu(); } }
    Rectangle {
        id: navigation
        width: 86; anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        radius: 28
        color: GlassStyle.tint(Appearance.darkmode ? "#313244" : "#ffffff", Appearance.darkmode ? 0.42 : 0.34)
        border.width: 1; border.color: GlassStyle.edge
        Studio.Label { anchors.horizontalCenter: parent.horizontalCenter; y: 6; text: "F"; font.family: "Outfit"; font.pixelSize: 34; font.weight: Font.Light; color: Appearance.m3colors.m3primary }
        Studio.Label { anchors.horizontalCenter: parent.horizontalCenter; y: 45; text: "STUDIO"; font.pixelSize: 8; font.letterSpacing: 1.5; color: Appearance.m3colors.m3onSurfaceVariant }
        ListView {
            id: list; x: 7; y: 70; width: parent.width - 14; height: parent.height - 84
            clip: true; spacing: 5; model: root.filtered
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Button {
                id: entry
                required property var modelData
                objectName: "studio-nav-" + modelData.page
                width: list.width; height: 58
                hoverEnabled: true
                Accessible.name: modelData.label
                background: Rectangle {
                    radius: 19
                    color: GlassStyle.tint(Appearance.m3colors.m3primary, root.selectedIndex === entry.modelData.page ? 0.18 : entry.hovered ? 0.07 : 0)
                    border.width: entry.activeFocus ? 1 : 0; border.color: Appearance.m3colors.m3primary
                }
                contentItem: Item {
                    MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; y: 5; icon: entry.modelData.icon; iconSize: 24; color: root.selectedIndex === entry.modelData.page ? Appearance.m3colors.m3primary : Appearance.m3colors.m3onSurfaceVariant }
                    Studio.Label { width: parent.width; y: 33; text: entry.modelData.label; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 9; color: Appearance.m3colors.m3onSurface }
                }
                onClicked: GlassGadget.settingsIndex = modelData.page
            }
        }
    }
    TextField {
        id: search; objectName: "studio-search"; z: 3
        x: parent.width - width - 24; y: 8; width: 200; height: 36
        placeholderText: "Search..."; font.family: "Noto Sans"; font.pixelSize: 11
        color: Appearance.m3colors.m3onSurface; placeholderTextColor: Appearance.m3colors.m3onSurfaceVariant
        leftPadding: 35; rightPadding: 12; selectByMouse: true
        background: Rectangle { radius: 18; color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.055); border.width: 1; border.color: search.activeFocus ? Appearance.m3colors.m3primary : GlassStyle.edge }
        MaterialSymbol { x: 10; anchors.verticalCenter: parent.verticalCenter; icon: "search"; iconSize: 18; color: Appearance.m3colors.m3onSurfaceVariant }
        Keys.onReturnPressed: { if (root.filtered.length) { GlassGadget.settingsIndex = root.filtered[0].page; clear(); } }
        Keys.onEscapePressed: event => { if (text) { clear(); event.accepted = true; } else event.accepted = false; }
    }
    Loader {
        id: pageLoader
        anchors { left: navigation.right; right: parent.right; top: parent.top; bottom: parent.bottom; leftMargin: 8 }
        source: Qt.resolvedUrl(root.pages[root.selectedIndex] || "StudioHome.qml")
    }
    IpcHandler {
        target: "settingsStudio"
        function select(menu: string) { GlassGadget.settingsMenu = menu; root.selectMenu(); }
        function filter(text: string) { search.text = text; }
        function status(): string {
            const controls = [];
            function visit(item) {
                if (!item?.visible) return;
                if (item.objectName?.startsWith("studio-")) {
                    const p = item.mapToItem(root.Window.window.contentItem, item.width / 2, item.height / 2);
                    controls.push({name:item.objectName,x:p.x,y:p.y,width:item.width,height:item.height});
                }
                for (const child of item.children || []) visit(child);
            }
            visit(root);
            return JSON.stringify({page:root.selectedIndex,label:root.selected.label,loaded:pageLoader.status === Loader.Ready,search:search.text,results:root.filtered.map(item => item.page),width:pageLoader.width,height:pageLoader.height,controls:controls});
        }
    }
}
