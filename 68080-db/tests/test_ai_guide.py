"""Verify the entry points and run the two documented lookups without network access."""
import json
from pathlib import Path
import re
import subprocess
import sys
import unittest
from urllib.parse import urlsplit

import yaml

ROOT = Path(__file__).resolve().parents[2]
DB = ROOT / "68080-db"
GUIDE = DB / "68080-AI-GUIDE.md"
ENTRY = ["AGENTS.md", "CLAUDE.md", "GEMINI.md", ".github/copilot-instructions.md",
         ".cursor/rules/68080.mdc"]
sys.path.insert(0, str(DB / "mcp"))
from actions import call, TOOLS


class GuideTests(unittest.TestCase):
    def test_links(self):
        for path in [ROOT / f for f in ENTRY] + [GUIDE, DB / "V4-OPERATIONS.md"]:
            text = path.read_text(encoding="utf-8")
            links = re.findall(r"\]\(([^)#]+)", text)
            targets = set()
            for ref in links:
                if ref.startswith("https://"):
                    url = urlsplit(ref)
                    self.assertTrue(url.hostname and url.path, ref)
                else:
                    targets.add((path.parent / ref).resolve())
            for target in targets:
                self.assertTrue(target.is_file(), target)
            if path.relative_to(ROOT).as_posix() in ENTRY:
                self.assertIn(GUIDE, targets)
                for term in ("kb_search", "in_force=true", "kb_preflight", "knowledge_68080"):
                    self.assertIn(term, text, path)
            if path.suffix == ".mdc":
                self.assertTrue(yaml.safe_load(text.split("---")[1])["alwaysApply"])

    def test_rules(self):
        text = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
        for term in ("-O2 -m68020 -m68881 -ffast-math -fomit-frame-pointer -noixemul",
                     "-m68080 -O2", "vasmm68k_mot -m68080", "movem.l d2-d7/a2-a6,-(sp)",
                     "movem.l (sp)+,d2-d7/a2-a6", "FP2–FP7", "BFLYW", "paddw", "psubw",
                     "touch (An,Dn.w)", "subq.l #1,An", "fsmul", "fsadd", "diff = 0",
                     "Harness v5", "Forbid()", "100 Warmup", "100 Mess", "CCC", "IEP1",
                     "IEP2", "IEP3", "DCH", "DCM", "BPC", "BPW", "IPC", "check_log.py"):
            self.assertIn(term, text)
        manual = (DB / "V4-OPERATIONS.md").read_text(encoding="utf-8")
        for port in ("COM3", "COM4"):
            self.assertIn(port, text)
            self.assertIn(port, manual)
        for term in ("acp.exe", "ash.exe", "115200", "ui-tree", "ui-click Suspend",
                     "Recoverable Alert!", "Software Failure!", "delete RAM:"):
            self.assertIn(term, manual)

    def test_examples(self):
        guide = GUIDE.read_text(encoding="utf-8")
        for name in re.findall(r"\bkb_[a-z_]+", guide):
            self.assertIn(name, TOOLS)
        examples = re.findall(r"^\{.*\}$", guide, re.M)
        self.assertEqual(len(examples), 2)
        fallback = (DB / "68080-best-practices.md").read_text(encoding="utf-8").split("<details>")[0]
        for example, expected in zip(examples, ("BP-AMX-011", "BP-MEMORY-132")):
            args = json.loads(example)
            response = call("kb_search", args)
            self.assertIn(expected, [row["id"] for row in response["warnings"]])
            output = subprocess.check_output(
                [sys.executable, "-B", "-X", "utf8", "68080-db/tools/kb.py", "search",
                 args["query"], "--core", str(args["core"]), "--board", args["board"], "--json"],
                cwd=ROOT)
            self.assertEqual(json.loads(output)["warnings"], response["warnings"])
            self.assertIn(expected, fallback)
            self.assertIn(expected, guide)


if __name__ == "__main__":
    unittest.main()
