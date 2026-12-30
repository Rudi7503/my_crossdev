from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import knowledge_backup as kb


class BackupTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.folder = self.root / "knowledge"
        self.topic = self.folder / "memory"
        self.topic.mkdir(parents=True)
        self.article = self.topic / "bp-mem-001-v1.md"
        self.output = self.root / "collection.md"
        self.dest = self.root / "restored"
        self.text = (ROOT / "templates/knowledge.md").read_text(encoding="utf-8")
        self.article.write_bytes((self.text + "\n~~~~~\nÄnderung ohne Zeilenende").encode())

    def test_roundtrip(self):
        self.assertEqual(kb.build(self.folder, self.output), 1)
        data = self.output.read_bytes()
        kb.restore(data, self.dest)
        self.assertEqual(kb.snapshot(self.dest), kb.snapshot(self.folder))
        self.assertEqual(kb.render(self.dest), data)
        with self.assertRaises(ValueError):
            kb.restore(data, self.dest)

    def test_protect_manual(self):
        self.output.write_bytes(b"manual")
        with self.assertRaises(ValueError):
            kb.build(self.folder, self.output)
        self.assertEqual(self.output.read_bytes(), b"manual")

    def test_keep_previous(self):
        kb.build(self.folder, self.output)
        before = self.output.read_bytes()
        self.article.write_bytes(b"---\ninvalid")
        with self.assertRaises(ValueError):
            kb.build(self.folder, self.output)
        self.article.rename(self.topic / "old.txt")
        (self.topic / "bp-mem-002-v1.md").write_bytes(self.text.replace("001", "002").encode())
        with self.assertRaisesRegex(ValueError, "missing previous"):
            kb.build(self.folder, self.output)
        self.assertEqual(self.output.read_bytes(), before)

    def test_hash_and_path_checks(self):
        data = kb.render(self.folder)
        content = data.rsplit(kb.FOOT, 1)[0]
        def seal(raw):
            return raw + kb.FOOT + kb.digest(raw).encode() + b" -->\n"
        for damaged in (data[:-10], data.replace(b"Best Practices", b"edited"),
                        seal(content.replace(b"file memory/", b"file ../../")),
                        seal(content.replace(b"schema: 1", b"schema: 2"))):
            with self.assertRaises(ValueError):
                kb.restore(damaged, self.dest)
            self.assertFalse(self.dest.exists())

    def test_history(self):
        active = self.text.replace("draft", "reviewed").replace("unverified", "documented")
        active = active.replace("in_force: false", "in_force: true")
        self.article.write_bytes(active.encode())
        second = self.topic / "bp-mem-001-v2.md"
        second.write_bytes(active.replace("version: 1", "version: 2").encode())
        page = kb.render(self.folder)
        self.assertEqual(len(kb.unpack(page)), 2)
        self.assertLess(page.index(b'id="bp-mem-001-v2"'), page.index(b'id="gruppe-3"'))
        self.assertGreater(page.index(b'id="bp-mem-001-v1"'), page.index(b'id="gruppe-3"'))

    def test_current_collection(self):
        files = kb.snapshot(kb.ARTICLES)
        data = kb.BACKUP.read_bytes()
        self.assertEqual(kb.unpack(data), files)
        self.assertEqual(kb.render(kb.ARTICLES), data)
        kb.restore(data, self.dest)
        self.assertEqual(kb.snapshot(self.dest), files)


if __name__ == "__main__":
    unittest.main()
