import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services
import qs.modules.components
import "../../components/motion"

Scope {
    id: root
    required property Item anchorItem
    required property string displayName
    readonly property bool isOpen: Volume.mixerOpen && Volume.mixerScreen === displayName
    property bool keepAlive: false
    readonly property bool transferring: !!mixerLoader.item && mixerLoader.item.bodyProgress < 0.99
    onIsOpenChanged: if (isOpen) keepAlive = true

    Connections {
        target: Globals.visiblility
        function onSidebarRightChanged() { if (Globals.visiblility.sidebarRight) Volume.closeMixer(); }
        function onSidebarLeftChanged() { if (Globals.visiblility.sidebarLeft) Volume.closeMixer(); }
        function onPowermenuChanged() { if (Globals.visiblility.powermenu) Volume.closeMixer(); }
    }

    LazyLoader {
        id: mixerLoader
        active: root.isOpen || root.keepAlive
        PanelWindow {
            id: panel
            screen: Quickshell.screens.find(s => s.name === root.displayName) || Quickshell.screens[0]
            readonly property var barConfig: ConfigResolver.bar(root.displayName)
            readonly property bool motionEnabled: Config.runtime.appearance.animations.enabled
            readonly property real expandedWidth: Math.min(404, (screen?.width ?? 1920) - 40)
            readonly property real expandedHeight: Math.min(620, content.implicitHeight + 32, (screen?.height ?? 1080) - 100)
            readonly property real barOffset: barConfig.position === "top" ? 12 : barConfig.floating ? barConfig.margins : 0
            readonly property real barHeight: barConfig.density
            readonly property real capsuleWidth: Math.max(56, root.anchorItem.width + 12)
            readonly property real capsuleHeight: 32
            readonly property real originTop: Math.max(2, root.anchorItem.mapToItem(null, 0, 0).y + barOffset + (root.anchorItem.height - capsuleHeight) / 2)
            property real widthProgress: 0
            property real bodyProgress: 0
            property real contentProgress: 0
            implicitWidth: expandedWidth + 16
            implicitHeight: expandedHeight + barHeight + barOffset + 28
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors.right: true
            anchors.top: barConfig.position !== "bottom"
            anchors.bottom: barConfig.position === "bottom"
            margins.top: 0
            margins.bottom: 0
            margins.right: {
                const itemRight = root.anchorItem.mapToItem(null, root.anchorItem.width, 0).x;
                return Math.max(12, Math.min((screen?.width ?? 1920) - implicitWidth - 12,
                    (screen?.width ?? 1920) - itemRight - (barConfig.position === "top" ? 20 : barOffset) - 12));
            }
            WlrLayershell.namespace: "nucleus:audioMixer"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.isOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            mask: Region { item: glass }

            function transition(open) {
                opening.stop(); closing.stop();
                if (open) {
                    if (!motionEnabled) { widthProgress = 1; bodyProgress = 1; contentProgress = 1; }
                    else opening.start();
                    Qt.callLater(() => { if (root.isOpen) { focusGrab.active = true; glass.forceActiveFocus(); } });
                } else {
                    focusGrab.active = false;
                    outputs.popup.close();
                    if (!motionEnabled) { widthProgress = 0; bodyProgress = 0; contentProgress = 0; root.keepAlive = false; }
                    else closing.start();
                }
            }
            Connections { target: root; function onIsOpenChanged() { panel.transition(root.isOpen); } }
            SequentialAnimation {
                id: opening
                NumberAnimation { target: panel; property: "widthProgress"; to: 1; duration: 110; easing.type: Easing.OutCubic }
                ParallelAnimation {
                    NumberAnimation { target: panel; property: "bodyProgress"; to: 1; duration: 190; easing.type: Easing.OutBack; easing.overshoot: 0.4 }
                    SequentialAnimation {
                        PauseAnimation { duration: 45 }
                        NumberAnimation { target: panel; property: "contentProgress"; to: 1; duration: 140; easing.type: Easing.OutCubic }
                    }
                }
            }
            SequentialAnimation {
                id: closing
                NumberAnimation { target: panel; property: "contentProgress"; to: 0; duration: 55; easing.type: Easing.OutQuad }
                NumberAnimation { target: panel; property: "bodyProgress"; to: 0; duration: 100; easing.type: Easing.InOutCubic }
                NumberAnimation { target: panel; property: "widthProgress"; to: 0; duration: 90; easing.type: Easing.InOutCubic }
                ScriptAction { script: { if (!root.isOpen) root.keepAlive = false; } }
            }

            HyprlandFocusGrab {
                id: focusGrab
                windows: [panel, root.anchorItem.QsWindow.window]
                onCleared: if (root.isOpen) Volume.closeMixer()
            }
            Component.onCompleted: { Volume.mixerViewCount++; root.keepAlive = true; transition(root.isOpen); }
            Component.onDestruction: Volume.mixerViewCount = Math.max(0, Volume.mixerViewCount - 1)

            Rectangle {
                id: glass
                focus: true
                Keys.onEscapePressed: Volume.closeMixer()
                x: 8 + (panel.expandedWidth - panel.capsuleWidth) * (1 - panel.widthProgress)
                y: panel.barConfig.position === "bottom"
                    ? panel.height - panel.originTop - height + (panel.originTop - panel.barHeight - panel.barOffset - 10) * panel.bodyProgress
                    : panel.originTop + (panel.barHeight + panel.barOffset + 10 - panel.originTop) * panel.bodyProgress
                width: panel.capsuleWidth + (panel.expandedWidth - panel.capsuleWidth) * panel.widthProgress
                height: panel.capsuleHeight + (panel.expandedHeight - panel.capsuleHeight) * panel.bodyProgress
                radius: 16 + 2 * panel.bodyProgress
                clip: true
                color: GlassStyle.background
                border.width: 1
                border.color: GlassStyle.edge

                RowLayout {
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    y: 5
                    spacing: 5
                    opacity: Math.max(0, 1 - panel.contentProgress * 3)
                    visible: opacity > 0
                    MaterialSymbol { icon: Volume.muted ? "volume_off" : "volume_up"; iconSize: 20; color: Appearance.m3colors.m3onSurface }
                    StyledText { text: Math.round(Volume.volume * 100) + "%"; font.pixelSize: 13; animate: false }
                }

                ColumnLayout {
                    id: content
                    x: 16
                    y: 16
                    width: panel.expandedWidth - 32
                    opacity: panel.contentProgress
                    enabled: root.isOpen && panel.bodyProgress > 0.7
                    onEnabledChanged: if (enabled) Qt.callLater(() => { if (root.isOpen) content.forceActiveFocus(); })
                    transform: Translate { y: (1 - panel.contentProgress) * 8 }
                    spacing: 12
                    focus: true
                    Keys.onEscapePressed: Volume.closeMixer()

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        MaterialSymbol { icon: "graphic_eq"; iconSize: 23; color: Appearance.m3colors.m3primary }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            StyledText { text: "音量ミキサー"; font.pixelSize: 16; font.weight: Font.DemiBold; animate: false }
                            StyledText { text: "アプリの音量と出力先"; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
                        }
                        MixerButton { symbol: "close"; hint: "閉じる"; onClicked: Volume.closeMixer() }
                    }

                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: GlassStyle.tint(Appearance.m3colors.m3onSurface, 0.10) }

                    StyledText { text: "出力デバイス"; font.pixelSize: 12; font.weight: Font.DemiBold; animate: false }
                    ComboBox {
                        id: outputs
                        Layout.fillWidth: true
                        implicitHeight: 38
                        model: Volume.sinks
                        enabled: count > 0
                        textRole: "description"
                        currentIndex: Volume.sinks.findIndex(node => node.id === Volume.defaultSink?.id)
                        displayText: Volume.defaultSink?.description || Volume.defaultSink?.name || "出力デバイスがありません"
                        Accessible.name: "全体の出力デバイス"
                        onActivated: index => Volume.setDefaultSink(Volume.sinks[index])
                        background: Rectangle {
                            radius: 10
                            color: GlassStyle.tint(Appearance.m3colors.m3primary, 0.07)
                            border.width: outputs.activeFocus ? 1 : 0
                            border.color: Appearance.m3colors.m3primary
                        }
                        contentItem: StyledText {
                            text: outputs.displayText
                            textFormat: Text.PlainText
                            font.pixelSize: 12
                            leftPadding: 12
                            rightPadding: 32
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            animate: false
                        }
                        indicator: MaterialSymbol {
                            x: outputs.width - width - 10
                            anchors.verticalCenter: parent.verticalCenter
                            icon: "expand_more"
                            iconSize: 20
                            color: Appearance.m3colors.m3onSurfaceVariant
                        }
                        popup: Popup {
                            y: outputs.height + 4
                            width: outputs.width
                            padding: 5
                            implicitHeight: Math.min(220, deviceList.contentHeight + 10)
                            background: Rectangle {
                                radius: 10
                                color: Appearance.m3colors.m3surfaceContainer
                                border.width: 1
                                border.color: GlassStyle.edge
                            }
                            contentItem: ListView {
                                id: deviceList
                                clip: true
                                model: outputs.popup.visible ? outputs.delegateModel : null
                                currentIndex: outputs.highlightedIndex
                                ScrollIndicator.vertical: ScrollIndicator {}
                            }
                        }
                        delegate: ItemDelegate {
                            required property var modelData
                            required property int index
                            width: outputs.width - 10
                            implicitHeight: 38
                            highlighted: outputs.highlightedIndex === index
                            contentItem: StyledText {
                                text: modelData.description || modelData.name
                                textFormat: Text.PlainText
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                                animate: false
                            }
                            background: Rectangle {
                                radius: 7
                                color: highlighted ? GlassStyle.tint(Appearance.m3colors.m3primary, 0.13) : "transparent"
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        MixerButton {
                            enabled: !!Volume.defaultSink?.ready
                            symbol: Volume.muted ? "volume_off" : "volume_up"
                            highlighted: Volume.muted
                            hint: Volume.muted ? "出力のミュートを解除" : "出力をミュート"
                            onClicked: Volume.toggleMuted()
                        }
                        MixerSlider {
                            Layout.fillWidth: true
                            enabled: !!Volume.defaultSink?.ready
                            value: Volume.volume
                            Accessible.name: "全体の音量"
                            onMoved: Volume.setVolume(value)
                        }
                        StyledText { text: Math.round(Volume.volume * 100) + "%"; font.pixelSize: 12; animate: false }
                    }

                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: GlassStyle.tint(Appearance.m3colors.m3onSurface, 0.10) }
                    RowLayout {
                        Layout.fillWidth: true
                        StyledText { text: "アプリ"; font.pixelSize: 12; font.weight: Font.DemiBold; animate: false }
                        Item { Layout.fillWidth: true }
                        StyledText { text: Volume.applications.length + "件"; font.pixelSize: 11; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
                    }

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: 82
                        visible: Volume.applications.length === 0
                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 7
                            MaterialSymbol { Layout.alignment: Qt.AlignHCenter; icon: "headphones"; iconSize: 27; color: Appearance.m3colors.m3onSurfaceVariant }
                            StyledText { Layout.alignment: Qt.AlignHCenter; text: "再生中のアプリはありません"; font.pixelSize: 12; animate: false }
                            StyledText { Layout.alignment: Qt.AlignHCenter; text: "音声の再生を始めると、ここに表示されます"; font.pixelSize: 10; color: Appearance.m3colors.m3onSurfaceVariant; animate: false }
                        }
                    }
                    ListView {
                        id: apps
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.min(contentHeight, 310)
                        visible: count > 0
                        clip: true
                        spacing: 7
                        model: Volume.applications
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                        delegate: ApplicationVolumeRow {
                            required property var modelData
                            required property int index
                            revealOrder: index
                            width: apps.width - (apps.contentHeight > apps.height ? 10 : 0)
                            application: modelData
                        }
                    }
                }
            }
        }
    }
}
