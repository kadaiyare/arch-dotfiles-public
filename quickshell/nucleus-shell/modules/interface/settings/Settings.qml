import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Scope {
    IpcHandler {
        target: "settings"
        function open(menu: string) { GlassGadget.settings(menu); }
    }
}
