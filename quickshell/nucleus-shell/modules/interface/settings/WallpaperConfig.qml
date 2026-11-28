import "studio" as Studio
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.modules.components
import qs.services

Studio.Page {

    property string displayName: Hyprland.focusedMonitor?.name ?? ""
    readonly property string workspaceName: WorkspaceWallpapers.workspaceFor(displayName)

    property var intervalOptions: [{
        "value": 5, "label": "5 minutes"
    },{
        "value": 15, "label": "15 minutes"
    },{
        "value": 30, "label": "30 minutes"
    },{
        "value": 60, "label": "1 hour"
    },{
        "value": 120, "label": "2 hours"
    },{
        "value": 360, "label": "6 hours"
    }]

    function getIntervalIndex(minutes) {
        for (let i = 0; i < intervalOptions.length; i++) {
            if (intervalOptions[i].value === minutes)
                return i
        }
        return 0
    }

    title: "Wallpaper"
    description: "ワークスペース " + workspaceName + " の背景を設定します"

    Studio.Card {

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Metrics.spacing(16)

            ClippingRectangle {
                id: wpContainer

                Layout.fillWidth: true
                Layout.preferredHeight: width * 9 / 16
                Layout.alignment: Qt.AlignHCenter

                radius: Metrics.radius("unsharpenmore")
                color: Appearance.m3colors.m3surfaceContainer
                clip: true

                Image {
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    cache: false

                    property string previewImg: WorkspaceWallpapers.pathFor(displayName)

                    source: previewImg
                    opacity: Config.runtime.appearance.background.enabled ? 1 : 0

                    Behavior on opacity { Anim {} }
                }

                Studio.Label {
                    anchors.centerIn: parent
                    text: "Wallpaper Manager Disabled"
                    font.pixelSize: Metrics.fontSize("title")

                    opacity: !Config.runtime.appearance.background.enabled ? 1 : 0

                    Behavior on opacity { Anim {} }
                }
            }

            Studio.Button {
                icon: "wallpaper"
                text: "このワークスペースの背景を選択"
                Layout.fillWidth: true

                onClicked: {
                    WorkspaceWallpapers.choose(displayName)
                }
            }

            Studio.Button {
                text: "共通の背景に戻す"
                secondary: true
                Layout.fillWidth: true
                onClicked: WorkspaceWallpapers.resetCurrent(displayName)
            }

            Studio.SwitchOption {
                title: "Enabled"
                description: "Enable or disable the wallpaper daemon."
                prefField: "appearance.background.enabled"
            }
        }
    }

    Studio.Card {

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Metrics.spacing(16)

            Studio.Label {
                text: "Parallax Effect"
                font.pixelSize: Metrics.fontSize("big")
                font.bold: true
            }

            Studio.SwitchOption {
                title: "Enabled"
                description: "Enable or disable wallpaper parallax effect."
                prefField: "appearance.background.parallax.enabled"
            }

            Studio.SwitchOption {
                title: "Enabled for Sidebar Left"
                description: "Show parallax when sidebarLeft opens."
                prefField: "appearance.background.parallax.enableSidebarLeft"
            }

            Studio.SwitchOption {
                title: "Enabled for Sidebar Right"
                description: "Show parallax when sidebarRight opens."
                prefField: "appearance.background.parallax.enableSidebarRight"
            }

            NumberStepper {
                label: "Zoom Amount"
                description: "Adjust the zoom of the parallax effect."
                prefField: "appearance.background.parallax.zoom"
                step: 0.1
                minimum: 1.10
                maximum: 2
            }
        }
    }

    Studio.Card {

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Metrics.spacing(16)

            Studio.Label {
                text: "Wallpaper Slideshow"
                font.pixelSize: Metrics.fontSize("big")
                font.bold: true
            }

            Studio.SwitchOption {
                title: "Enable Slideshow"
                description: "共通の背景を自動で変更します。ワークスペースに設定した背景は維持されます。"
                prefField: "appearance.background.slideshow.enabled"
            }

            Studio.SwitchOption {
                title: "Include Subfolders"
                description: "Search wallpapers in subfolders."
                prefField: "appearance.background.slideshow.includeSubfolders"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Metrics.spacing(12)

                ColumnLayout {
                    Layout.fillWidth: true

                    Studio.Label {
                        text: "Wallpaper Folder"
                        font.pixelSize: Metrics.fontSize("normal")
                    }

                    Studio.Label {
                        text: Config.runtime.appearance.background.slideshow.folder || "No folder selected"
                        font.pixelSize: Metrics.fontSize("small")
                        color: Appearance.m3colors.m3onSurfaceVariant
                        elide: Text.ElideMiddle
                        Layout.fillWidth: true
                    }
                }

                Studio.Button {
                    icon: "folder_open"
                    text: "Browse"
                    onClicked: folderPickerProc.running = true
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Metrics.spacing(12)

                ColumnLayout {

                    Studio.Label {
                        text: "Skip To Next Wallpaper"
                        font.pixelSize: Metrics.fontSize("normal")
                    }

                    Studio.Label {
                        text: "Skip to the next wallpaper in the directory."
                        font.pixelSize: Metrics.fontSize("small")
                    }
                }

                Item { Layout.fillWidth: true }

                Studio.Button {
                    icon: "skip_next"
                    text: "Skip"
                    enabled: WallpaperSlideshow.wallpapers.length > 0

                    onClicked: {
                        Quickshell.execDetached([
                            "nucleus","ipc","call","background","next"
                        ])
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Metrics.spacing(12)

                ColumnLayout {
                    Layout.fillWidth: true

                    Studio.Label {
                        text: "Change Interval"
                        font.pixelSize: Metrics.fontSize("normal")
                    }

                    Studio.Label {
                        text: "How often the wallpaper changes."
                        font.pixelSize: Metrics.fontSize("small")
                        color: Appearance.m3colors.m3onSurfaceVariant
                    }
                }

                Studio.DropDown {
                    label: "Interval"
                    model: intervalOptions.map(opt => opt.label)
                    currentIndex: getIntervalIndex(Config.runtime.appearance.background.slideshow.interval)

                    onSelectedIndexChanged: (index) => {
                        Config.updateKey(
                            "appearance.background.slideshow.interval",
                            intervalOptions[index].value
                        )
                    }
                }
            }
        }
    }

    Process {
        id: folderPickerProc

        command: [
            "bash",
            Directories.scriptsPath + "/interface/selectfolder.sh",
            Config.runtime.appearance.background.slideshow.folder || Directories.pictures
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const out = text.trim()
                if (out !== "null" && out.length > 0)
                    Config.updateKey("appearance.background.slideshow.folder", out)
            }
        }
    }

    component Anim: NumberAnimation {
        duration: Metrics.chronoDuration(400)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.animation.curves.standard
    }
    Studio.Card {
        Studio.Label {
            text: "Audio Visualizer"
            font.pixelSize: 20
            font.bold: true
        }

        Studio.Label {
            text: "Draws a transparent spectrum over your wallpaper. Requires the `cava` package."
            font.pixelSize: 12
            color: Appearance.m3colors.m3onSurfaceVariant
            wrapMode: Text.WordWrap
        }

        Studio.SwitchOption {
            title: "Enabled"
            description: "Show audio bars over the wallpaper."
            prefField: "appearance.background.visualizer.enabled"
        }

        NumberStepper {
            label: "Opacity"
            description: "Transparency of the bars."
            prefField: "appearance.background.visualizer.opacity"
            step: 0.05
            minimum: 0.05
            maximum: 0.95
        }

        NumberStepper {
            label: "Height Ratio"
            description: "How much vertical space the visualizer uses."
            prefField: "appearance.background.visualizer.heightRatio"
            step: 0.02
            minimum: 0.08
            maximum: 0.5
        }

        NumberStepper {
            label: "Bars"
            description: "Number of spectrum bars."
            prefField: "appearance.background.visualizer.bars"
            step: 4
            minimum: 16
            maximum: 160
        }

        NumberStepper {
            label: "Spacing"
            description: "Gap size between bars."
            prefField: "appearance.background.visualizer.spacing"
            step: 1
            minimum: 0
            maximum: 8
        }

        NumberStepper {
            label: "Framerate"
            description: "Visualizer update rate."
            prefField: "appearance.background.visualizer.framerate"
            step: 6
            minimum: 24
            maximum: 120
        }

        NumberStepper {
            label: "Smoothing"
            description: "Higher values make motion smoother."
            prefField: "appearance.background.visualizer.smoothing"
            step: 0.05
            minimum: 0
            maximum: 0.95
        }
    }


}
