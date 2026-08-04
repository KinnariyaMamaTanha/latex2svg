# LaTeX to SVG for DankMaterialShell

English | [简体中文](README.zh-CN.md)

A Dank Bar plugin that converts LaTeX mathematics to portable SVG entirely on your machine. Type a formula, inspect a sharp preview, save the vector file, or copy the generated SVG as an image.

![LaTeX to SVG workbench with a sharp formula preview](assets/screenshot.png)

## Features

- Multiline LaTeX input with `amsmath`, `amssymb`, and `mathtools`
- A high-resolution preview rasterized at 4× logical width for HiDPI clarity
- Dank Bar support on the top, bottom, left, or right edge
- Configurable Bar appearance: text only, icon only, or text and icon
- Automatic Chinese or English UI based on the DMS interface language
- Default output directory at `~/Pictures/latex2svg`
- Independent automatic-save and automatic-copy switches, both enabled by default
- Clipboard output as an SVG image with MIME type `image/svg+xml`, not source-code text
- Manual save and image-copy actions at any time after generation
- Collision-safe filenames: a sequence number is appended and existing files are never overwritten
- Glyphs converted to SVG paths, so the result does not require TeX fonts
- Optional CSS `currentColor` output

> [!IMPORTANT]
> Since 2.0.0, this plugin provides a Dank Bar widget only. The former desktop widget has been removed. Version 2.1.0 is an incremental feature release that improves preview quality, image copying, and localization.

## Requirements

The following commands must be available:

```bash
command -v git python3 latex dvisvgm dms
```

On Fedora, `latex` and `dvisvgm` are normally supplied by TeX Live packages. The conversion is offline, and `latex` always runs with `-no-shell-escape`.

## Installation

### From the DMS plugin marketplace

Open DMS Settings (`Mod` + `,`) → Plugins → **Browse**, search for **LaTeX to SVG**, and install it. You can also install it by plugin ID from the command line:

```bash
dms plugins install latex2svg
```

The plugin is listed in the official [DMS Plugin Registry](https://plugins.danklinux.com/) following the merge of [PR #707](https://github.com/AvengeMedia/dms-plugin-registry/pull/707).

After installation, open Settings → Dank Bar → Widgets, choose the target Bar and section, select **Add Widget**, and add `latex2svg`.

### From GitHub manually

```bash
mkdir -p ~/.config/DankMaterialShell/plugins
git clone https://github.com/KinnariyaMamaTanha/latex2svg.git \
  ~/.config/DankMaterialShell/plugins/latex2svg
```

Open DMS Settings → Plugins, scan for plugins, and enable **LaTeX to SVG**. Then open Settings → Dank Bar → Widgets, choose the target Bar and section, select **Add Widget**, and add `latex2svg`.

### Local development

```bash
ln -s /path/to/latex2svg ~/.config/DankMaterialShell/plugins/latex2svg
dms ipc call plugin-scan scan
dms ipc call plugins enable latex2svg
```

Use Settings → Dank Bar → Widgets → **Add Widget** to place the development build on a Bar.

## Configuration

Expand **LaTeX to SVG** on the Plugins page in DMS Settings.

| Setting | Default | Behaviour |
| --- | --- | --- |
| Dank Bar display | Text and icon | Can be changed to text only or icon only |
| Default save location | `~/Pictures/latex2svg` | Accepts absolute paths, `~/`, and `$HOME` |
| Save automatically after generation | On | When off, use **Save SVG** after previewing |
| Copy image automatically after generation | On | Publishes the generated vector image as `image/svg+xml` |
| Use `currentColor` | Off | Allows a website theme to control the formula colour |

### Interface language

The settings page and workbench follow the DMS interface locale. A locale beginning with `zh` selects Simplified Chinese; every other locale selects English. When DMS has no explicit interface locale, the plugin falls back to the system Qt locale. No duplicate bilingual labels are shown.

## Usage

A plain formula does not need a surrounding math environment:

```latex
\int_{-\infty}^{\infty} e^{-x^2}\,dx = \sqrt{\pi}
```

Existing environments also work:

```latex
\begin{aligned}
f(x) &= x^2 + 2x + 1 \\
     &= (x + 1)^2
\end{aligned}
```

Press `Ctrl+Enter` or select **Generate SVG**. A complete `\documentclass ... \begin{document}` document is compiled unchanged; otherwise the plugin supplies a safe mathematics document wrapper.

### Save and copy behaviour

- With automatic save enabled, the SVG is written to the configured directory during generation.
- With automatic save disabled, a private runtime cache retains the most recent previews and **Save SVG** remains available. Manual saving uses the configured directory and the same collision-safe filename rules.
- With automatic copy enabled, the same generation operation publishes `image/svg+xml` to the clipboard.
- **Copy SVG image** repeats the image-copy operation manually.

The clipboard intentionally does not contain plain SVG source text or a file path. Applications that support SVG clipboard images retain the vector representation. If a target application does not accept `image/svg+xml`, save the file and import it instead.

## Preview quality

Qt rasterizes scalable image sources before displaying them. The plugin requests a preview four times wider than its logical on-screen size and downsamples it smoothly, preventing the small intrinsic SVG dimensions from being enlarged into a blurry preview. This affects only the on-screen preview; saved and copied SVGs remain vector images.

## Verification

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

Run these commands from the repository root. The shown `qmlformat` and schema paths match Fedora and a standard DMS installation; adapt them to the Qt and DMS data paths on another distribution. The schema command additionally needs the Python `jsonschema` module. `qmllint` reports false positives for the runtime-provided `qs.*` imports, so the project gates changes with Qt parsing, the official DMS manifest schema, converter integration tests, clipboard MIME checks, and an actual DMS load.

## Security and privacy

- Formula conversion is local and does not upload input.
- LaTeX shell escape is disabled.
- Process invocations use argument arrays rather than interpolated shell commands.
- Unsaved previews use a private runtime directory with restrictive permissions.
- UI messages abbreviate the home directory as `~`.
- Documentation, tests, screenshots, and reachable Git history are checked for personal home-directory paths.

## Versioning

The project follows [Semantic Versioning](https://semver.org/). Compatible feature additions increment the minor version, while fixes increment the patch version; major versions are reserved for deliberate compatibility breaks.
