#!/usr/bin/env python3
"""Safe local LaTeX fragment to SVG conversion for the DMS plugin."""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime
from pathlib import Path
from typing import NoReturn


DEFAULT_OUTPUT_DIRECTORY = "~/Pictures/latex2svg"
DEFAULT_TIMEOUT_SECONDS = 30
MAX_CLIPBOARD_BYTES = 10 * 1024 * 1024
CLIPBOARD_MIME_TYPE = "image/svg+xml"


class ConversionError(RuntimeError):
    """A user-facing conversion failure."""

    def __init__(self, message: str, details: str = "") -> None:
        super().__init__(message)
        self.message = message
        self.details = details


def emit(payload: dict[str, object], exit_code: int = 0) -> NoReturn:
    print(json.dumps(payload, ensure_ascii=False))
    raise SystemExit(exit_code)


def expand_output_directory(raw_path: str, home: Path | None = None) -> Path:
    value = raw_path.strip() or DEFAULT_OUTPUT_DIRECTORY
    if home is not None:
        if value == "~":
            value = str(home)
        elif value.startswith("~/"):
            value = str(home / value[2:])
        value = value.replace("$HOME", str(home))
    else:
        value = os.path.expandvars(os.path.expanduser(value))

    directory = Path(value)
    if not directory.is_absolute():
        directory = (home or Path.home()) / directory
    return directory.resolve(strict=False)


def normalise_filename(raw_name: str, now: datetime | None = None) -> str:
    value = raw_name.strip()
    if "\x00" in value:
        raise ConversionError("文件名无效", "文件名不能包含空字符。")
    if not value:
        timestamp = (now or datetime.now()).strftime("%Y%m%d-%H%M%S")
        return f"formula-{timestamp}.svg"

    value = Path(value).name
    if value in {"", ".", ".."}:
        raise ConversionError("文件名无效", "请输入普通文件名，而不是目录。")
    if not value.lower().endswith(".svg"):
        value += ".svg"

    encoded = value.encode("utf-8")
    if len(encoded) > 240:
        raise ConversionError("文件名过长", "UTF-8 编码后的文件名不能超过 240 字节。")
    return value


def source_is_complete_document(source: str) -> bool:
    return bool(re.search(r"\\documentclass(?:\[[^]]*\])?\{", source))


def source_has_math_wrapper(source: str) -> bool:
    stripped = source.lstrip()
    if stripped.startswith(("$", r"\(", r"\[")):
        return True
    return bool(
        re.match(
            r"\\begin\{(?:equation\*?|align\*?|alignat\*?|gather\*?|multline\*?|displaymath|math)\}",
            stripped,
        )
    )


def build_document(source: str) -> str:
    if source_is_complete_document(source):
        return source

    body = source if source_has_math_wrapper(source) else "\\[\\displaystyle\n" + source + "\n\\]"
    return "\n".join(
        [
            r"\documentclass[12pt]{article}",
            r"\usepackage[utf8]{inputenc}",
            r"\usepackage[T1]{fontenc}",
            r"\usepackage{amsmath,amssymb,mathtools}",
            r"\usepackage{xcolor}",
            r"\pagestyle{empty}",
            r"\setlength{\parindent}{0pt}",
            r"\begin{document}",
            body,
            r"\end{document}",
            "",
        ]
    )


def concise_log(output: str, limit: int = 28) -> str:
    lines = [line.rstrip() for line in output.splitlines() if line.strip()]
    if not lines:
        return "进程没有提供错误日志。"
    return "\n".join(lines[-limit:])


def run_command(command: list[str], cwd: Path, timeout: int) -> subprocess.CompletedProcess[str]:
    try:
        return subprocess.run(
            command,
            cwd=cwd,
            env={**os.environ, "TEXMFOUTPUT": str(cwd)},
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
            check=False,
        )
    except FileNotFoundError as error:
        raise ConversionError("缺少转换依赖", f"找不到命令：{command[0]}") from error
    except subprocess.TimeoutExpired as error:
        raise ConversionError("转换超时", f"{command[0]} 在 {timeout} 秒内没有完成，进程已终止。") from error


def write_unique(source: Path, output_directory: Path, filename: str) -> Path:
    stem = Path(filename).stem
    suffix = Path(filename).suffix or ".svg"
    for index in range(1, 10_000):
        candidate_name = filename if index == 1 else f"{stem}-{index}{suffix}"
        candidate = output_directory / candidate_name
        try:
            with source.open("rb") as source_handle, candidate.open("xb") as output_handle:
                shutil.copyfileobj(source_handle, output_handle)
            return candidate
        except FileExistsError:
            continue
        except OSError as error:
            if candidate.exists() and candidate.stat().st_size == 0:
                candidate.unlink(missing_ok=True)
            raise ConversionError("无法保存 SVG", str(error)) from error
    raise ConversionError("无法生成唯一文件名", "目标目录中同名前缀的文件过多。")


