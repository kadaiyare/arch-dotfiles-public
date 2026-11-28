import QtQuick
import qs.config

QtObject {
    id: root
    property bool shown: true
    property int order: 0
    property real progress: 0
    readonly property real offset: (1 - progress) * 12
    readonly property bool animationsEnabled: Config.runtime.appearance.animations.enabled
    function update() {
        entrance.stop(); exit.stop();
        if (!animationsEnabled) { progress = shown ? 1 : 0; return; }
        if (shown) { progress = 0; entrance.start(); }
        else exit.start();
    }
    onShownChanged: update()
    onAnimationsEnabledChanged: update()
    Component.onCompleted: update()
    property SequentialAnimation entrance: SequentialAnimation {
        PauseAnimation { duration: Math.min(root.order, 7) * 25 }
        NumberAnimation { target: root; property: "progress"; to: 1; duration: 210; easing.type: Easing.OutCubic }
    }
    property NumberAnimation exit: NumberAnimation {
        target: root; property: "progress"; to: 0; duration: 65; easing.type: Easing.OutQuad
    }
}
