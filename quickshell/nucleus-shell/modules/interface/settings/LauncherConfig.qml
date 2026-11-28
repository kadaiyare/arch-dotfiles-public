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
    title: "Launcher"
    description: "Adjust launcher's settings."

    Studio.Card {
        Studio.Label {
            text: "Filters & Search"
            font.pixelSize: Metrics.fontSize(20)
            font.bold: true
        }

        Studio.SwitchOption {
            title: "Fuzzy Search"
            description: "Enable or disable fuzzy search."
            prefField: "launcher.fuzzySearchEnabled"
        }

        RowLayout {
            id: webSearchEngineSelector

            property string title: "Web Search Engine"
            property string description: "Choose the web search engine for web searches."
            property string prefField: ''

            ColumnLayout {
                Studio.Label {
                    text: webSearchEngineSelector.title
                    font.pixelSize: Metrics.fontSize(16)
                }

                Studio.Label {
                    text: webSearchEngineSelector.description
                    font.pixelSize: Metrics.fontSize(12)
                }

            }

            Item {
                Layout.fillWidth: true
            }

            Studio.DropDown {
                label: "Engine"
                model: ["Google", "Brave", "DuckDuckGo", "Bing"]
                // Set the initial index based on the lowercase value in Config
                currentIndex: {
                    switch (Config.runtime.launcher.webSearchEngine.toLowerCase()) {
                    case "google":
                        return 0;
                    case "brave":
                        return 1;
                    case "duckduckgo":
                        return 2;
                    case "bing":
                        return 3;
                    default:
                        return 0;
                    }
                }
                onSelectedIndexChanged: (index) => {
                    // Update Config with lowercase version of selected model
                    Config.updateKey("launcher.webSearchEngine", model[index].toLowerCase());
                }
            }

        }

        RowLayout {
            id: layoutSelector

            property string title: "Launcher Layout"
            property string description: "Choose the layout for the launcher."
            property string prefField: ''

            ColumnLayout {
                Studio.Label {
                    text: layoutSelector.title
                    font.pixelSize: Metrics.fontSize(16)
                }

                Studio.Label {
                    text: layoutSelector.description
                    font.pixelSize: Metrics.fontSize(12)
                }

            }

            Item {
                Layout.fillWidth: true
            }

            Studio.DropDown {
                label: "Layout"
                model: ["Grid", "List"]
                // Set the initial index based on the lowercase value in Config
                currentIndex: {
                    switch (Config.runtime.launcher.layout.toLowerCase()) {
                    case "grid":
                        return 0;
                    case "list":
                        return 1;
                    default:
                        return 0;
                    }
                }
                onSelectedIndexChanged: (index) => {
                    // Update Config with lowercase version of selected model
                    Config.updateKey("launcher.layout", model[index].toLowerCase());
                }
            }

        }

    }

}
