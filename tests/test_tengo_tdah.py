"""Checks for the Spanish tengo-tdah skill added by this fork."""

import importlib.util
import json
import re
import unittest
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SKILL = ROOT / "skills" / "tengo-tdah" / "SKILL.md"
ZIP = ROOT / "dist" / "tengo-tdah.zip"
CASES = ROOT / "evals" / "casos-es.jsonl"


def body(text):
    """SKILL.md without its YAML frontmatter."""
    match = re.match(r"^---\s*\n.*?\n---\s*\n", text, re.S)
    return text[match.end():] if match else text


class TengoTdahTest(unittest.TestCase):
    def test_spanish_cases_are_valid(self):
        spec = importlib.util.spec_from_file_location("run_evals", ROOT / "scripts" / "run_evals.py")
        run_evals = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(run_evals)
        cases = [json.loads(line) for line in CASES.read_text(encoding="utf-8").splitlines() if line.strip()]
        self.assertGreaterEqual(len(cases), 5)
        self.assertEqual([], run_evals.validate_cases(cases))
        for case in cases:
            self.assertTrue(case["id"].startswith("es-"), case["id"])

    def test_zip_matches_skill_source(self):
        # dist/tengo-tdah.zip is built by scripts/build_tengo_tdah_zip.sh. Only
        # the frontmatter may differ; a stale zip ships old rules to Claude.
        with zipfile.ZipFile(ZIP) as archive:
            self.assertEqual(["tengo-tdah/", "tengo-tdah/SKILL.md"], sorted(archive.namelist()))
            packaged = archive.read("tengo-tdah/SKILL.md").decode("utf-8")
        self.assertEqual(body(SKILL.read_text(encoding="utf-8")), body(packaged))
        self.assertNotIn("disable-model-invocation", packaged)

    def test_skill_has_twelve_rules_and_seven_exceptions(self):
        text = SKILL.read_text(encoding="utf-8")
        rules = re.findall(r"^### (\d+)\. ", text, re.M)
        self.assertEqual([str(n) for n in range(1, 13)], rules)
        exceptions = text.split("## Cuándo se rompen las reglas", 1)[1].split("\n## ", 1)[0]
        self.assertEqual(7, len(re.findall(r"^\d+\. ", exceptions, re.M)))

    def test_skill_has_no_invisible_characters(self):
        text = SKILL.read_text(encoding="utf-8")
        for char in "\u200b\u200c\u200d\u2060\ufeff":
            self.assertNotIn(char, text)


if __name__ == "__main__":
    unittest.main()
