import QtQuick
import Quickshell
import qs.config

Item {
    Repeater {
        model: PluginLoader.plugins

        delegate: Item {
            width: 0
            height: 0

            LazyLoader {
                id: pluginLoader
                active: Config.initialized
                        // The handset owns this surface; the old sidebar plugin
                        // must not map a second panel or compete for the focus grab.
                        && modelData !== "tinyRightSidebar"
                        && Config.runtime
                        && Config.runtime.plugins
                        && Config.runtime.plugins[modelData]
                        && Config.runtime.plugins[modelData].enabled === true // Long ass binding to guard object existence
                source: Qt.resolvedUrl(
                    Directories.shellConfig + "/plugins/" + modelData + "/Main.qml"
                )
                // Let `active` own loading. Forcing loading=true instantiates
                // disabled plugins too, including their independent windows.
            }
        }
    }
}
