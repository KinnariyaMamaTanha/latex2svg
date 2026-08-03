# LaTeX to SVG for DankMaterialShell

一个同时支持 Dank Bar 与桌面组件的 DMS 1.5+ 插件。它在本机把 LaTeX 数学公式转换成可移植 SVG，提供即时预览、默认保存目录设置和完整 SVG 源码复制。

## 功能

- 多行 LaTeX 输入，支持 `amsmath`、`amssymb` 与 `mathtools`
- Dank Bar 横向/纵向布局与弹出工作台
- 可拖动、可缩放、可直接获取键盘焦点的桌面工作台
- 默认保存至 `~/Pictures`，可在插件设置或工作台内修改
- 同名文件自动追加序号，避免覆盖已有文件
- 一键复制完整 SVG 文本，而不是文件路径
- 字形转为 SVG path，成品不依赖 TeX 字体
- 全部控件使用 DMS `Theme`、`DankButton`、`DankTextField`、`DankIcon` 等组件

## 依赖

需要以下命令：

```bash
command -v python3 latex dvisvgm dms
```

转换完全离线。`latex` 固定使用 `-no-shell-escape`，用户输入不会拼接到 shell 命令中。

## 安装

把仓库复制或软链接到 DMS 插件目录：

```bash
ln -s /path/to/latex2svg ~/.config/DankMaterialShell/plugins/latex2svg
```

然后：

1. 打开 DMS 设置的“插件”页面，扫描并启用 **LaTeX to SVG**。
2. 在 Dank Bar 布局中添加 `latex2svg`；顶部、底部、左侧和右侧 Bar 均受支持。
3. 在桌面组件编辑界面添加 **LaTeX to SVG**，再拖动或缩放到合适尺寸。

插件 manifest 使用 DMS 1.5 引入的 composite 表面，因此要求 DMS `>=1.5.0`。

## 使用

输入普通公式时无需添加数学环境：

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

按 `Ctrl+Enter` 或点击“生成 SVG”。成功后可点击“复制 SVG 源码”。若输入完整 `\documentclass ... \begin{document}` 文档，插件会原样编译；否则会自动补齐适合数学公式的文档骨架。

## 验证

```bash
python3 -m unittest discover -s tests -v
python3 -m json.tool plugin.json >/dev/null
/usr/lib64/qt6/bin/qmlformat --ignore-settings LatexWorkbench.qml >/dev/null
```

`qmllint` 对 DMS 的运行时 `qs.*` import 会产生假阳性；项目以 `qmlformat` 解析、官方 manifest schema、转换集成测试和实际 DMS 加载作为主要验证门槛。
