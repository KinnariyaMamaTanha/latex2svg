# LaTeX to SVG for DankMaterialShell

一个面向 Dank Bar 的本地 LaTeX 数学公式转 SVG 插件。输入公式后即可预览、保存可移植 SVG，并把完整 SVG 源码复制到剪贴板。

![LaTeX to SVG 工作台](assets/screenshot.png)

## 功能

- 多行 LaTeX 输入，支持 `amsmath`、`amssymb` 与 `mathtools`
- Dank Bar 顶部、底部、左侧和右侧布局
- Bar 可配置为仅显示文字、仅显示图标或同时显示两者
- 默认保存至 `~/Pictures/latex2svg`，可在插件设置或工作台中修改
- 生成后自动保存和自动复制均可独立开关，默认启用
- 关闭自动保存后仍可预览，并可随时手动保存
- 同名文件自动追加序号，不覆盖已有文件
- 字形转换为 SVG path，成品不依赖 TeX 字体
- 可选输出 CSS `currentColor`
- 全部界面使用 DMS `Theme` 与 Dank 组件

> [!IMPORTANT]
> 2.0.0 起插件仅提供 Dank Bar 部件；旧版桌面部件已经移除。

## 配置

在 DMS 设置的“插件”页面展开 **LaTeX to SVG**：

| 设置 | 默认值 | 说明 |
| --- | --- | --- |
| Dank Bar 显示 | 文字与图标 | 可切换为仅文字或仅图标 |
| 默认保存位置 | `~/Pictures/latex2svg` | 支持绝对路径、`~/` 和 `$HOME` |
| 生成后自动保存 | 开 | 关闭后可使用“保存 SVG”按钮 |
| 生成后自动复制源码 | 开 | 复制完整 SVG 文本，不是文件路径 |
| 使用 `currentColor` | 关 | 便于网页主题控制公式颜色 |

## 依赖

需要以下命令：

```bash
command -v python3 latex dvisvgm dms
```

在 Fedora 上，`latex` 和 `dvisvgm` 通常由 TeX Live 软件包提供。转换完全离线；`latex` 固定使用 `-no-shell-escape`，用户输入不会拼接到 shell 命令中。

## 安装

### 从 GitHub 安装

```bash
git clone https://github.com/KinnariyaMamaTanha/latex2svg.git \
  ~/.config/DankMaterialShell/plugins/latex2svg
```

随后打开 DMS 设置的“插件”页面，扫描并启用 **LaTeX to SVG**，再将 `latex2svg` 添加到 Dank Bar 布局。

### 本地开发安装

```bash
ln -s /path/to/latex2svg ~/.config/DankMaterialShell/plugins/latex2svg
dms ipc call plugin-scan scan
dms ipc call plugins enable latex2svg
```

插件市场收录状态可在 [DMS Plugin Registry](https://github.com/AvengeMedia/dms-plugin-registry) 中查询。

## 使用

普通公式无需手动添加数学环境：

```latex
\int_{-\infty}^{\infty} e^{-x^2}\,dx = \sqrt{\pi}
```

也可以输入完整环境：

```latex
\begin{aligned}
f(x) &= x^2 + 2x + 1 \\
     &= (x + 1)^2
\end{aligned}
```

按 `Ctrl+Enter` 或点击“生成 SVG”。若输入完整 `\documentclass ... \begin{document}` 文档，插件会原样编译；否则会自动补齐适合数学公式的文档骨架。

## 验证

```bash
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
python3 -m json.tool plugin.json >/dev/null
/usr/lib64/qt6/bin/qmlformat --ignore-settings -n \
  StartupCheck.qml LatexSettings.qml LatexBarWidget.qml LatexWorkbench.qml \
  tests/qml/SmokeHarness.qml >/dev/null
```

`qmllint` 对 DMS 的运行时 `qs.*` import 会产生假阳性；本项目以 `qmlformat` 解析、官方 manifest schema、转换集成测试和实际 DMS 加载作为验证门槛。

## 安全与隐私

- 所有转换均在本机完成，不上传公式内容。
- LaTeX 禁用 shell escape。
- 进程调用使用参数数组，不把输入插入 shell 字符串。
- 仓库示例、测试和截图不包含开发者本机的用户目录或绝对路径。
