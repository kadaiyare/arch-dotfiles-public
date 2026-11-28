import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services
import qs.modules.components

PanelWindow {
    id: root
    required property string side
    required property Component page
    readonly property bool isLeft: side === "left"
    readonly property bool opened: isLeft ? Globals.visiblility.sidebarLeft : Globals.visiblility.sidebarRight
    property var targetScreen: Quickshell.screens[0]
    readonly property var barConfig: ConfigResolver.bar(screen?.name ?? "")
    readonly property real expandedWidth: Math.min(isLeft ? 480 : 520, screen.width - 40)
    readonly property real expandedHeight: Math.max(180, Math.min(850, screen.height - 108))
    readonly property real capsuleWidth: Math.min(screen.width - 40, isLeft ? ShellMotion.leftWidth : ShellMotion.rightWidth)
    readonly property bool motion: Config.runtime.appearance.animations.enabled
    property real progress: opened ? 1 : 0
    screen: targetScreen
    implicitWidth: screen.width
    implicitHeight: screen.height
    anchors.top: true
    anchors.left: true
    anchors.right: true
    color: "transparent"
    visible: Config.initialized && (opened || progress > 0)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: isLeft ? "nucleus:sidebarLeft" : "nucleus:sidebarRight"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region {
        item: glass
        Region { item: returnArea }
    }
    Behavior on progress { enabled: root.motion; NumberAnimation { duration: root.opened ? 480 : 320; easing.type: Easing.OutQuint } }
    Binding { target: ShellMotion; property: root.isLeft ? "leftProgress" : "rightProgress"; value: root.progress }
    function close() { if (isLeft) Globals.visiblility.sidebarLeft = false; else Globals.visiblility.sidebarRight = false; }
    Connections {
        target: Globals.visiblility
        function onSidebarLeftChanged() { if (root.isLeft && root.opened) root.prepare(); }
        function onSidebarRightChanged() { if (!root.isLeft && root.opened) root.prepare(); }
        function onPowermenuChanged() { if (Globals.visiblility.powermenu) root.close(); }
    }
    Connections { target: Volume; function onMixerOpenChanged() { if (Volume.mixerOpen) root.close(); } }
    function prepare() {
        const name = Hyprland.focusedMonitor?.name;
        targetScreen = Quickshell.screens.find(s => s.name === name) || Quickshell.screens[0];
        if (root.isLeft) ShellMotion.leftScreen = targetScreen.name; else ShellMotion.rightScreen = targetScreen.name;
        ShellMotion.close();
        Volume.closeMixer();
        Qt.callLater(() => { if (root.opened) { grab.active = true; glass.forceActiveFocus(); } });
    }
    onOpenedChanged: if (!opened) grab.active = false
    HyprlandFocusGrab { id: grab; windows: [root]; onCleared: if (root.opened) root.close() }

    Rectangle {
        id: glass
        x: root.isLeft ? 20 + root.progress * 4 : root.width - width - 20 - root.progress * 4
        y: 12 + (root.barConfig.density + 14) * root.progress
        width: root.capsuleWidth + (root.expandedWidth - root.capsuleWidth) * root.progress
        height: root.barConfig.density + (root.expandedHeight - root.barConfig.density) * root.progress
        radius: 22 + 8 * root.progress
        color: GlassStyle.background
        border.width: 1
        border.color: GlassStyle.edge
        clip: true
        focus: true
        Keys.onEscapePressed: root.close()
        Rectangle { x: 24; y: 1; width: parent.width - 48; height: 1; color: Qt.rgba(1, 1, 1, 0.6) }
        Item {
            x: 12; y: 12
            width: root.expandedWidth - 24
            height: 38
            opacity: Math.max(0, (root.progress - 0.2) / 0.8)
            MaterialSymbol { x: 10; anchors.verticalCenter: parent.verticalCenter; icon: root.isLeft ? "space_dashboard" : "tune"; iconSize: 20; color: Appearance.m3colors.m3primary }
            StyledText { x: 42; anchors.verticalCenter: parent.verticalCenter; text: root.isLeft ? "DESKTOP" : "CONTROL CENTER"; font.pixelSize: 11; font.letterSpacing: 2; font.weight: Font.DemiBold; animate: false }
            Rectangle {
                width: 32; height: 32; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; radius: 16
                color: closer.containsMouse ? GlassStyle.tint(Appearance.m3colors.m3primary, 0.12) : "transparent"
                MaterialSymbol { anchors.centerIn: parent; icon: "close"; iconSize: 20; color: Appearance.m3colors.m3onSurface }
                MouseArea { id: closer; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
            }
        }
        Loader {
            x: 8; y: 54
            width: root.expandedWidth - 16
            height: root.expandedHeight - 66
            active: root.opened || root.progress > 0
            opacity: Math.max(0, (root.progress - 0.3) / 0.7)
            transform: Translate { y: (1 - root.progress) * 36 }
            enabled: root.opened && root.progress > 0.65
            sourceComponent: root.page
        }
    }

    // Keep the original right-hand bar position available as a return target.
    MouseArea {
        id: returnArea
        x: root.width - root.capsuleWidth - 20
        y: 12
        width: root.opened && !root.isLeft ? root.capsuleWidth : 0
        height: root.barConfig.density
        z: 2
        enabled: root.opened && !root.isLeft
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            ShellMotion.rightReturnBlocked = true;
            root.close();
        }
    }
}
