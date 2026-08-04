# DankMaterialShell LaTeX 转 SVG 插件

[English](README.md) | 简体中文

一个面向 Dank Bar 的本地 LaTeX 数学公式转 SVG 插件。输入公式后即可查看清晰预览、保存矢量文件，或把生成的 SVG 作为图像复制到剪贴板。

![带有清晰公式预览的 LaTeX to SVG 工作台](assets/screenshot.png)

## 功能

- 多行 LaTeX 输入，支持 `amsmath`、`amssymb` 与 `mathtools`
- 以逻辑宽度的 4 倍栅格化预览，在 HiDPI 屏幕上保持清晰
- 支持位于顶部、底部、左侧或右侧的 Dank Bar
- Bar 可配置为仅显示文字、仅显示图标或同时显示文字与图标
- 根据 DMS 界面语言自动显示中文或英文
- 默认保存至 `~/Pictures/latex2svg`
- 自动保存与自动复制可分别开关，默认均开启
- 以 `image/svg+xml` MIME 类型复制 SVG 图像，而不是复制源码文本
- 生成后可随时手动保存或复制图像
- 同名文件自动追加序号，绝不覆盖现有文件
- 字形转换为 SVG path，成品不依赖 TeX 字体
- 可选输出 CSS `currentColor`

> [!IMPORTANT]
> 从 2.0.0 起，插件仅提供 Dank Bar 部件，旧桌面部件已经移除。2.1.0 是一次渐进式功能更新，主要改善预览清晰度、图像复制和本地化。

## 依赖

需要以下命令：

```bash
command -v git python3 latex dvisvgm dms
```

在 Fedora 上，`latex` 和 `dvisvgm` 通常由 TeX Live 软件包提供。转换完全离线，且 `latex` 始终使用 `-no-shell-escape`。

## 安装

### 从 DMS 插件市场安装

打开 DMS 设置（`Mod` + `,`）→ 插件 → **Browse**，搜索 **LaTeX to SVG** 并安装。也可以使用插件 ID 从命令行安装：

```bash
dms plugins install latex2svg
```

随着 [PR #707](https://github.com/AvengeMedia/dms-plugin-registry/pull/707) 合并，本插件已收录至官方 [DMS Plugin Registry](https://plugins.danklinux.com/)。

安装后进入设置 → Dank Bar → Widgets，选择目标 Bar 与区域，点击 **Add Widget**，添加 `latex2svg`。

### 从 GitHub 手动安装

```bash
mkdir -p ~/.config/DankMaterialShell/plugins
git clone https://github.com/KinnariyaMamaTanha/latex2svg.git \
  ~/.config/DankMaterialShell/plugins/latex2svg
```

随后打开 DMS 设置 → 插件，扫描插件并启用 **LaTeX to SVG**。再进入设置 → Dank Bar → Widgets，选择目标 Bar 与区域，点击 **Add Widget**，添加 `latex2svg`。

### 本地开发安装

```bash
ln -s /path/to/latex2svg ~/.config/DankMaterialShell/plugins/latex2svg
dms ipc call plugin-scan scan
dms ipc call plugins enable latex2svg
```

进入设置 → Dank Bar → Widgets → **Add Widget**，把开发版本放置到 Bar 上。

## 配置

在 DMS 设置的“插件”页面展开 **LaTeX to SVG**。

| 设置 | 默认值 | 行为 |
| --- | --- | --- |
| Dank Bar 显示 | 文字与图标 | 可切换为仅文字或仅图标 |
| 默认保存位置 | `~/Pictures/latex2svg` | 支持绝对路径、`~/` 和 `$HOME` |
| 生成后自动保存 | 开 | 关闭后可在预览完成后使用“保存 SVG” |
| 生成后自动复制图像 | 开 | 以 `image/svg+xml` 发布生成的矢量图像 |
| 使用 `currentColor` | 关 | 允许网页主题控制公式颜色 |

### 界面语言

配置页面和工作台会跟随 DMS 的界面区域设置。以 `zh` 开头的区域设置显示简体中文，其余区域设置显示英文。如果 DMS 没有指定界面区域，插件会回退到系统 Qt 区域设置。界面不会同时堆叠两种语言的标签。

## 使用

普通公式无需手动添加数学环境：

```latex
\int_{-\infty}^{\infty} e^{-x^2}\,dx = \sqrt{\pi}
```

也可以输入已有环境：

```latex
\begin{aligned}
f(x) &= x^2 + 2x + 1 \\
     &= (x + 1)^2
\end{aligned}
```

按 `Ctrl+Enter` 或点击“生成 SVG”。如果输入完整的 `\documentclass ... \begin{document}` 文档，插件会原样编译；否则会自动补齐安全的数学公式文档骨架。

### 保存与复制行为

- 开启自动保存时，SVG 会在生成过程中写入配置目录。
- 关闭自动保存时，私有运行时缓存会保留最近的预览，并保持“保存 SVG”可用。手动保存使用配置目录和相同的同名文件序号规则。
- 开启自动复制时，同一次生成操作会把 `image/svg+xml` 发布到剪贴板。
- “复制 SVG 图像”可以再次手动执行图像复制。

剪贴板有意不包含普通 SVG 源码文本或文件路径。支持 SVG 剪贴板图像的应用会保留矢量内容；如果目标应用不接受 `image/svg+xml`，请先保存文件，再在该应用中导入。

## 预览清晰度

Qt 会先栅格化可缩放图像源，再将其显示到界面。插件现在请求逻辑显示宽度 4 倍的预览，并平滑缩小到显示区域，避免把 SVG 较小的固有尺寸直接放大而产生模糊。此设置只影响屏幕预览；保存和复制的 SVG 始终保持矢量格式。

## 验证

```bash
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
python3 -m json.tool plugin.json >/dev/null
/usr/lib64/qt6/bin/qmlformat --ignore-settings -n \
  StartupCheck.qml LatexSettings.qml LatexBarWidget.qml LatexWorkbench.qml \
  tests/qml/SmokeHarness.qml >/dev/null

python3 -c 'import json,jsonschema; jsonschema.validate(json.load(open("plugin.json")), json.load(open("/usr/share/quickshell/dms/PLUGINS/plugin-schema.json")))'
dms ipc call plugin-scan scan
dms ipc call plugins status latex2svg
dms ipc call plugin-scan status latex2svg
```

请在仓库根目录运行以上命令。示例中的 `qmlformat` 和 schema 路径对应 Fedora 与标准 DMS 安装；其他发行版需要按 Qt 和 DMS 数据目录调整。schema 命令还需要 Python `jsonschema` 模块。`qmllint` 会对运行时提供的 `qs.*` import 产生假阳性，因此本项目以 Qt 解析、官方 DMS manifest schema、转换集成测试、剪贴板 MIME 检查和实际 DMS 加载作为验证门槛。

## 安全与隐私

- 公式转换全部在本机完成，不上传输入内容。
- LaTeX shell escape 已禁用。
- 进程调用使用参数数组，不把输入拼接进 shell 命令。
- 未保存预览使用权限受限的私有运行时目录。
- UI 消息将用户主目录缩写为 `~`。
- 文档、测试、截图和可达 Git 历史都会检查个人主目录路径。

## 版本管理

项目遵循[语义化版本](https://semver.org/lang/zh-CN/)。兼容的新功能只增加次版本号，修复只增加补丁版本号；只有明确的兼容性破坏才会增加主版本号。
