from __future__ import annotations

import importlib.util
import shutil
import tempfile
import unittest
import xml.etree.ElementTree as ET
from datetime import datetime
from pathlib import Path
from unittest.mock import patch


ROOT = Path(__file__).resolve().parents[1]
MODULE_PATH = ROOT / "scripts" / "convert.py"
SPEC = importlib.util.spec_from_file_location("latex2svg_converter", MODULE_PATH)
assert SPEC is not None and SPEC.loader is not None
converter = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(converter)


class ConverterUnitTests(unittest.TestCase):
    def test_expands_tilde_against_supplied_home(self) -> None:
        home = Path("/tmp/example-home")
        self.assertEqual(
            converter.expand_output_directory("~/Pictures", home),
            home / "Pictures",
        )

    def test_relative_output_path_is_home_relative(self) -> None:
        home = Path("/tmp/example-home")
        self.assertEqual(
            converter.expand_output_directory("Pictures/formulas", home),
            home / "Pictures" / "formulas",
        )

    def test_filename_is_generated_and_svg_suffix_is_added(self) -> None:
        now = datetime(2026, 8, 3, 9, 8, 7)
        self.assertEqual(converter.normalise_filename("", now), "formula-20260803-090807.svg")
        self.assertEqual(converter.normalise_filename("gaussian"), "gaussian.svg")

    def test_path_segments_are_removed_from_filename(self) -> None:
        self.assertEqual(converter.normalise_filename("../../result.svg"), "result.svg")

    def test_raw_formula_is_wrapped_in_display_math(self) -> None:
        document = converter.build_document(r"x^2 + y^2 = z^2")
        self.assertIn(r"\[\displaystyle", document)
        self.assertIn(r"\usepackage{amsmath,amssymb,mathtools}", document)

    def test_existing_math_environment_is_not_double_wrapped(self) -> None:
        source = "\\begin{align*}\na &= b\\\\\nc &= d\n\\end{align*}"
        document = converter.build_document(source)
        self.assertEqual(document.count(r"\begin{align*}"), 1)
        self.assertNotIn(r"\[\displaystyle", document)

    def test_complete_document_is_preserved(self) -> None:
        source = r"\documentclass{article}\begin{document}x\end{document}"
        self.assertEqual(converter.build_document(source), source)

    def test_copy_svg_sends_the_full_source_to_dms(self) -> None:
        with tempfile.TemporaryDirectory(prefix="latex2svg-copy-test-") as temporary:
            svg_path = Path(temporary) / "formula.svg"
            svg = "<svg xmlns='http://www.w3.org/2000/svg'><path d='M0 0'/></svg>"
            svg_path.write_text(svg, encoding="utf-8")
            completed = converter.subprocess.CompletedProcess(
                ["dms", "clipboard", "copy"],
                0,
                stdout="",
            )

            with patch.object(converter.subprocess, "run", return_value=completed) as run:
                result = converter.copy_svg(str(svg_path))

            command = run.call_args.args[0]
            self.assertEqual(command, ["dms", "clipboard", "copy"])
            self.assertEqual(run.call_args.kwargs["input"], svg)
            self.assertEqual(result["bytes"], len(svg.encode("utf-8")))


@unittest.skipUnless(shutil.which("latex") and shutil.which("dvisvgm"), "TeX toolchain is unavailable")
class ConverterIntegrationTests(unittest.TestCase):
    def test_converts_formula_to_portable_svg_and_avoids_overwrite(self) -> None:
        with tempfile.TemporaryDirectory(prefix="latex2svg-test-") as temporary:
            output_directory = Path(temporary) / "formula previews #1"
            first = converter.convert(r"\frac{a}{b} = c", str(output_directory), "result.svg")
            second = converter.convert(r"E = mc^2", str(output_directory), "result.svg")

            first_path = Path(first["path"])
            second_path = Path(second["path"])
            self.assertEqual(first_path.name, "result.svg")
            self.assertEqual(second_path.name, "result-2.svg")
            self.assertTrue(first_path.is_file())
            self.assertTrue(second_path.is_file())
            self.assertEqual(first["url"], first_path.as_uri())
            self.assertIn("%20", first["url"])
            self.assertIn("%23", first["url"])
            ET.parse(first_path)
            svg = first_path.read_text(encoding="utf-8")
            self.assertIn("<path", svg)

    def test_current_color_is_written_to_svg(self) -> None:
        with tempfile.TemporaryDirectory(prefix="latex2svg-test-") as temporary:
            result = converter.convert(r"x^2 + y^2 = z^2", temporary, "current.svg", True)
            svg = Path(result["path"]).read_text(encoding="utf-8")
            self.assertIn("fill='currentColor'", svg)

    def test_invalid_latex_reports_compiler_error(self) -> None:
        with tempfile.TemporaryDirectory(prefix="latex2svg-test-") as temporary:
            with self.assertRaises(converter.ConversionError) as raised:
                converter.convert(r"\frac{missing", temporary, "broken.svg")
            self.assertEqual(raised.exception.message, "LaTeX 排版失败")

    def test_shell_escape_is_disabled(self) -> None:
        with tempfile.TemporaryDirectory(prefix="latex2svg-test-") as temporary:
            sentinel = Path(temporary) / "shell-escape-sentinel"
            source = "\n".join(
                [
                    r"\documentclass{article}",
                    r"\begin{document}",
                    rf"\immediate\write18{{touch {sentinel}}}",
                    r"$x$",
                    r"\end{document}",
                ]
            )
            converter.convert(source, temporary, "safe.svg")
            self.assertFalse(sentinel.exists())


if __name__ == "__main__":
    unittest.main()