def prepare_output_directory(raw_path: str) -> Path:
    output_directory = expand_output_directory(raw_path)
    try:
        output_directory.mkdir(parents=True, exist_ok=True)
    except OSError as error:
        raise ConversionError("无法创建保存目录", str(error)) from error
    if not output_directory.is_dir():
        raise ConversionError("保存位置不是目录", str(output_directory))
    return output_directory


def cache_svg(source: Path) -> Path:
    runtime_root = Path(os.environ.get("XDG_RUNTIME_DIR", tempfile.gettempdir()))
    cache_directory = runtime_root / f"dms-latex2svg-{os.getuid()}"
    cached_path: Path | None = None
    try:
        cache_directory.mkdir(mode=0o700, parents=True, exist_ok=True)
        if cache_directory.is_symlink() or not cache_directory.is_dir():
            raise OSError(f"unsafe preview cache path: {cache_directory}")
        if cache_directory.stat().st_uid != os.getuid():
            raise OSError(f"preview cache is not owned by the current user: {cache_directory}")
        cache_directory.chmod(0o700)
        descriptor, raw_path = tempfile.mkstemp(
            prefix="preview-",
            suffix=".svg",
            dir=cache_directory,
        )
        cached_path = Path(raw_path)
        with os.fdopen(descriptor, "wb") as output_handle, source.open("rb") as source_handle:
            shutil.copyfileobj(source_handle, output_handle)
        cached_path.chmod(0o600)
    except OSError as error:
        if cached_path:
            cached_path.unlink(missing_ok=True)
        raise ConversionError("无法缓存 SVG 预览", str(error)) from error

    try:
        previews = sorted(
            cache_directory.glob("preview-*.svg"),
            key=lambda path: path.stat().st_mtime,
            reverse=True,
        )
        for stale_path in previews[20:]:
            stale_path.unlink(missing_ok=True)
    except OSError:
        pass
    return cached_path


def copy_svg_image(svg: str, timeout: int = 10) -> dict[str, object]:
    encoded_size = len(svg.encode("utf-8"))
    if encoded_size > MAX_CLIPBOARD_BYTES:
        raise ConversionError("SVG 文件过大", "为避免占用过多内存，剪贴板图像上限为 10 MiB。")
    try:
        result = subprocess.run(
            ["dms", "clipboard", "copy", "--type", CLIPBOARD_MIME_TYPE],
            input=svg,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
            check=False,
        )
    except FileNotFoundError as error:
        raise ConversionError("找不到 dms 剪贴板命令", "请确认 DankMaterialShell 已正确安装。") from error
    except subprocess.TimeoutExpired as error:
        raise ConversionError("复制超时", "dms clipboard copy 没有及时发布 SVG 图像。") from error
    if result.returncode != 0:
        raise ConversionError("复制 SVG 图像失败", concise_log(result.stdout))
    return {"ok": True, "bytes": encoded_size, "mime": CLIPBOARD_MIME_TYPE}


