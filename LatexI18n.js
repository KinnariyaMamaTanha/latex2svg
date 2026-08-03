.pragma library

const STRINGS = {
    en: {
        settingsIntro: "Configure the Dank Bar appearance and what happens to each formula after it is generated.",
        barDisplayLabel: "Dank Bar display",
        barDisplayDescription: "Show the label, the function icon, or both on the Bar.",
        barBoth: "Text and icon",
        barText: "Text only",
        barIcon: "Icon only",
        outputDirectoryLabel: "Default save location",
        outputDirectoryDescription: "Supports absolute paths, paths beginning with ~/, and $HOME. Missing directories are created automatically.",
        autoSaveLabel: "Save automatically after generation",
        autoSaveDescription: "When disabled, the SVG is still generated and previewed and can be saved manually from the workbench.",
        autoCopyLabel: "Copy image automatically after generation",
        autoCopyDescription: "Copies the generated SVG as an image (image/svg+xml), not as source code or a file path.",
        currentColorLabel: "Use currentColor",
        currentColorDescription: "Replace pure black in the SVG with CSS currentColor so websites can control the formula color.",
        safetyNote: "Conversion runs locally. latex is invoked with -no-shell-escape. Disabling automatic saving does not affect preview or manual image copy. Glyphs are converted to paths, so the SVG does not require TeX fonts on the viewing device.",
        popoutDetails: "Enter a formula, preview it, then save or copy the SVG image",
        statusIdle: "Ready for input",
        inputRequired: "Enter LaTeX source first",
        inputEmptyDetails: "The input cannot be empty.",
        statusGenerating: "Typesetting and generating SVG…",
        invalidConvertResponse: "The converter returned an invalid response",
        dependenciesHint: "Make sure python3, latex, and dvisvgm are available.",
        conversionFailed: "LaTeX conversion failed",
        syntaxHint: "Check the formula syntax and required packages.",
        savedCopyFailed: "SVG saved, but automatic image copy failed",
        generatedCopyFailed: "SVG generated, but automatic image copy failed",
        generatedSavedCopied: "SVG generated, saved, and copied as an image",
        savedFile: "Saved %1",
        generatedCopied: "SVG generated and copied as an image",
        generatedUnsaved: "SVG generated (not saved)",
        statusSaving: "Saving SVG…",
        invalidSaveResponse: "The save process returned an invalid response",
        saveFailed: "Failed to save SVG",
        savedImageCopied: "SVG saved; image is on the clipboard",
        toastSaved: "SVG saved",
        copyFailed: "Image copy failed",
        imageCopied: "SVG image copied",
        imageCopiedToast: "SVG image copied to the clipboard",
        subtitle: "Offline typesetting · glyphs converted to paths",
        sourceLabel: "LATEX SOURCE",
        charsShortcut: "%1 chars  ·  Ctrl+Enter",
        sourcePlaceholder: "For example: \\frac{a}{b} or \\begin{aligned} … \\end{aligned}",
        outputLocation: "Save location",
        filenameOptional: "Filename (optional)",
        autoFilename: "Generated automatically",
        converting: "Converting",
        generateSvg: "Generate SVG",
        saving: "Saving",
        saved: "Saved",
        saveSvg: "Save SVG",
        copying: "Copying",
        copySvgImage: "Copy SVG image",
        previewPlaceholder: "The formula preview will appear here",
        missingDepsTitle: "LaTeX to SVG is missing dependencies",
        missingDepsDetails: "Install %1 first. The plugin needs LaTeX to produce DVI and dvisvgm to convert it to SVG."
    },
    zh: {
        settingsIntro: "配置 Dank Bar 的外观，以及每次生成公式后的保存与剪贴板行为。",
        barDisplayLabel: "Dank Bar 显示",
        barDisplayDescription: "选择在 Bar 上显示文字、函数图标，或同时显示两者。",
        barBoth: "文字与图标",
        barText: "仅显示文字",
        barIcon: "仅显示图标",
        outputDirectoryLabel: "默认保存位置",
        outputDirectoryDescription: "支持绝对路径、~/ 开头的路径和 $HOME。目录不存在时会自动创建。",
        autoSaveLabel: "生成后自动保存",
        autoSaveDescription: "关闭后仍会生成并预览 SVG，可在工作台中手动保存。",
        autoCopyLabel: "生成后自动复制图像",
        autoCopyDescription: "将生成的 SVG 作为图像（image/svg+xml）复制，而不是复制源码或文件路径。",
        currentColorLabel: "使用 currentColor",
        currentColorDescription: "把 SVG 中的纯黑色替换为 CSS currentColor，便于网页主题控制公式颜色。",
        safetyNote: "转换在本机离线完成。latex 会以 -no-shell-escape 运行；关闭自动保存不会影响预览或手动复制图像。SVG 字形会转换为路径，不依赖查看设备上的 TeX 字体。",
        popoutDetails: "输入公式，预览后保存或复制 SVG 图像",
        statusIdle: "等待输入",
        inputRequired: "请先输入 LaTeX 源码",
        inputEmptyDetails: "输入不能为空。",
        statusGenerating: "正在排版并生成 SVG…",
        invalidConvertResponse: "转换进程没有返回有效结果",
        dependenciesHint: "请确认 python3、latex 与 dvisvgm 可用。",
        conversionFailed: "LaTeX 转换失败",
        syntaxHint: "请检查公式语法与所用宏包。",
        savedCopyFailed: "SVG 已保存，但自动复制图像失败",
        generatedCopyFailed: "SVG 已生成，但自动复制图像失败",
        generatedSavedCopied: "SVG 已生成、保存并复制为图像",
        savedFile: "已保存 %1",
        generatedCopied: "SVG 已生成并复制为图像",
        generatedUnsaved: "SVG 已生成（尚未保存）",
        statusSaving: "正在保存 SVG…",
        invalidSaveResponse: "保存进程没有返回有效结果",
        saveFailed: "保存 SVG 失败",
        savedImageCopied: "SVG 已保存，图像已复制",
        toastSaved: "SVG 已保存",
        copyFailed: "复制图像失败",
        imageCopied: "SVG 图像已复制",
        imageCopiedToast: "SVG 图像已复制到剪贴板",
        subtitle: "离线排版 · 字形转路径",
        sourceLabel: "LATEX 源码",
        charsShortcut: "%1 字符  ·  Ctrl+Enter",
        sourcePlaceholder: "例如：\\frac{a}{b} 或 \\begin{aligned} … \\end{aligned}",
        outputLocation: "保存位置",
        filenameOptional: "文件名（可选）",
        autoFilename: "自动生成",
        converting: "转换中",
        generateSvg: "生成 SVG",
        saving: "保存中",
        saved: "已保存",
        saveSvg: "保存 SVG",
        copying: "复制中",
        copySvgImage: "复制 SVG 图像",
        previewPlaceholder: "公式预览会出现在这里",
        missingDepsTitle: "LaTeX to SVG 缺少依赖",
        missingDepsDetails: "请先安装：%1。插件需要 LaTeX 生成 DVI，并由 dvisvgm 转换为 SVG。"
    }
};

