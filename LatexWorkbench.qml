import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import "LatexI18n.js" as L10n

Item {
    id: root

    property bool showTitle: true
    property string languageOverride: ""
    property string defaultOutputDirectory: "~/Pictures/latex2svg"
    property bool useCurrentColor: false
    property bool autoSave: true
    property bool autoCopy: true
    property real previewRenderScale: 4.0
    property var persistOutputDirectory: null

    property bool busy: false
    property bool saving: false
    property bool copying: false
    property bool copied: false
    property string savedPath: ""
    property string workingPath: ""
    property string svgCode: ""
    property url previewSource: ""
    property string statusKind: "idle"
    property string statusText: root.tr("statusIdle")
    property string errorDetails: ""

    readonly property string converterPath: {
        const url = Qt.resolvedUrl("scripts/convert.py").toString();
        return decodeURIComponent(url.replace(/^file:\/\//, ""));
    }
    readonly property bool narrow: width < 520
    readonly property string interfaceLanguage: L10n.resolveLanguage(languageOverride, SessionData.locale, Qt.locale().name)
    readonly property bool previewReady: previewImage.status === Image.Ready
    readonly property int previewRasterWidth: previewImage.sourceSize.width

    signal conversionSucceeded(string path, string svg)

    function tr(key, values) {
        return L10n.tr(root.interfaceLanguage, key, values);
    }

    function backendMessage(message) {
        return L10n.backendMessage(root.interfaceLanguage, message);
    }

    function displayPath(path) {
        const homeDirectory = Quickshell.env("HOME") || "";
        if (homeDirectory.length > 0 && path.startsWith(homeDirectory + "/"))
            return "~" + path.slice(homeDirectory.length);
        return path;
    }

    function persistDirectory() {
        const directory = outputDirectoryField.text.trim();
        if (directory.length === 0) {
            outputDirectoryField.text = root.defaultOutputDirectory;
            return;
        }
        if (root.persistOutputDirectory)
            root.persistOutputDirectory(directory);
    }

    function convertFormula() {
        if (root.busy || root.saving || root.copying)
            return;

        const source = sourceArea.text.trim();
        if (source.length === 0) {
            root.statusKind = "error";
            root.statusText = root.tr("inputRequired");
            root.errorDetails = root.tr("inputEmptyDetails");
            return;
        }

        root.persistDirectory();
        root.busy = true;
        root.saving = false;
        root.copying = false;
        root.copied = false;
        root.savedPath = "";
        root.workingPath = "";
        root.svgCode = "";
        root.previewSource = "";
        root.statusKind = "busy";
        root.statusText = root.tr("statusGenerating");
        root.errorDetails = "";

        const command = [
            "python3",
            root.converterPath,
            "convert",
            "--output-dir=" + outputDirectoryField.text.trim(),
            "--filename=" + filenameField.text.trim(),
            "--source=" + source
        ];
        if (root.useCurrentColor)
            command.push("--current-color");
        if (!root.autoSave)
            command.push("--no-save");
        if (root.autoCopy)
            command.push("--copy");

        const commandId = "latex2svg.convert." + Date.now() + "." + Math.random();
        Proc.runCommand(commandId, command, (stdout, exitCode) => {
            root.busy = false;
            let result = null;
            try {
                result = JSON.parse(stdout.trim());
            } catch (error) {
                root.statusKind = "error";
                root.statusText = root.tr("invalidConvertResponse");
                root.errorDetails = stdout.trim().length > 0 ? stdout.trim() : root.tr("dependenciesHint");
                ToastService.showError(root.statusText, root.errorDetails);
                return;
            }

            if (exitCode !== 0 || !result.ok) {
                root.statusKind = "error";
                root.statusText = root.backendMessage(result.error || root.tr("conversionFailed"));
                root.errorDetails = result.details || root.tr("syntaxHint");
                ToastService.showError(root.statusText, root.errorDetails);
                return;
            }

            root.savedPath = result.path || "";
            root.workingPath = result.copy_path || root.savedPath;
            root.svgCode = result.svg;
            root.copied = result.copied === true;
            if (result.copy_error) {
                root.statusKind = "warning";
                root.statusText = root.savedPath.length > 0 ? root.tr("savedCopyFailed") : root.tr("generatedCopyFailed");
                root.errorDetails = result.copy_error.details || result.copy_error.message || "";
                ToastService.showWarning(root.statusText, root.errorDetails);
            } else {
                root.statusKind = "success";
                if (root.savedPath.length > 0 && root.copied)
                    root.statusText = root.tr("generatedSavedCopied");
                else if (root.savedPath.length > 0)
                    root.statusText = root.tr("savedFile", [result.filename]);
                else if (root.copied)
                    root.statusText = root.tr("generatedCopied");
                else
                    root.statusText = root.tr("generatedUnsaved");
                root.errorDetails = "";
            }
            root.previewSource = "";
            Qt.callLater(() => {
                root.previewSource = result.url + "?v=" + Date.now();
            });
            root.conversionSucceeded(result.path, result.svg);
            if (!result.copy_error)
                ToastService.showInfo(root.statusText, root.displayPath(root.savedPath));
        }, 0, 35000);
    }

    function saveSvg() {
        if (root.busy || root.saving || root.copying || root.workingPath.length === 0 || root.savedPath.length > 0)
            return;

        root.persistDirectory();
        root.saving = true;
        root.statusKind = "busy";
        root.statusText = root.tr("statusSaving");
        root.errorDetails = "";
        const commandId = "latex2svg.save." + Date.now() + "." + Math.random();
        Proc.runCommand(
            commandId,
            [
                "python3",
                root.converterPath,
                "save",
                "--path=" + root.workingPath,
                "--output-dir=" + outputDirectoryField.text.trim(),
                "--filename=" + filenameField.text.trim()
            ],
            (stdout, exitCode) => {
                root.saving = false;
                let result = null;
                try {
                    result = JSON.parse(stdout.trim());
                } catch (error) {
                    root.statusKind = "error";
                    root.statusText = root.tr("invalidSaveResponse");
                    root.errorDetails = stdout.trim();
                    ToastService.showError(root.statusText, root.errorDetails);
                    return;
                }

                if (exitCode !== 0 || !result.ok) {
                    root.statusKind = "error";
                    root.statusText = root.backendMessage(result.error || root.tr("saveFailed"));
                    root.errorDetails = result.details || "";
                    ToastService.showError(root.statusText, root.errorDetails);
                    return;
                }

                root.savedPath = result.path;
                root.workingPath = result.path;
                root.statusKind = "success";
                root.statusText = root.copied ? root.tr("savedImageCopied") : root.tr("savedFile", [result.filename]);
                root.errorDetails = "";
                ToastService.showInfo(root.tr("toastSaved"), root.displayPath(result.path));
            },
            0,
            12000
        );
    }

    function copySvgImage() {
        if (root.busy || root.saving || root.copying || root.workingPath.length === 0)
            return;

        root.copying = true;
        const commandId = "latex2svg.copy." + Date.now() + "." + Math.random();
        Proc.runCommand(
            commandId,
            ["python3", root.converterPath, "copy", "--path=" + root.workingPath],
            (stdout, exitCode) => {
                root.copying = false;
                let result = null;
                try {
                    result = JSON.parse(stdout.trim());
                } catch (error) {
                    root.statusKind = "error";
                    root.statusText = root.tr("copyFailed");
                    root.errorDetails = stdout.trim();
                    ToastService.showError(root.statusText, root.errorDetails);
                    return;
                }

                if (exitCode !== 0 || !result.ok) {
                    root.statusKind = "error";
                    root.statusText = root.backendMessage(result.error || root.tr("copyFailed"));
                    root.errorDetails = result.details || "";
                    ToastService.showError(root.statusText, root.errorDetails);
                    return;
                }

                root.statusKind = "success";
                root.statusText = root.tr("imageCopied");
                root.errorDetails = "";
                root.copied = true;
                ToastService.showInfo(root.tr("imageCopiedToast"));
            },
            0,
            12000
        );
    }

    onDefaultOutputDirectoryChanged: {
        if (!outputDirectoryField.getActiveFocus())
            outputDirectoryField.text = defaultOutputDirectory;
    }

    onInterfaceLanguageChanged: {
        if (root.statusKind === "idle")
            root.statusText = root.tr("statusIdle");
    }

    Component.onCompleted: outputDirectoryField.text = defaultOutputDirectory

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.spacingM

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: visible ? Math.max(titleColumn.implicitHeight, 38) : 0
            visible: root.showTitle
            spacing: Theme.spacingM

            Rectangle {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                radius: Theme.cornerRadius
                color: Theme.primaryContainer

                DankIcon {
                    anchors.centerIn: parent
                    name: "function"
                    size: Theme.iconSize
                    color: Theme.primary
                }
            }

            Column {
                id: titleColumn
                Layout.fillWidth: true
                spacing: 1

                StyledText {
                    text: "LaTeX → SVG"
                    color: Theme.surfaceText
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Font.Bold
                }

                StyledText {
                    text: root.tr("subtitle")
                    color: Theme.surfaceVariantText
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            Rectangle {
                Layout.preferredWidth: statusLabel.implicitWidth + Theme.spacingM * 2
                Layout.preferredHeight: 28
                radius: 14
                color: {
                    if (root.statusKind === "success")
                        return Theme.withAlpha(Theme.success, 0.16);
                    if (root.statusKind === "warning")
                        return Theme.withAlpha(Theme.warning, 0.16);
                    if (root.statusKind === "error")
                        return Theme.withAlpha(Theme.error, 0.16);
                    return Theme.withAlpha(Theme.primary, 0.12);
                }

                StyledText {
                    id: statusLabel
                    anchors.centerIn: parent
                    text: root.statusKind === "success" ? "READY" : root.statusKind === "warning" ? "CHECK" : root.statusKind === "error" ? "ERROR" : "LOCAL"
                    color: root.statusKind === "error" ? Theme.error : root.statusKind === "warning" ? Theme.warning : root.statusKind === "success" ? Theme.success : Theme.primary
                    font.pixelSize: Theme.fontSizeSmall
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                }
            }
        }

        StyledRect {
            Layout.fillWidth: true
            Layout.preferredHeight: root.narrow ? 154 : 178
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHigh
            border.width: sourceArea.activeFocus ? 2 : 1
            border.color: sourceArea.activeFocus ? Theme.primary : Theme.withAlpha(Theme.outline, 0.28)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spacingM
                spacing: Theme.spacingS

                RowLayout {
                    Layout.fillWidth: true

                    StyledText {
                        text: root.tr("sourceLabel")
                        color: sourceArea.activeFocus ? Theme.primary : Theme.surfaceVariantText
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.Bold
                        font.letterSpacing: 0.7
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    StyledText {
                        text: root.tr("charsShortcut", [sourceArea.text.length])
                        color: Theme.surfaceVariantText
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }

                QQC2.ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    QQC2.TextArea {
                        id: sourceArea
                        width: parent.width
                        text: "\\int_{-\\infty}^{\\infty} e^{-x^2}\\,dx = \\sqrt{\\pi}"
                        placeholderText: root.tr("sourcePlaceholder")
                        color: Theme.surfaceText
                        placeholderTextColor: Theme.surfaceVariantText
                        selectionColor: Theme.primaryContainer
                        selectedTextColor: Theme.primary
                        font.family: "Fira Code"
                        font.pixelSize: Theme.fontSizeMedium
                        wrapMode: TextEdit.Wrap
                        selectByMouse: true
                        padding: 0
                        background: null

                        Keys.onPressed: event => {
                            if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                                root.convertFormula();
                                event.accepted = true;
                            }
                        }
                    }
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: root.narrow ? 1 : 2
            columnSpacing: Theme.spacingM
            rowSpacing: Theme.spacingS

            DankTextField {
                id: outputDirectoryField
                Layout.fillWidth: true
                labelText: root.tr("outputLocation")
                leftIconName: "folder"
                placeholderText: "~/Pictures/latex2svg"
                showClearButton: true
                onEditingFinished: root.persistDirectory()
            }

            DankTextField {
                id: filenameField
                Layout.fillWidth: true
                Layout.preferredWidth: root.narrow ? -1 : 190
                labelText: root.tr("filenameOptional")
                leftIconName: "description"
                placeholderText: root.tr("autoFilename")
                showClearButton: true
                onAccepted: root.convertFormula()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingS

            DankButton {
                text: root.busy ? root.tr("converting") : root.tr("generateSvg")
                iconName: root.busy ? "hourglass_top" : "play_arrow"
                enabled: !root.busy && !root.saving && !root.copying
                enableScaleAnimation: true
                onClicked: root.convertFormula()
            }

            DankButton {
                text: root.saving ? root.tr("saving") : root.savedPath.length > 0 ? root.tr("saved") : root.tr("saveSvg")
                iconName: root.savedPath.length > 0 ? "check" : "save"
                enabled: root.workingPath.length > 0 && root.savedPath.length === 0 && !root.busy && !root.saving && !root.copying
                backgroundColor: Theme.surfaceContainerHighest
                textColor: Theme.surfaceText
                enableScaleAnimation: true
                onClicked: root.saveSvg()
            }

            DankButton {
                text: root.copying ? root.tr("copying") : root.tr("copySvgImage")
                iconName: root.copied ? "check" : "content_copy"
                enabled: root.workingPath.length > 0 && !root.copying && !root.busy && !root.saving
                backgroundColor: Theme.surfaceContainerHighest
                textColor: Theme.surfaceText
                enableScaleAnimation: true
                onClicked: root.copySvgImage()
            }

            Item {
                Layout.fillWidth: true
            }

            DankSpinner {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                size: 24
                visible: root.busy || root.saving || root.copying
                running: visible
            }
        }

        StyledRect {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 132
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHighest
            border.width: 1
            border.color: Theme.withAlpha(Theme.outline, 0.22)

            Rectangle {
                anchors.fill: parent
                anchors.margins: Theme.spacingM
                radius: Math.max(4, Theme.cornerRadius - 4)
                color: root.previewSource.toString().length > 0 ? "#ffffff" : "transparent"

                Image {
                    id: previewImage
                    anchors.fill: parent
                    anchors.margins: Theme.spacingL
                    source: root.previewSource
                    visible: source.toString().length > 0
                    asynchronous: true
                    cache: false
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: false
                    sourceSize.width: Math.max(1, Math.ceil(width * root.previewRenderScale))
                    sourceSize.height: 0
                }

                Column {
                    anchors.centerIn: parent
                    spacing: Theme.spacingS
                    visible: root.previewSource.toString().length === 0 && !root.busy

                    DankIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: root.statusKind === "error" ? "error" : root.statusKind === "warning" ? "warning" : "function"
                        size: Theme.iconSizeLarge
                        color: root.statusKind === "error" ? Theme.error : root.statusKind === "warning" ? Theme.warning : Theme.outline
                    }

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(300, root.width - Theme.spacingXL * 2)
                        text: root.statusKind === "error" || root.statusKind === "warning" ? root.statusText : root.tr("previewPlaceholder")
                        color: root.statusKind === "error" ? Theme.error : root.statusKind === "warning" ? Theme.warning : Theme.surfaceVariantText
                        font.pixelSize: Theme.fontSizeMedium
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }
                }

                DankSpinner {
                    anchors.centerIn: parent
                    size: 42
                    visible: root.busy
                    running: visible
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(statusIcon.height, statusText.implicitHeight)
            spacing: Theme.spacingS

            DankIcon {
                id: statusIcon
                name: root.statusKind === "success" ? "check_circle" : root.statusKind === "warning" ? "warning" : root.statusKind === "error" ? "error" : root.statusKind === "busy" ? "progress_activity" : "info"
                size: Theme.iconSizeSmall
                color: root.statusKind === "success" ? Theme.success : root.statusKind === "warning" ? Theme.warning : root.statusKind === "error" ? Theme.error : Theme.surfaceVariantText
            }

            StyledText {
                id: statusText
                Layout.fillWidth: true
                text: root.statusText + (root.savedPath.length > 0 && root.statusKind !== "error" ? "  ·  " + root.displayPath(root.savedPath) : "")
                color: root.statusKind === "error" ? Theme.error : root.statusKind === "warning" ? Theme.warning : Theme.surfaceVariantText
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideMiddle
                maximumLineCount: 1
            }
        }
    }
}
