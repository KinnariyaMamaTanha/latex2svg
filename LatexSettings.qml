import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "latex2svg"

    StyledText {
        width: parent.width
        text: "LaTeX → SVG"
        color: Theme.surfaceText
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
    }

    StyledText {
        width: parent.width
        text: "配置 Dank Bar 的外观，以及每次生成公式后的保存与剪贴板行为。"
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
        wrapMode: Text.WordWrap
    }

    SelectionSetting {
        settingKey: "barDisplayMode"
        label: "Dank Bar 显示"
        description: "选择在 Bar 上显示文字、函数图标，或同时显示两者。"
        options: [
            {
                label: "文字与图标",
                value: "both"
            },
            {
                label: "仅显示文字",
                value: "text"
            },
            {
                label: "仅显示图标",
                value: "icon"
            }
        ]
        defaultValue: "both"
    }

    StringSetting {
        settingKey: "outputDirectory"
        label: "默认保存位置"
        description: "支持绝对路径、~/ 开头的路径和 $HOME。目录不存在时会自动创建。"
        placeholder: "~/Pictures/latex2svg"
        defaultValue: "~/Pictures/latex2svg"
    }

    ToggleSetting {
        settingKey: "autoSave"
        label: "生成后自动保存"
        description: "关闭后仍会生成并预览 SVG，可在工作台中手动保存。"
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "autoCopy"
        label: "生成后自动复制源码"
        description: "成功生成 SVG 后，立即把完整 SVG 文本复制到剪贴板。"
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "currentColor"
        label: "使用 currentColor"
        description: "把 SVG 中的纯黑色替换为 CSS currentColor，便于网页主题控制公式颜色。"
        defaultValue: false
    }

    StyledText {
        width: parent.width
        text: "转换在本机离线完成。latex 会以 -no-shell-escape 运行；关闭自动保存不会影响预览或手动复制。SVG 字形会转换为路径，不依赖查看设备上的 TeX 字体。"
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
        wrapMode: Text.WordWrap
    }
}
