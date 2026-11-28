import QtQuick
import QtQuick.Layouts
import Quickshell
import "content/"
import qs.config
import qs.services
import qs.modules.components

Item {
    id: root
    visible: !DesktopOverview.keepAlive
    property string displayName: screen?.name ?? ""
    property bool isHorizontal: (ConfigResolver.bar(displayName).position === "top" || ConfigResolver.bar(displayName).position === "bottom")

    readonly property bool frost: ConfigResolver.bar(displayName).position === "top"
    readonly property real leftDetach: ShellMotion.leftScreen === displayName ? ShellMotion.leftProgress : 0
    readonly property real rightDetach: ShellMotion.rightScreen === displayName ? ShellMotion.rightProgress : 0
    readonly property real centerAttention: ShellMotion.displayName === displayName ? ShellMotion.centerProgress : 0
    property alias leftHit: leftGlass
    property alias rightHit: rightGlass
    Binding { target: ShellMotion; property: "leftWidth"; value: hLeftRow.implicitWidth + 32; when: root.frost }
    Binding { target: ShellMotion; property: "rightWidth"; value: hRightRow.implicitWidth + 32; when: root.frost }
    Rectangle {
        id: leftGlass
        x: -8 * root.centerAttention; y: 0; width: hLeftRow.implicitWidth + 32; height: parent.height
        radius: 22; color: GlassStyle.background; border.width: 1; border.color: GlassStyle.edge
        visible: root.frost && opacity > 0
        opacity: Math.max(0, 1 - root.leftDetach * 5)
    }
    Rectangle {
        id: rightGlass
        x: parent.width - width + 8 * root.centerAttention; y: 0; width: hRightRow.implicitWidth + 32; height: parent.height
        radius: 22; color: GlassStyle.background; border.width: 1; border.color: GlassStyle.edge
        visible: root.frost
        opacity: 1
        MouseArea {
            anchors.fill: parent; enabled: GlassGadget.opened
            onClicked: { ShellMotion.rightReturnBlocked = true; GlassGadget.close(); }
        }
        HoverHandler {
            onHoveredChanged: if (!hovered) ShellMotion.rightReturnBlocked = false
        }
    }
    Row {
        id: hCenterRow
        visible: isHorizontal && !root.frost
        anchors.centerIn: parent
        spacing: Metrics.spacing(8)

        SpectrumBars {
            mirrored: true
            anchors.verticalCenter: parent.verticalCenter
        }

        ClockModule {
            format: "MM/dd  HH:mm"
        }

        SpectrumBars {
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    RowLayout {
        id: hLeftRow
        opacity: root.frost ? Math.max(0, 1 - root.leftDetach * 5) : 1
        enabled: opacity > 0.5

        visible: isHorizontal
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: Metrics.spacing(10)
        anchors.leftMargin: root.frost ? 16 - 8 * root.centerAttention : ConfigResolver.bar(displayName).density * 0.3

        ToggleModule {
            icon: "menu"
            iconSize: Metrics.iconSize(22)
            iconColor: Appearance.m3colors.m3primary
            openOnHover: true
            onHoverOpened: DesktopHub.openSidebar("left")
            toggle: Globals.visiblility.sidebarLeft

            onToggled: function(value) {
                Globals.visiblility.sidebarLeft = value
            }
        }

        ToggleModule {
            icon: "grid_view"
            iconSize: Metrics.iconSize(21)
            iconColor: Appearance.m3colors.m3primary
            toggle: DesktopOverview.opened
            onToggled: {
                if (DesktopOverview.opened) DesktopOverview.hide();
                else DesktopOverview.open(root.displayName);
            }
        }
        WorkspaceModule {}

        MediaPlayerModule {
            // Keep the clock fixed and avoid a placeholder when nothing is playing.
            visible: !root.frost && Mpris.isPlaying && root.width >= 1500
        }

    }

    RowLayout {
        id: hRightRow
        opacity: 1
        enabled: opacity > 0.5

        visible: isHorizontal
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Metrics.spacing(10)
        anchors.rightMargin: root.frost ? 16 - 8 * root.centerAttention : ConfigResolver.bar(displayName).density * 0.3

        ToggleModule {
            objectName: "glass-handset-toggle"
            icon: "smartphone"
            iconSize: Metrics.iconSize(22)
            iconColor: Appearance.m3colors.m3primary
            toggle: GlassGadget.opened
            onToggled: { if (GlassGadget.opened) GlassGadget.close(); else GlassGadget.controls(); }
        }

        SystemStatsModule {}

        VolumeModule {}

        DiscordModule {}

        BatteryIndicatorModule {}

        SystemTray {
            id: sysTray
            visible: items.count > 0
        }

        StatusIconsModule {}

        ToggleModule {
            icon: "power_settings_new"
            iconSize: Metrics.iconSize(22)
            iconColor: Appearance.m3colors.m3error
            openOnHover: true
            onHoverOpened: Globals.visiblility.powermenu = true
            toggle: Globals.visiblility.powermenu

            onToggled: function(value) {
                Globals.visiblility.powermenu = value
            }
        }
    }

    // Vertical Layout
    Item {
        visible: !isHorizontal
        anchors.top: parent.top
        anchors.topMargin: ConfigResolver.bar(displayName).density * 0.1
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: vRow.implicitHeight
        implicitHeight: vRow.implicitWidth

        Row {
            id: vRow
            anchors.centerIn: parent
            spacing: Metrics.spacing(8)
            rotation: 90

            ToggleModule {
                icon: "menu"
                iconSize: Metrics.iconSize(22)
                iconColor: Appearance.m3colors.m3error
                openOnHover: true
                onHoverOpened: DesktopHub.openSidebar("left")
                toggle: Globals.visiblility.sidebarLeft
                rotation: 270

                onToggled: function(value) {
                    Globals.visiblility.sidebarLeft = value
                }
            }

            DiscordModule {
                rotation: 270
            }
            BongoCat {}
            SystemUsageModule {}
            MediaPlayerModule {}

            SystemTray {
                rotation: 0
            }
        }
    }

    Item {
        visible: !isHorizontal
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 35
        implicitWidth: centerRow.implicitHeight
        implicitHeight: centerRow.implicitWidth

        Row {
            id: centerRow
            anchors.centerIn: parent

            WorkspaceModule {
                rotation: 90
            }
        }
    }

    Item {
        visible: !isHorizontal
        anchors.bottom: parent.bottom
        anchors.bottomMargin: ConfigResolver.bar(displayName).density * 0.1
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: row.implicitHeight
        implicitHeight: row.implicitWidth

        Row {
            id: row
            anchors.centerIn: parent
            spacing: Metrics.spacing(6)
            rotation: 90

            ClockModule {
                rotation: 270
            }

            StatusIconsModule {}
            BatteryIndicatorModule {}

            ToggleModule {
                icon: "power_settings_new"
                iconSize: Metrics.iconSize(22)
                iconColor: Appearance.m3colors.m3error
                openOnHover: true
                onHoverOpened: Globals.visiblility.powermenu = true
                toggle: Globals.visiblility.powermenu
                rotation: 270

                onToggled: function(value) {
                    Globals.visiblility.powermenu = value
                }
            }
        }
    }
}
