//@ pragma UseQApplication
//@ pragma AppId com.danklinux.latex2svg.smoke

import QtQuick
import Quickshell
import qs.Common

ShellRoot {
    id: root

    property bool barModesValid: false
    property bool localizationValid: false
    property bool captureStarted: false
    property bool screenshotSaved: false
    readonly property string screenshotPath: Quickshell.env("LATEX2SVG_SMOKE_SCREENSHOT") || ""
    readonly property real screenshotScale: Number(Quickshell.env("LATEX2SVG_SMOKE_SCREENSHOT_SCALE") || "2")

    LatexBarWidget {
        id: barSurface
        visible: false
        languageOverride: Quickshell.env("LATEX2SVG_SMOKE_LANG") || ""
    }

    LatexSettings {
        id: settingsSurface
        visible: false
        width: 640
    }

    FloatingWindow {
        id: previewWindow
        title: "latex2svg-smoke"
        minimumSize: Qt.size(640, 720)
        maximumSize: Qt.size(640, 720)
        color: Theme.surface
        visible: true

        Rectangle {
            id: captureSurface
            anchors.fill: parent
            color: Theme.surface

            LatexWorkbench {
                id: workbench
                anchors.fill: parent
                anchors.margins: Theme.spacingL
                languageOverride: Quickshell.env("LATEX2SVG_SMOKE_LANG") || ""
                defaultOutputDirectory: Quickshell.env("LATEX2SVG_SMOKE_OUTPUT") || "/tmp/latex2svg-qml-smoke-output"
                autoCopy: Quickshell.env("LATEX2SVG_SMOKE_COPY") === "1"
                autoSave: Quickshell.env("LATEX2SVG_SMOKE_NO_SAVE") !== "1"
                showTitle: true
            }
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

            settingsSurface.languageOverride = "zh_CN";
            const chineseValid = settingsSurface.interfaceLanguage === "zh" && settingsSurface.autoCopyLabelText === "生成后自动复制图像";
            settingsSurface.languageOverride = "en_US";
            const englishValid = settingsSurface.interfaceLanguage === "en" && settingsSurface.autoCopyLabelText === "Copy image automatically after generation";
            settingsSurface.languageOverride = "";
            root.localizationValid = chineseValid && englishValid;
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
        interval: 200
        running: root.screenshotPath.length > 0 && !root.screenshotSaved
        repeat: true
        onTriggered: {
            if (root.captureStarted || !workbench.previewReady)
                return;
            root.captureStarted = true;
            captureSurface.grabToImage(result => {
                root.screenshotSaved = result.saveToFile(root.screenshotPath);
                console.info("LATEX2SVG_QML_SCREENSHOT", root.screenshotSaved, result.image.width, result.image.height);
            }, Qt.size(Math.round(captureSurface.width * root.screenshotScale), Math.round(captureSurface.height * root.screenshotScale)));
        }
    }

    Timer {
        interval: Number(Quickshell.env("LATEX2SVG_SMOKE_MS") || "5000")
        running: true
        repeat: false
        onTriggered: {
            console.info("LATEX2SVG_QML_SMOKE_OK", barSurface.width, previewWindow.width, root.barModesValid, root.localizationValid, workbench.interfaceLanguage, workbench.previewReady, workbench.previewRasterWidth, workbench.statusKind, workbench.savedPath, root.screenshotSaved);
            Qt.quit();
        }
    }
}