const BACKEND_MESSAGES = {
    "文件名无效": "Invalid filename",
    "缺少转换依赖": "Missing conversion dependency",
    "转换超时": "Conversion timed out",
    "无法保存 SVG": "Unable to save SVG",
    "无法生成唯一文件名": "Unable to create a unique filename",
    "无法创建保存目录": "Unable to create the output directory",
    "保存位置不是目录": "The save location is not a directory",
    "无法缓存 SVG 预览": "Unable to cache the SVG preview",
    "SVG 文件过大": "The SVG is too large",
    "找不到 dms 剪贴板命令": "The dms clipboard command was not found",
    "复制超时": "Image copy timed out",
    "复制 SVG 图像失败": "Failed to copy the SVG image",
    "LaTeX 源码为空": "The LaTeX source is empty",
    "LaTeX 排版失败": "LaTeX typesetting failed",
    "dvisvgm 转换失败": "dvisvgm conversion failed",
    "生成结果不是有效 SVG": "The generated output is not valid SVG",
    "找不到待保存的 SVG": "The SVG to save was not found",
    "缓存内容不是有效 SVG": "The cached content is not valid SVG",
    "找不到 SVG 文件": "The SVG file was not found",
    "文件不是有效 SVG": "The file is not valid SVG",
    "文件操作失败": "File operation failed"
};

function resolveLanguage(overrideLocale, configuredLocale, systemLocale) {
    const locale = String(overrideLocale || configuredLocale || systemLocale || "en").toLowerCase();
    return locale.indexOf("zh") === 0 ? "zh" : "en";
}

function tr(language, key, values) {
    const table = STRINGS[language] || STRINGS.en;
    let value = table[key] || STRINGS.en[key] || key;
    const replacements = values || [];
    for (let index = 0; index < replacements.length; index++)
        value = value.replace("%" + (index + 1), String(replacements[index]));
    return value;
}

function backendMessage(language, message) {
    if (language === "zh" || !message)
        return message;
    return BACKEND_MESSAGES[message] || message;
}
