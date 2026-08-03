import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets

Item {
    id: root

    property bool showTitle: true
    property string defaultOutputDirectory: "~/Pictures"
    property bool useCurrentColor: false
    property var persistOutputDirectory: null

    property bool busy: false
    property bool copying: false
    property string savedPath: ""
    property string svgCode: ""
    property url previewSource: ""
    property string statusKind: "idle"
    property string statusText: "等待输入"
    property string errorDetails: ""

    readonly property string converterPath: {
        const url = Qt.resolvedUrl("scripts/convert.py").toString();
        return decodeURIComponent(url.replace(/^file:\/\//, ""));
    }
    readonly property bool narrow: width < 520

    signal conversionSucceeded(string path, string svg)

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
        if (root.busy)
            return;

        const source = sourceArea.text.trim();
        if (source.length === 0) {
            root.statusKind = "error";
            root.statusText = "请先输入 LaTeX 源码";
            root.errorDetails = "输入不能为空。";
            return;
        }

        root.persistDirectory();
        root.busy = true;
        root.statusKind = "busy";
        root.statusText = "正在排版并生成 SVG…";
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

        const commandId = "latex2svg.convert." + Date.now() + "." + Math.random();
        Proc.runCommand(commandId, command, (stdout, exitCode) => {
            root.busy = false;
            let result = null;
            try {
                result = JSON.parse(stdout.trim());
            } catch (error) {
                root.statusKind = "error";
                root.statusText = "转换进程没有返回有效结果";
                root.errorDetails = stdout.trim().length > 0 ? stdout.trim() : "请确认 python3、latex 与 dvisvgm 可用。";
                ToastService.showError(root.statusText, root.errorDetails);
                return;
            }

            if (exitCode !== 0 || !result.ok) {
                root.statusKind = "error";
                root.statusText = result.error || "LaTeX 转换失败";
                root.errorDetails = result.details || "请检查公式语法与所用宏包。";
                ToastService.showError(root.statusText, root.errorDetails);
                return;
            }

            root.savedPath = result.path;
            root.svgCode = result.svg;
            root.statusKind = "success";
            root.statusText = "已保存 " + result.filename;
            root.errorDetails = "";
            root.previewSource = "";
            Qt.callLater(() => {
                root.previewSource = result.url + "?v=" + Date.now();
            });
            root.conversionSucceeded(result.path, result.svg);
            ToastService.showInfo("SVG 已生成", result.path);
        }, 0, 35000);
    }

    function copySvgSource() {
        if (root.copying || root.savedPath.length === 0)
            return;

        root.copying = true;
        const commandId = "latex2svg.copy." + Date.now() + "." + Math.random();
        Proc.runCommand(
            commandId,
            ["python3", root.converterPath, "copy", "--path=" + root.savedPath],
            (stdout, exitCode) => {
                root.copying = false;
                let result = null;
                try {
                    result = JSON.parse(stdout.trim());
                } catch (error) {
                    root.statusKind = "error";
                    root.statusText = "复制失败";
                    root.errorDetails = stdout.trim();
                    ToastService.showError(root.statusText, root.errorDetails);
                    return;
                }

                if (exitCode !== 0 || !result.ok) {
                    root.statusKind = "error";
                    root.statusText = result.error || "复制失败";
                    root.errorDetails = result.details || "";
                    ToastService.showError(root.statusText, root.errorDetails);
                    return;
                }

                root.statusKind = "success";
                root.statusText = "SVG 源码已复制";
                root.errorDetails = "";
                ToastService.showInfo("SVG 源码已复制到剪贴板");
            },
            0,
            12000
        );
    }

    onDefaultOutputDirectoryChanged: {
        if (!outputDirectoryField.getActiveFocus())
            outputDirectoryField.text = defaultOutputDirectory;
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
                    text: "离线排版 · 字形转路径"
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
                    if (root.statusKind === "error")
                        return Theme.withAlpha(Theme.error, 0.16);
                    return Theme.withAlpha(Theme.primary, 0.12);
                }

                StyledText {
                    id: statusLabel
                    anchors.centerIn: parent
                    text: root.statusKind === "success" ? "READY" : root.statusKind === "error" ? "ERROR" : "LOCAL"
                    color: root.statusKind === "error" ? Theme.error : root.statusKind === "success" ? Theme.success : Theme.primary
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
                        text: "LATEX SOURCE"
                        color: sourceArea.activeFocus ? Theme.primary : Theme.surfaceVariantText
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.Bold
                        font.letterSpacing: 0.7
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    StyledText {
                        text: sourceArea.text.length + " chars  ·  Ctrl+Enter"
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
                        placeholderText: "例如：\\frac{a}{b} 或 \\begin{aligned} … \\end{aligned}"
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
                labelText: "保存位置"
                leftIconName: "folder"
                placeholderText: "~/Pictures"
                showClearButton: true
                onEditingFinished: root.persistDirectory()
            }

            DankTextField {
                id: filenameField
                Layout.fillWidth: true
                Layout.preferredWidth: root.narrow ? -1 : 190
                labelText: "文件名（可选）"
                leftIconName: "description"
                placeholderText: "自动生成"
                showClearButton: true
                onAccepted: root.convertFormula()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingS

            DankButton {
                text: root.busy ? "转换中" : "生成 SVG"
                iconName: root.busy ? "hourglass_top" : "play_arrow"
                enabled: !root.busy
                enableScaleAnimation: true
                onClicked: root.convertFormula()
            }

            DankButton {
                text: root.copying ? "复制中" : "复制 SVG 源码"
                iconName: "content_copy"
                enabled: root.savedPath.length > 0 && !root.copying
                backgroundColor: Theme.surfaceContainerHighest
                textColor: Theme.surfaceText
                enableScaleAnimation: true
                onClicked: root.copySvgSource()
            }

            Item {
                Layout.fillWidth: true
            }

            DankSpinner {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                size: 24
                visible: root.busy || root.copying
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
                    anchors.fill: parent
                    anchors.margins: Theme.spacingL
                    source: root.previewSource
                    visible: source.toString().length > 0
                    asynchronous: true
                    cache: false
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                }

                Column {
                    anchors.centerIn: parent
                    spacing: Theme.spacingS
                    visible: root.previewSource.toString().length === 0 && !root.busy

                    DankIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: root.statusKind === "error" ? "error" : "function"
                        size: Theme.iconSizeLarge
                        color: root.statusKind === "error" ? Theme.error : Theme.outline
                    }

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(300, root.width - Theme.spacingXL * 2)
                        text: root.statusKind === "error" ? root.statusText : "公式预览会出现在这里"
                        color: root.statusKind === "error" ? Theme.error : Theme.surfaceVariantText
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
                name: root.statusKind === "success" ? "check_circle" : root.statusKind === "error" ? "error" : root.statusKind === "busy" ? "progress_activity" : "info"
                size: Theme.iconSizeSmall
                color: root.statusKind === "success" ? Theme.success : root.statusKind === "error" ? Theme.error : Theme.surfaceVariantText
            }

            StyledText {
                id: statusText
                Layout.fillWidth: true
                text: root.statusText + (root.savedPath.length > 0 && root.statusKind !== "error" ? "  ·  " + root.savedPath : "")
                color: root.statusKind === "error" ? Theme.error : Theme.surfaceVariantText
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideMiddle
                maximumLineCount: 1
            }
        }
    }
}
