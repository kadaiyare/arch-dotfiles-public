import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import qs.config
import qs.modules.components
import qs.services

Item {
    id: root
    implicitWidth: 30
    implicitHeight: ConfigResolver.bar(screen?.name ?? "").modules.height
    property string error: ""

    function activate() {
        if (launcher.running) return;
        error = "";
        launcher.running = true;
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: 8
        color: mouse.containsMouse ? GlassStyle.tint(Appearance.m3colors.m3primary, 0.14) : "transparent"
    }
    Image {
        id: logo
        anchors.centerIn: parent
        source: Quickshell.iconPath("discord")
        sourceSize: Qt.size(20, 20)
        width: 20
        height: 20
        opacity: launcher.running ? 0.55 : 1
    }
    MaterialSymbol {
        visible: logo.status === Image.Error
        anchors.centerIn: parent
        icon: "forum"
        iconSize: 20
        color: Appearance.m3colors.m3onSurface
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activate()
    }
    Process {
        id: launcher
        command: [Quickshell.env("HOME") + "/discord-shell/scripts/discord-shell", "toggle"]
        onExited: (code, status) => {
            if (code !== 0) root.error = "Discordパネルを開けません。プロジェクトの配置とビルドを確認してください";
        }
    }
    ToolTip.visible: mouse.containsMouse
    ToolTip.delay: 500
    ToolTip.text: root.error || "Discord · クリックでフレンドパネルを開閉"
}
