from __future__ import annotations

import json
import re
import struct
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class RepositoryContractTests(unittest.TestCase):
    def setUp(self) -> None:
        self.manifest = json.loads((ROOT / "plugin.json").read_text(encoding="utf-8"))

    def test_manifest_exposes_only_the_dank_bar_widget(self) -> None:
        self.assertEqual(self.manifest["type"], "widget")
        self.assertEqual(self.manifest["component"], "./LatexBarWidget.qml")
        self.assertEqual(self.manifest["capabilities"], ["dankbar-widget"])
        self.assertNotIn("components", self.manifest)
        self.assertFalse((ROOT / "LatexDesktopWidget.qml").exists())

    def test_version_two_one_two_defaults_and_settings_are_present(self) -> None:
        self.assertEqual(self.manifest["version"], "2.1.2")
        settings = (ROOT / "LatexSettings.qml").read_text(encoding="utf-8")
        workbench = (ROOT / "LatexWorkbench.qml").read_text(encoding="utf-8")
        translations = (ROOT / "LatexI18n.js").read_text(encoding="utf-8")
        self.assertIn('defaultValue: "~/Pictures/latex2svg"', settings)
        self.assertIn('property string defaultOutputDirectory: "~/Pictures/latex2svg"', workbench)
        self.assertIn('settingKey: "barDisplayMode"', settings)
        self.assertIn('settingKey: "autoSave"', settings)
        self.assertIn('settingKey: "autoCopy"', settings)
        self.assertRegex(settings, r'settingKey: "autoSave"[\s\S]{0,300}defaultValue: true')
        self.assertRegex(settings, r'settingKey: "autoCopy"[\s\S]{0,300}defaultValue: true')
        self.assertIn("SessionData.locale", settings)
        self.assertIn('autoCopyLabel: "Copy image automatically after generation"', translations)
        self.assertIn('autoCopyLabel: "生成后自动复制图像"', translations)
        self.assertIn('autoCopyDescription: "Copies the generated SVG as an image (image/svg+xml)."', translations)
        self.assertIn('autoCopyDescription: "将生成的 SVG 作为图像（image/svg+xml）复制。"', translations)
        self.assertNotIn("safetyNote", translations)
        self.assertNotIn('root.tr("safetyNote")', settings)
        self.assertIn("property real previewRenderScale: 4.0", workbench)
        self.assertIn("sourceSize.width", workbench)
        self.assertIn("mipmap: false", workbench)

    def test_readme_is_available_in_english_and_chinese(self) -> None:
        english = (ROOT / "README.md").read_text(encoding="utf-8")
        chinese_path = ROOT / "README.zh-CN.md"
        self.assertTrue(chinese_path.is_file())
        chinese = chinese_path.read_text(encoding="utf-8")
        self.assertIn("README.zh-CN.md", english)
        self.assertIn("README.md", chinese)
        self.assertIn("image/svg+xml", english)
        self.assertIn("image/svg+xml", chinese)

    def test_readme_screenshot_is_high_resolution(self) -> None:
        screenshot = (ROOT / "assets" / "screenshot.png").read_bytes()
        self.assertEqual(screenshot[:8], b"\x89PNG\r\n\x1a\n")
        width, height = struct.unpack(">II", screenshot[16:24])
        self.assertGreaterEqual(width, 1800)
        self.assertGreaterEqual(height, 2000)

    def test_source_files_do_not_contain_personal_home_paths(self) -> None:
        private_path_patterns = [
            re.compile("/" + r"home/[^/\s]+/"),
            re.compile("/" + r"Users/[^/\s]+/"),
            re.compile(r"[A-Za-z]:\\" + r"Users\\[^\\\s]+\\"),
        ]
        checked_suffixes = {".js", ".json", ".md", ".py", ".qml", ".yaml", ".yml"}

        for path in ROOT.rglob("*"):
            if not path.is_file() or ".git" in path.parts or path.suffix not in checked_suffixes:
                continue
            content = path.read_text(encoding="utf-8")
            for pattern in private_path_patterns:
                self.assertIsNone(pattern.search(content), f"private path found in {path.relative_to(ROOT)}")


if __name__ == "__main__":
    unittest.main()
