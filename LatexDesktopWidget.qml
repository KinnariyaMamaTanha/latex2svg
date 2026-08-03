import QtQuick
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 410
    minHeight: 640
    property real defaultWidth: 580
    property real defaultHeight: 650
    property bool acceptsKeyboardFocus: true

    property string configuredOutputDirectory: "~/Pictures"
    property bool configuredCurrentColor: false
    property real configuredOpacity: 0.94

    function refreshSettings() {
        configuredOutputDirectory = getData("outputDirectory", "~/Pictures");
        configuredCurrentColor = getData("currentColor", false);
        configuredOpacity = getData("desktopOpacity", 94) / 100;
    }

    Component.onCompleted: refreshSettings()

    Connections {
        target: PluginService

        function onPluginDataChanged(changedPluginId) {
            if (changedPluginId === "latex2svg")
                root.refreshSettings();
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.cornerRadius + 4
        color: Theme.surfaceContainer
        opacity: root.configuredOpacity
        border.width: 1
        border.color: Theme.withAlpha(Theme.outline, 0.24)
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 4
        topLeftRadius: Theme.cornerRadius + 4
        bottomLeftRadius: Theme.cornerRadius + 4
        color: Theme.primary
    }

    LatexWorkbench {
        anchors.fill: parent
        anchors.margins: Theme.spacingL
        showTitle: true
        defaultOutputDirectory: root.configuredOutputDirectory
        useCurrentColor: root.configuredCurrentColor
        persistOutputDirectory: directory => {
            root.setData("outputDirectory", directory);
            root.configuredOutputDirectory = directory;
        }
    }
}
