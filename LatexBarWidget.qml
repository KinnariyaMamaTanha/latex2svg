import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    layerNamespacePlugin: "latex2svg"

    property string lastSavedPath: ""

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS

            DankIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: "function"
                size: root.iconSize
                color: Theme.primary
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: "LaTeX"
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Font.Medium
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 6
                radius: 3
                color: root.lastSavedPath.length > 0 ? Theme.success : Theme.outline
            }
        }
    }

    verticalBarPill: Component {
        Item {
            width: root.widgetThickness
            height: root.iconSizeLarge + Theme.spacingS

            DankIcon {
                anchors.centerIn: parent
                name: "function"
                size: root.iconSizeLarge
                color: root.lastSavedPath.length > 0 ? Theme.primary : Theme.surfaceText
            }
        }
    }

    popoutContent: Component {
        PopoutComponent {
            id: popoutRoot

            headerText: "LaTeX → SVG"
            detailsText: "输入公式，预览后保存为独立 SVG"
            showCloseButton: true

            Item {
                width: parent.width
                implicitHeight: root.popoutHeight - popoutRoot.headerHeight - popoutRoot.detailsHeight - Theme.spacingL

                LatexWorkbench {
                    anchors.fill: parent
                    showTitle: false
                    defaultOutputDirectory: root.pluginData.outputDirectory ?? "~/Pictures"
                    useCurrentColor: root.pluginData.currentColor ?? false
                    persistOutputDirectory: directory => {
                        if (root.pluginService)
                            root.pluginService.savePluginData("latex2svg", "outputDirectory", directory);
                    }
                    onConversionSucceeded: (path, svg) => {
                        root.lastSavedPath = path;
                    }
                }
            }
        }
    }

    popoutWidth: 640
    popoutHeight: 720
}
