import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.components
import qs.modules.interface.codex
import qs.services
import "../../components/motion"

Item {
    id: root
    anchors.fill: parent

    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        GlassTabBar {
            Layout.fillWidth: true
            Layout.margins: 12
            tabs: [{key: "overview", label: "Overview", hover: true},
                   {key: "codex", label: "Codex", hover: true},
                   {key: "wallpapers", label: "背景"}]
            selectedKey: DesktopHub.page
            onActivated: key => DesktopHub.page = key
        }
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            SystemOverview {
                anchors.fill: parent
                visible: DesktopHub.page === "overview"
            }
            Loader {
                anchors.fill: parent
                active: DesktopHub.page === "wallpapers"
                opacity: wallpaperMotion.progress
                transform: Translate { x: wallpaperMotion.offset }
                RevealMotion { id: wallpaperMotion; shown: Globals.visiblility.sidebarLeft && DesktopHub.page === "wallpapers" }
                sourceComponent: WallpapersPage { }
            }
            Loader {
                anchors.fill: parent
                active: DesktopHub.page === "codex"
                opacity: codexMotion.progress
                transform: Translate { x: codexMotion.offset }
                RevealMotion { id: codexMotion; shown: Globals.visiblility.sidebarLeft && DesktopHub.page === "codex" }
                sourceComponent: CodexPanel { compact: true }
            }
        }
    }
}
