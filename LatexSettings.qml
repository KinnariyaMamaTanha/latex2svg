import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins
import "LatexI18n.js" as L10n

PluginSettings {
    id: root
    pluginId: "latex2svg"

    property string languageOverride: ""
    readonly property string interfaceLanguage: L10n.resolveLanguage(languageOverride, SessionData.locale, Qt.locale().name)
    readonly property string introText: root.tr("settingsIntro")
    readonly property string autoCopyLabelText: root.tr("autoCopyLabel")

    function tr(key, values) {
        return L10n.tr(root.interfaceLanguage, key, values);
    }

    StyledText {
        width: parent.width
        text: "LaTeX → SVG"
        color: Theme.surfaceText
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
    }

    StyledText {
        width: parent.width
        text: root.introText
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
        wrapMode: Text.WordWrap
    }

    SelectionSetting {
        settingKey: "barDisplayMode"
        label: root.tr("barDisplayLabel")
        description: root.tr("barDisplayDescription")
        options: [
            {
                label: root.tr("barBoth"),
                value: "both"
            },
            {
                label: root.tr("barText"),
                value: "text"
            },
            {
                label: root.tr("barIcon"),
                value: "icon"
            }
        ]
        defaultValue: "both"
    }

    StringSetting {
        settingKey: "outputDirectory"
        label: root.tr("outputDirectoryLabel")
        description: root.tr("outputDirectoryDescription")
        placeholder: "~/Pictures/latex2svg"
        defaultValue: "~/Pictures/latex2svg"
    }

    ToggleSetting {
        settingKey: "autoSave"
        label: root.tr("autoSaveLabel")
        description: root.tr("autoSaveDescription")
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "autoCopy"
        label: root.autoCopyLabelText
        description: root.tr("autoCopyDescription")
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "currentColor"
        label: root.tr("currentColorLabel")
        description: root.tr("currentColorDescription")
        defaultValue: false
    }

    StyledText {
        width: parent.width
        text: root.tr("safetyNote")
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
        wrapMode: Text.WordWrap
    }
}
