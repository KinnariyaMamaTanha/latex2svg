//@ pragma UseQApplication
//@ pragma AppId com.danklinux.latex2svg.smoke

import QtQuick
import Quickshell
import qs.Common

ShellRoot {
    id: root

    LatexBarWidget {
        id: barSurface
        visible: false
    }

    LatexDesktopWidget {
        id: desktopSurface
        width: 580
        height: 650
        visible: false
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
            defaultOutputDirectory: "/tmp/latex2svg-qml-smoke-output"
            showTitle: true
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: false
        onTriggered: workbench.convertFormula()
    }

    Timer {
        interval: Number(Quickshell.env("LATEX2SVG_SMOKE_MS") || "5000")
        running: true
        repeat: false
        onTriggered: {
            console.info("LATEX2SVG_QML_SMOKE_OK", barSurface.width, desktopSurface.width, previewWindow.width, workbench.statusKind, workbench.savedPath);
            Qt.quit();
        }
    }
}
