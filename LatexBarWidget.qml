import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins
import qs.DCommon.Widgets
import "LatexI18n.js" as L10n

PluginComponent {
    id: root

    layerNamespacePlugin: "latex2svg"

    property string languageOverride: ""
    readonly property string interfaceLanguage: L10n.resolveLanguage(languageOverride, SessionData.locale, Qt.locale().name)

    function tr(key, values) {
        return L10n.tr(root.interfaceLanguage, key, values);
    }

    readonly property string barDisplayMode: {
        const configuredMode = root.pluginData.barDisplayMode ?? "both";
        if (configuredMode === "text" || configuredMode === "icon" || configuredMode === "both")
            return configuredMode;
        return "both";
    }
    readonly property bool showBarText: barDisplayMode !== "icon"
    readonly property bool showBarIcon: barDisplayMode !== "text"

    horizontalBarPill: Component {
        Row {
            spacing: root.showBarText && root.showBarIcon ? Theme.spacingS : 0

            DIcon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showBarIcon
                name: "function"
                size: root.iconSize
                color: Theme.primary
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showBarText
                text: "LaTeX"
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Font.Medium
            }
        }
    }

    verticalBarPill: Component {
        Column {
            width: root.widgetThickness
            spacing: root.showBarText && root.showBarIcon ? Theme.spacingXS : 0

            DIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.showBarIcon
                name: "function"
                size: root.iconSizeLarge
                color: Theme.primary
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.showBarText
                text: "TeX"
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.Medium
            }
        }
    }

    popoutContent: Component {
        PopoutComponent {
            id: popoutRoot

            headerText: "LaTeX → SVG"
            detailsText: root.tr("popoutDetails")
            showCloseButton: true

            Item {
                width: parent.width
                implicitHeight: root.popoutHeight - popoutRoot.headerHeight - popoutRoot.detailsHeight - Theme.spacingL

                LatexWorkbench {
                    anchors.fill: parent
                    showTitle: false
                    languageOverride: root.interfaceLanguage
                    defaultOutputDirectory: root.pluginData.outputDirectory ?? "~/Pictures/latex2svg"
                    useCurrentColor: root.pluginData.currentColor ?? false
                    autoSave: root.pluginData.autoSave ?? true
                    autoCopy: root.pluginData.autoCopy ?? true
                    persistOutputDirectory: directory => {
                        if (root.pluginService)
                            root.pluginService.savePluginData("latex2svg", "outputDirectory", directory);
                    }
                }
            }
        }
    }

    popoutWidth: 640
    popoutHeight: 720
}
