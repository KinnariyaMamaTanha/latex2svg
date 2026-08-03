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
        text: "Dank Bar 与桌面组件共用这些默认设置。桌面组件内修改路径时，会为该桌面实例保存覆盖值。"
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
        wrapMode: Text.WordWrap
    }

    StringSetting {
        settingKey: "outputDirectory"
        label: "默认保存位置"
        description: "支持绝对路径、~/ 开头的路径和 $HOME。目录不存在时会自动创建。"
        placeholder: "~/Pictures"
        defaultValue: "~/Pictures"
    }

    SliderSetting {
        settingKey: "desktopOpacity"
        label: "桌面组件不透明度"
        description: "调整桌面工作台背景的不透明度。"
        defaultValue: 94
        minimum: 55
        maximum: 100
        unit: "%"
        leftIcon: "opacity"
    }

    ToggleSetting {
        settingKey: "currentColor"
        label: "使用 currentColor"
        description: "把 SVG 中的纯黑色替换为 CSS currentColor，便于网页主题控制公式颜色。"
        defaultValue: false
    }

    StyledText {
        width: parent.width
        text: "转换在本机离线完成。latex 会以 -no-shell-escape 运行；SVG 字形会转换为路径，不依赖查看设备上的 TeX 字体。"
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
        wrapMode: Text.WordWrap
    }
}
