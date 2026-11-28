pragma Singleton

import QtQuick
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland as Hypr
import qs.config

Singleton {
    id: root

    property var preparedPaths: ({}) // JPEG/PNG copies, supported by the running Qt build
    property var pendingAssignments: ({})
    property string error: ""
    readonly property bool preparing: preparer.running || Object.keys(pendingAssignments).length > 0
    readonly property string sourcesJSON: {
        if (!Config.initialized)
            return "[]";
        const bg = Config.runtime.appearance.background;
        const sources = Object.values(bg.workspaces ?? {}).concat(
            Object.values(Config.runtime.monitors ?? {}).map(m => m.wallpaper),
            [bg.defaultPath], Object.values(pendingAssignments));
        return JSON.stringify(Array.from(new Set(sources.filter(Boolean).map(String))));
    }
    readonly property var preloadPaths: Array.from(new Set(
        JSON.parse(sourcesJSON).map(path => preparedPaths[path]).filter(Boolean)));

    onSourcesJSONChanged: prepareTimer.restart()

    function renderPathFor(displayName) {
        const original = String(pathFor(displayName));
        return preparedPaths[original] || original;
    }

    function applyPrepared(result) {
        preparedPaths = Object.assign({}, preparedPaths, result.paths);
        const pending = Object.assign({}, pendingAssignments);
        const wallpapers = Object.assign({}, Config.runtime.appearance.background.workspaces);
        let changed = false;
        for (const workspace of Object.keys(pending)) {
            const original = pending[workspace];
            if (result.paths[original]) {
                wallpapers[workspace] = original;
                delete pending[workspace];
                changed = true;
            } else if (result.errors[original]) {
                error = "画像を準備できません: " + result.errors[original];
                console.warn(error);
                delete pending[workspace];
            }
        }
        if (changed)
            Config.updateKey("appearance.background.workspaces", wallpapers);
        pendingAssignments = pending;
    }

    Timer {
        id: prepareTimer
        interval: 50
        onTriggered: {
            if (!Config.initialized || preparer.running)
                return;
            preparer.requestedSources = root.sourcesJSON;
            preparer.running = true;
        }
    }

    Process {
        id: preparer
        property string requestedSources: "[]"
        command: ["python3", Directories.scriptsPath + "/wallpapers/prepare.py", "--sources", requestedSources]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.applyPrepared(JSON.parse(text));
                } catch (error) {
                    root.error = "背景画像の準備に失敗しました";
                    console.warn(root.error, error);
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.error = "背景画像の準備に失敗しました";
                root.pendingAssignments = ({});
            }
            if (requestedSources !== root.sourcesJSON)
                prepareTimer.restart();
        }
    }

    function screenFor(displayName) {
        return Quickshell.screens.find(s => s.name === displayName)
            ?? Quickshell.screens.find(s => s.name === Hypr.Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0];
    }

    function workspaceFor(displayName) {
        const screen = screenFor(displayName);
        const monitor = screen ? Hypr.Hyprland.monitorFor(screen) : null;
        return monitor?.activeWorkspace?.name ?? Hypr.Hyprland.focusedWorkspace?.name ?? "";
    }

    function pathFor(displayName) {
        return pathForWorkspace(workspaceFor(displayName), displayName);
    }

    function pathForWorkspace(workspace, displayName) {
        return Config.runtime.appearance.background.workspaces?.[workspace]
            || Config.runtime.monitors?.[displayName]?.wallpaper
            || Config.runtime.appearance.background.defaultPath;
    }

    function setForWorkspace(workspace, path) {
        if (!Config.initialized || !workspace || !path)
            return;
        error = "";
        const pending = Object.assign({}, pendingAssignments);
        pending[workspace] = String(path);
        pendingAssignments = pending;
        // Prepare the copy before changing the visible background or saved assignment.
        prepareTimer.restart();
    }

    function setCurrent(displayName, path) {
        setForWorkspace(workspaceFor(displayName), path);
    }

    function resetCurrent(displayName) {
        resetWorkspace(workspaceFor(displayName));
    }

    function resetWorkspace(workspace) {
        if (!Config.initialized || !workspace)
            return;
        const pending = Object.assign({}, pendingAssignments);
        delete pending[workspace];
        pendingAssignments = pending;
        const wallpapers = Object.assign({}, Config.runtime.appearance.background.workspaces);
        delete wallpapers[workspace];
        Config.updateKey("appearance.background.workspaces", wallpapers);
    }

    function choose(displayName) {
        chooseWorkspace(workspaceFor(displayName));
    }
    readonly property bool choosing: chooser.visible
    function chooseWorkspace(workspace) {
        if (chooser.visible)
            return;
        // Keep the original target if the user switches workspace while choosing.
        chooser.workspace = String(workspace || "");
        if (!chooser.workspace)
            return;
        chooser.open();
    }

    FileDialog {
        id: chooser
        property string workspace: ""
        title: "Choose wallpaper for workspace " + workspace
        currentFolder: "file://" + (Config.runtime.appearance.background.slideshow.folder || Directories.pictures)
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.bmp *.svg)"]
        fileMode: FileDialog.OpenFile
        onAccepted: root.setForWorkspace(workspace, selectedFile.toString())
    }
}