def convert(
    source: str,
    output_directory_raw: str,
    filename_raw: str,
    current_color: bool = False,
    auto_save: bool = True,
    auto_copy: bool = False,
    timeout: int = DEFAULT_TIMEOUT_SECONDS,
) -> dict[str, object]:
    if not source.strip():
        raise ConversionError("LaTeX 源码为空", "请输入一个公式或完整 LaTeX 文档。")

    filename = normalise_filename(filename_raw)
    output_directory = prepare_output_directory(output_directory_raw) if auto_save else None

    with tempfile.TemporaryDirectory(prefix="dms-latex2svg-") as temporary:
        workspace = Path(temporary)
        tex_path = workspace / "formula.tex"
        dvi_path = workspace / "formula.dvi"
        svg_path = workspace / "formula.svg"
        tex_path.write_text(build_document(source), encoding="utf-8")

        latex_command = [
            "latex",
            "-no-shell-escape",
            "-interaction=nonstopmode",
            "-halt-on-error",
            "-file-line-error",
            f"-output-directory={workspace}",
            str(tex_path),
        ]
        latex_result = run_command(latex_command, workspace, timeout)
        if latex_result.returncode != 0 or not dvi_path.is_file():
            raise ConversionError("LaTeX 排版失败", concise_log(latex_result.stdout))

        dvisvgm_command = [
            "dvisvgm",
            "--no-fonts",
            "--exact-bbox",
            "--bbox=min",
            "--optimize=all",
            "--verbosity=2",
            f"--output={svg_path}",
        ]
        if current_color:
            dvisvgm_command.append("--currentcolor")
        dvisvgm_command.append(str(dvi_path))

        dvisvgm_result = run_command(dvisvgm_command, workspace, timeout)
        if dvisvgm_result.returncode != 0 or not svg_path.is_file():
            raise ConversionError("dvisvgm 转换失败", concise_log(dvisvgm_result.stdout))

        svg = svg_path.read_text(encoding="utf-8")
        if "<svg" not in svg:
            raise ConversionError("生成结果不是有效 SVG", concise_log(dvisvgm_result.stdout))

        saved_path = write_unique(svg_path, output_directory, filename) if output_directory else None
        preview_path = saved_path or cache_svg(svg_path)
        copied = False
        copy_mime = ""
        copy_error: dict[str, str] | None = None
        if auto_copy:
            try:
                copy_result = copy_svg_image(svg)
                copied = True
                copy_mime = str(copy_result["mime"])
            except ConversionError as error:
                copy_error = {"message": error.message, "details": error.details}

        return {
            "ok": True,
            "path": str(saved_path) if saved_path else "",
            "url": preview_path.as_uri(),
            "copy_path": str(preview_path),
            "filename": saved_path.name if saved_path else filename,
            "saved": saved_path is not None,
            "copied": copied,
            "copy_mime": copy_mime,
            "copy_error": copy_error,
            "svg": svg,
        }


def save_svg(path_raw: str, output_directory_raw: str, filename_raw: str) -> dict[str, object]:
    source_path = Path(os.path.expandvars(os.path.expanduser(path_raw))).resolve(strict=False)
    if not source_path.is_file():
        raise ConversionError("找不到待保存的 SVG", str(source_path))

    svg = source_path.read_text(encoding="utf-8")
    if "<svg" not in svg:
        raise ConversionError("缓存内容不是有效 SVG", str(source_path))

    output_directory = prepare_output_directory(output_directory_raw)
    filename = normalise_filename(filename_raw)
    saved_path = write_unique(source_path, output_directory, filename)
    return {
        "ok": True,
        "path": str(saved_path),
        "url": saved_path.as_uri(),
        "filename": saved_path.name,
        "saved": True,
    }


def copy_svg(path_raw: str, timeout: int = 10) -> dict[str, object]:
    path = Path(os.path.expandvars(os.path.expanduser(path_raw))).resolve(strict=False)
    if not path.is_file():
        raise ConversionError("找不到 SVG 文件", str(path))
    if path.stat().st_size > MAX_CLIPBOARD_BYTES:
        raise ConversionError("SVG 文件过大", "为避免占用过多内存，剪贴板图像上限为 10 MiB。")

    svg = path.read_text(encoding="utf-8")
    if "<svg" not in svg:
        raise ConversionError("文件不是有效 SVG", str(path))
    result = copy_svg_image(svg, timeout)
    return {**result, "path": str(path)}


def parse_args(argv: list[str]) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)

    convert_parser = subparsers.add_parser("convert", help="Convert LaTeX source to SVG")
    convert_parser.add_argument("--source", required=True)
    convert_parser.add_argument("--output-dir", default=DEFAULT_OUTPUT_DIRECTORY)
    convert_parser.add_argument("--filename", default="")
    convert_parser.add_argument("--current-color", action="store_true")
    convert_parser.add_argument("--no-save", action="store_false", dest="auto_save")
    convert_parser.add_argument("--copy", action="store_true", dest="auto_copy")

    save_parser = subparsers.add_parser("save", help="Save a previously generated SVG")
    save_parser.add_argument("--path", required=True)
    save_parser.add_argument("--output-dir", default=DEFAULT_OUTPUT_DIRECTORY)
    save_parser.add_argument("--filename", default="")

    copy_parser = subparsers.add_parser("copy", help="Copy a saved SVG file as an image")
    copy_parser.add_argument("--path", required=True)
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> NoReturn:
    args = parse_args(argv if argv is not None else sys.argv[1:])
    try:
        if args.command == "convert":
            emit(
                convert(
                    args.source,
                    args.output_dir,
                    args.filename,
                    args.current_color,
                    args.auto_save,
                    args.auto_copy,
                )
            )
        if args.command == "save":
            emit(save_svg(args.path, args.output_dir, args.filename))
        emit(copy_svg(args.path))
    except ConversionError as error:
        emit({"ok": False, "error": error.message, "details": error.details}, 1)
    except (OSError, UnicodeError) as error:
        emit({"ok": False, "error": "文件操作失败", "details": str(error)}, 1)


if __name__ == "__main__":
    main()
