from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

import yaml

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import kb


class SearchTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        tmp = TemporaryDirectory()
        cls.addClassCleanup(tmp.cleanup)
        cls.root = Path(tmp.name)
        for path in (ROOT / "knowledge").rglob("*.md"):
            dest = cls.root / path.relative_to(ROOT)
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(path.read_bytes())
        cls.db = kb.build(cls.root)

    def test_languages(self):
        for terms in ("memory alignment", "Speicher Ausrichtung"):
            hit = kb.search(terms, core=11350, root=self.root)["results"][0]
            self.assertEqual(hit["id"], "BP-MEM-001")
        hits = kb.search("register preservation", root=self.root)
        self.assertIn("BP-SAFETY-156", [x["id"] for x in hits["warnings"]])

    def test_bflyw_scope(self):
        hits = kb.search("BFLYW", core=11350, board="v4-standalone", root=self.root)
        rule = next(x for x in hits["results"] if x["id"] == "BP-AMX-011")
        self.assertEqual(rule["safety"], "warning")
        self.assertIn(rule, hits["warnings"])
        for board, core in (("a6000", 11350), ("v4-standalone", 12900)):
            other = kb.search("BFLYW", board=board, core=core, root=self.root)
            self.assertNotIn(rule["id"], [x["id"] for x in other["results"]])

    def test_bflyw_warning(self):
        for q in ("Schmetterling", "Schmetterlinge", "butterfly", "butterflies", "bflyw"):
            hits = kb.search(q, core=11350, verification="bit_exact", limit=1, root=self.root)
            self.assertIn("BP-AMX-011", [x["id"] for x in hits["warnings"]])
            self.assertFalse(any(x["disputed"] for x in hits["results"]))

    def test_scope_and_draft(self):
        hits = kb.search("MOVE32", board="a6000", root=self.root)
        self.assertIn("BP-MEMORY-132", [x["id"] for x in hits["results"]])
        self.assertFalse(any(x["applies_to"]["core"] == "Core 12900" for x in
                             kb.search("MOVE32", core=11350, root=self.root)["results"]))
        hits = kb.search("BP-EMAC-145", root=self.root)
        self.assertFalse(hits["results"])
        draft = kb.search("BP-EMAC-145", root=self.root, in_force=False)["results"][0]
        self.assertFalse(draft["in_force"])
        self.assertEqual(kb.get("bp-emac-145", 1, self.root)["status"], "draft")

    def test_catalog(self):
        catalog = (self.root / "knowledge-index.yaml").read_bytes()
        count = len(yaml.safe_load(catalog)["articles"])
        self.assertEqual(count, kb.stats(self.root)["versions"])
        kb.build(self.root, force=True)
        self.assertEqual((self.root / "knowledge-index.yaml").read_bytes(), catalog)

    def test_literal_input(self):
        with self.assertRaises(ValueError):
            kb.search('") * --', root=self.root)
        self.assertEqual(kb.search('" OR nonexistent000 *', root=self.root)["total"], 0)

    def test_refresh_and_invalid_input(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            p = root / "knowledge/memory/bp-mem-001-v1.md"
            p.parent.mkdir(parents=True)
            p.write_bytes((ROOT / p.relative_to(root)).read_bytes())
            db = kb.build(root)
            p.write_bytes(p.read_bytes() + b"\nTestwort999\n")
            self.assertEqual(kb.search("Testwort999", root=root)["total"], 1)
            db.write_bytes(b"bad database")
            self.assertEqual(kb.stats(root)["ids"], 1)
            before = db.read_bytes()
            p.write_bytes(b"broken")
            with self.assertRaises(ValueError):
                kb.build(root)
            self.assertEqual(db.read_bytes(), before)


if __name__ == "__main__":
    unittest.main()
