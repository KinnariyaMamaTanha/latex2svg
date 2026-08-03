//@ pragma UseQApplication
//@ pragma AppId com.danklinux.latex2svg.smoke

import QtQuick
import Quickshell
import qs.Common

ShellRoot {
    id: root

    property bool barModesValid: false

    LatexBarWidget {
        id: barSurface
        visible: false
    }

    Component {
        id: settingsSurface

        LatexSettings {}
    }

    FloatingWindow {
        id: previewWindow
        title: "latex2svg-smoke"
        minimumSize: Qt.size(640, 720)
        maximumSize: Qt.size(640, 720)
        color: Theme.surface
        visible: true

        LatexWorkbench {
            id: workbench
            anchors.fill: parent
            anchors.margins: Theme.spacingL
            defaultOutputDirectory: Quickshell.env("LATEX2SVG_SMOKE_OUTPUT") || "/tmp/latex2svg-qml-smoke-output"
            autoCopy: Quickshell.env("LATEX2SVG_SMOKE_COPY") === "1"
            autoSave: Quickshell.env("LATEX2SVG_SMOKE_NO_SAVE") !== "1"
            showTitle: true
        }
    }

    Timer {
        interval: 250
        running: true
        repeat: false
        onTriggered: {
            barSurface.pluginData = {
                "barDisplayMode": "text"
            };
            const textModeValid = barSurface.showBarText && !barSurface.showBarIcon;
            barSurface.pluginData = {
                "barDisplayMode": "icon"
            };
            const iconModeValid = !barSurface.showBarText && barSurface.showBarIcon;
            barSurface.pluginData = {
                "barDisplayMode": "both"
            };
            const bothModeValid = barSurface.showBarText && barSurface.showBarIcon;
            root.barModesValid = textModeValid && iconModeValid && bothModeValid;
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: false
        onTriggered: workbench.convertFormula()
    }

    Timer {
        interval: 2500
        running: Quickshell.env("LATEX2SVG_SMOKE_MANUAL_SAVE") === "1"
        repeat: false
        onTriggered: workbench.saveSvg()
    }

    Timer {
        interval: Number(Quickshell.env("LATEX2SVG_SMOKE_MS") || "5000")
        running: true
        repeat: false
        onTriggered: {
            console.info("LATEX2SVG_QML_SMOKE_OK", barSurface.width, previewWindow.width, root.barModesValid, workbench.statusKind, workbench.savedPath);
            Qt.quit();
        }
    }
}
