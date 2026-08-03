from __future__ import annotations

import json
import re
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class RepositoryContractTests(unittest.TestCase):
    def setUp(self) -> None:
        self.manifest = json.loads((ROOT / "plugin.json").read_text(encoding="utf-8"))

    def test_manifest_exposes_only_the_dank_bar_widget(self) -> None:
        self.assertEqual(self.manifest["type"], "widget")
        self.assertEqual(self.manifest["component"], "./LatexBarWidget.qml")
        self.assertNotIn("components", self.manifest)
        self.assertNotIn("desktop-widget", self.manifest["capabilities"])
        self.assertFalse((ROOT / "LatexDesktopWidget.qml").exists())

    def test_version_two_defaults_and_settings_are_present(self) -> None:
        self.assertEqual(self.manifest["version"], "2.0.0")
        settings = (ROOT / "LatexSettings.qml").read_text(encoding="utf-8")
        workbench = (ROOT / "LatexWorkbench.qml").read_text(encoding="utf-8")
        self.assertIn('defaultValue: "~/Pictures/latex2svg"', settings)
        self.assertIn('property string defaultOutputDirectory: "~/Pictures/latex2svg"', workbench)
        self.assertIn('settingKey: "barDisplayMode"', settings)
        self.assertIn('settingKey: "autoSave"', settings)
        self.assertIn('settingKey: "autoCopy"', settings)
        self.assertRegex(settings, r'settingKey: "autoSave"[\s\S]{0,300}defaultValue: true')
        self.assertRegex(settings, r'settingKey: "autoCopy"[\s\S]{0,300}defaultValue: true')

    def test_source_files_do_not_contain_personal_home_paths(self) -> None:
        private_path_patterns = [
            re.compile("/" + r"home/[^/\s]+/"),
            re.compile("/" + r"Users/[^/\s]+/"),
            re.compile(r"[A-Za-z]:\\" + r"Users\\[^\\\s]+\\"),
        ]
        checked_suffixes = {".json", ".md", ".py", ".qml", ".yaml", ".yml"}

        for path in ROOT.rglob("*"):
            if not path.is_file() or ".git" in path.parts or path.suffix not in checked_suffixes:
                continue
            content = path.read_text(encoding="utf-8")
            for pattern in private_path_patterns:
                self.assertIsNone(pattern.search(content), f"private path found in {path.relative_to(ROOT)}")


if __name__ == "__main__":
    unittest.main()
