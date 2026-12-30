"""All Git pushes in these tests go to a disposable local bare repository."""
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "mcp"))
from actions import call
import apollo
from apollo import git
import exchange
import kb
import kb_sync


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(text.encode())


def init(path):
    path.mkdir()
    git(path, "init", "-b", "main")
    for key, value in [("user.email", "test@example.invalid"), ("user.name", "Test"),
                       ("core.autocrlf", "false"), ("commit.gpgsign", "false")]:
        git(path, "config", key, value)


def commit(path):
    git(path, "add", ".")
    git(path, "commit", "-m", "fixture")
    return git(path, "rev-parse", "HEAD")


class ExchangeTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        self.repo = self.tmp / "local"
        self.root = self.repo / "68080-db"
        self.root.mkdir(parents=True)
        self.mod = apollo.module(self.root)

    def external(self):
        init(self.mod)
        write(self.mod / "tools/schema.json", json.dumps({"required": ["title"], "statuses": ["draft"]}))
        write(self.mod / "tools/cores.json", json.dumps({"official": None, "test": {"core": "Core 13012"}}))
        for name in apollo.CONTROL[2:]:
            write(self.mod / name, "fixture")
        write(self.mod / "core/topic.md", """---
title: Prefetch
status: draft
components: [cpu-68080]
applies_to:
  core: alpha-beta
  os: [any]
---
TOUCH fixture
""")
        write(self.mod / "AGENTS.md", "Do not import this")
        return commit(self.mod)

    def test_external_rollback(self):
        revision = self.external()
        info = apollo.update(self.root)
        self.assertEqual(info["count"], 1)
        self.assertEqual(info["commit"], revision)
        self.assertFalse(apollo.lookup(self.root, active=True)["total"])
        self.assertFalse(apollo.lookup(self.root, core=11350)["total"])
        self.assertEqual(apollo.lookup(self.root, core=13012)["total"], 1)
        write(self.mod / "tools/cores.json", "bad")
        invalid = commit(self.mod)
        with self.assertRaises(ValueError):
            apollo.index_revision(self.root, invalid)
        self.assertEqual(apollo.lookup(self.root)["revision"], revision)
        self.assertIn("TOUCH", kb.get("AKB:core/topic.md", root=self.root)["body"])

    def test_no_module(self):
        self.assertFalse(apollo.lookup(self.root)["available"])

    def test_network_failure_with_empty_cache(self):
        revision = self.external()
        write(self.root / "knowledge/memory/bp-mem-001-v1.md",
              (ROOT / "templates/knowledge.md").read_text(encoding="utf-8"))
        write(self.root / ".kb-session/apollo.db", "")
        with patch.object(apollo, "fetch", side_effect=ValueError("offline")) as fetch:
            state = kb_sync.tick(self.root, start=True, now=1000000)
            self.assertEqual(state["apollo"]["error"], "offline")
            self.assertEqual(state["reviewed_revision"], revision)
            self.assertEqual(state["restore"]["result"], 1)
            fetch.reset_mock()
            kb_sync.tick(self.root, offline=True, start=True, now=1000030)
            self.assertEqual(apollo.lookup(self.root)["revision"], revision)
            fetch.assert_not_called()

    def test_archive_only_recovery(self):
        import knowledge_backup as backup
        data = backup.BACKUP.read_bytes()
        folder = self.root / "knowledge"
        count = backup.restore(data, folder)
        self.assertEqual(backup.render(folder), data)
        write(self.root / "knowledge.db", "broken")
        with patch.object(apollo, "fetch", side_effect=AssertionError):
            self.assertEqual(kb.stats(self.root)["versions"], count)
            self.assertEqual((self.root / "knowledge-index.yaml").read_bytes(),
                             (ROOT / "knowledge-index.yaml").read_bytes())
            for term, ident in [("Wasser", "BP-GRAPHICS-133"), ("MOVE32", "BP-MEMORY-132"),
                                ("instruction pairing", "BP-BND-002")]:
                hits = kb.search(term, root=self.root, limit=3)
                self.assertIn(ident, [item["id"] for item in hits["results"]])
            self.assertFalse(kb.search("dual macl", root=self.root)["total"])
            hits = kb.search("dual macl", root=self.root, in_force=False)
            self.assertIn("BP-EMAC-145", [item["id"] for item in hits["results"]])

    def test_schedule(self):
        self.external()
        write(self.root / "knowledge/memory/bp-mem-001-v1.md",
              (ROOT / "templates/knowledge.md").read_text(encoding="utf-8"))
        start = 1000000
        with patch.object(kb_sync, "sync_origin", return_value={"paused": "test"}) as main, \
                patch.object(apollo, "fetch", return_value=git(self.mod, "rev-parse", "HEAD")) as remote:
            for t in (0, 299, 300, 3600):
                state = kb_sync.tick(self.root, now=start+t)
            self.assertEqual(main.call_count, 3)
            self.assertEqual(remote.call_count, 2)
            self.assertEqual(state["restore"]["result"], 1)
            self.assertEqual(state["review"]["attempt"], start)

    def setup_git(self):
        init(self.repo / "dummy")
        # Use the initialized repository as the project root.
        self.repo = self.repo / "dummy"
        self.root = self.repo / "68080-db"
        write(self.root / ".gitignore", ".kb-session/\nknowledge.db*\n")
        write(self.root / "test.c", "/* synthetic test fixture */")
        log = "measurements/v5-files/MEM-930.run01.log"
        write(self.root / log, (ROOT / log).read_text(encoding="utf-8"))
        write(self.root / "knowledge/memory/bp-mem-001-v1.md",
              (ROOT / "templates/knowledge.md").read_text(encoding="utf-8"))
        kb_sync.rebuild(self.root)
        self.head = commit(self.repo)
        self.remote = self.tmp / "remote.git"
        git(self.tmp, "clone", "--bare", str(self.repo), str(self.remote))
        git(self.repo, "remote", "add", "origin", self.remote.as_posix())
        self.origin = git(self.repo, "remote", "get-url", "origin")
        self.assertTrue(Path(self.origin).resolve().is_relative_to(self.tmp.resolve()))

    def test_diverged_main(self):
        self.setup_git()
        peer = self.tmp / "peer"
        init(peer)
        git(peer, "pull", self.origin, "main")
        write(peer / "other", "remote")
        remote = commit(peer)
        git(peer, "push", self.origin, "main")
        write(self.repo / "other", "local")
        local = commit(self.repo)
        with self.assertRaises(ValueError):
            kb_sync.sync_origin(self.root, self.origin)
        self.assertEqual(git(self.repo, "rev-parse", "HEAD"), local)
        self.assertEqual(git(self.remote, "rev-parse", "main"), remote)
        self.assertEqual((self.repo / "other").read_bytes(), b"local")

    def test_pause_and_ff(self):
        self.setup_git()
        write(self.repo / "other", "local")
        self.assertIn("paused", kb_sync.sync_origin(self.root, self.origin))
        self.assertEqual(git(self.remote, "rev-parse", "main"), self.head)
        next_head = commit(self.repo)
        with self.assertRaises(ValueError):
            kb_sync.sync_origin(self.root, self.origin)
        self.assertEqual(git(self.remote, "rev-parse", "main"), self.head)
        git(self.repo, "push", "origin", "main")
        clone = self.tmp / "client"
        git(self.tmp, "clone", self.origin, str(clone))
        self.assertEqual(git(clone, "rev-parse", "HEAD"), next_head)
        write(self.repo / "new", "upstream")
        head = commit(self.repo)
        git(self.repo, "push", "origin", "main")
        kb_sync.sync_origin(clone / "68080-db", self.origin)
        self.assertEqual(git(clone, "rev-parse", "HEAD"), head)

    def test_approval(self):
        self.setup_git()
        name = "knowledge/memory/bp-mem-002-v1.md"
        text = (ROOT / "templates/knowledge.md").read_text(encoding="utf-8").replace("001", "002")
        write(self.root / name, text)
        with self.assertRaises(ValueError):
            kb_sync.approval(self.root, [name])
        text = text.replace("draft", "verified\nlast_verified: 2026-12-01\nmeasured_on: Core 12900")
        text = text.replace("source-code", "measured").replace("unverified", "bit_exact")
        text = text.replace("harness: null", "harness: v5\n  reference: test.c\n  diff: 0\n  evidence: measurements/v5-files/MEM-930.run01.log")
        text = text.replace("in_force: false", "in_force: true")
        write(self.root / name, text)
        kb_sync.approval(self.root, [name])
        write(self.root / name, text + "modified")
        with self.assertRaisesRegex(ValueError, "changed"):
            kb_sync.sync_origin(self.root, self.origin)
        write(self.root / name, text)
        data = kb_sync.sync_origin(self.root, self.origin)
        self.assertTrue(data["published"])
        self.assertEqual(git(self.remote, "rev-parse", "main"), data["commit"])
        self.assertEqual(set(git(self.remote, "diff", "--name-only", self.head, "main").splitlines()),
                         {"68080-db/" + name, *kb_sync.GENERATED})

    def test_real_corpus(self):
        if not (apollo.module(ROOT) / ".git").exists():
            self.skipTest("Submodule not initialized")
        response = call("kb_compare_sources", {"query": "MOVE32"})
        self.assertGreater(response["total"], 0)
        self.assertTrue(response["apollo"]["available"])
        result = call("kb_export_lesson", {"id": "BP-MEMORY-158"})
        self.assertIn("MEM-901", result["draft"])
        self.assertIn("cpu-68080", result["draft"])
        self.assertTrue(result["approval_required"])
        self.assertIn("v5", call("kb_core_diff", {"id": "FUS-001"})["by_harness"])


if __name__ == "__main__":
    unittest.main()
