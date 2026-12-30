import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from check_knowledge import parse, validate, visible

DRAFT = (ROOT / "templates/knowledge.md").read_text(encoding="utf-8")
ACTIVE = (DRAFT.replace("status: draft", "status: reviewed")
          .replace("unverified", "documented").replace("in_force: false", "in_force: true"))
EXACT = (ACTIVE.replace("reviewed", "verified\nlast_verified: 2026-12-01\nmeasured_on: Core 12900")
         .replace("[source-code]", "[measured]").replace("documented", "bit_exact")
         .replace("harness: null", "harness: v5\n  reference: test.c\n  diff: 0\n  evidence: test.log"))


class KnowledgeTests(unittest.TestCase):
    def test_visibility(self):
        self.assertFalse(visible(parse(DRAFT)))
        for text in (ACTIVE, EXACT, DRAFT.replace("normal", "prohibited"),
                     DRAFT.replace("disputed: false", "disputed: true")):
            self.assertTrue(visible(parse(text)))

    def test_bad_metadata(self):
        for old, new in [
            ("diff: 0", "diff: 1"), ("diff: 0", "diff: false"),
            ("bit_exact", "tolerance_pass"), ("harness: v5", "harness: v6"),
            ("test.log", "null"), ("test.c", "null"), ("v4-unicorn", "any"),
            ("verified", "draft"), ("2026-12-01", "2026-02-31"),
            ("measured_on: Core 12900", "measured_on: Core 11350"),
            ("disputed: false", "disputed: true"), ("version: 1", "version: true"),
            ("schema: 1", "schema: 2"), ("title:", "title: hidden\ntitle:"),
            ("BP-MEM-001", "MEM-001"), ("cpu-68080", "unknown"),
            ("in_force: true", 'in_force: "false"'), ("tags:", "typo:"),
        ]:
            with self.subTest(old=old, new=new), self.assertRaises(ValueError):
                parse(EXACT.replace(old, new))

    def test_inactive(self):
        with self.assertRaises(ValueError):
            parse(DRAFT.replace("in_force: false", "in_force: true"))
        self.assertFalse(visible(parse(EXACT.replace("bit_exact", "tolerance_pass")
                                       .replace("in_force: true", "in_force: false"))))

    def test_history(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "bp-mem-001-v2.md").write_text(DRAFT.replace("version: 1", "version: 2"), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "missing version"):
                validate(root)
            (root / "bp-mem-001-v1.md").write_text(ACTIVE, encoding="utf-8")
            self.assertEqual(validate(root)["BP-MEM-001"]["version"], 1)
            warning = DRAFT.replace("version: 1", "version: 3").replace("normal", "prohibited")
            (root / "bp-mem-001-v3.md").write_text(warning, encoding="utf-8")
            self.assertEqual(validate(root)["BP-MEM-001"]["safety"], "prohibited")
            (root / "other").mkdir()
            (root / "other/bp-mem-001-v1.md").write_text(ACTIVE, encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "duplicate"):
                validate(root)

    def test_replacements(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            old = DRAFT.replace("draft", "deprecated").replace("superseded_by: null", "superseded_by: BP-MEM-002")
            (root / "bp-mem-001-v1.md").write_text(old, encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "missing successor"):
                validate(root)
            second = root / "bp-mem-002-v1.md"
            second.write_text(ACTIVE.replace("001", "002"), encoding="utf-8")
            self.assertEqual(len(validate(root)), 2)
            second.write_text(old.replace("001", "003").replace("002", "001").replace("003", "002"), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "cycle"):
                validate(root)


if __name__ == "__main__":
    unittest.main()
