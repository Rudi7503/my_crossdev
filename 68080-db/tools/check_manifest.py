#!/usr/bin/env python3
"""Validate the canonical entries.yaml against seq/, index.md and core-11350 logs.

Foreign-core datasets are intentionally not part of entries.yaml.
"""
from __future__ import annotations
import re
import sys
from pathlib import Path
import yaml
from audio_v5 import IDS as AUDIO_IDS

ROOT = Path(__file__).resolve().parent.parent
EXPECTED = 77

def main() -> int:
    errors = []
    data = yaml.safe_load((ROOT / "entries.yaml").read_text())
    all_entries = data.get("entries", [])
    entries = [e for e in all_entries if not str(e.get("id", "")).startswith("HUR-")]
    if len(entries) != EXPECTED:
        errors.append(f"manifest has {len(entries)} core entries, expected {EXPECTED}")
    all_seq = {p.stem for p in (ROOT / "seq").glob("*.i")}
    seq = {s for s in all_seq if not s.startswith("HUR-")} - AUDIO_IDS
    if AUDIO_IDS - all_seq:
        errors.append(f"missing Core 12900 audio sources: {sorted(AUDIO_IDS-all_seq)}")
    all_ids = [e.get("id") for e in all_entries]
    ids = [e.get("id") for e in entries]
    if len(set(all_ids)) != len(all_ids):
        errors.append("manifest has duplicate IDs")
    if set(ids) != seq:
        errors.append(f"manifest/seq mismatch missing={sorted(seq-set(ids))} extra={sorted(set(ids)-seq)}")
    index_ids = set(re.findall(r"^\| \[`([A-Z0-9-]+)`\]", (ROOT / "index.md").read_text(), re.M))
    if set(ids) != index_ids:
        errors.append(f"manifest/index mismatch missing={sorted(index_ids-set(ids))} extra={sorted(set(ids)-index_ids)}")
    for e in all_entries:
        ident = e["id"]
        if not (ROOT / e["doc"]).exists():
            errors.append(f"{ident}: missing doc {e['doc']}")
        if not (ROOT / e["seq"]).exists():
            errors.append(f"{ident}: missing seq {e['seq']}")
        if not str(ident).startswith("HUR-"):
            n = len(list((ROOT / "cores/core-11350/logs").glob(f"{ident}.run??.log")))
            if n != 10:
                errors.append(f"{ident}: {n} core logs, expected 10")
    if errors:
        print("check_manifest: FAIL")
        for e in errors: print(" -", e)
        return 1
    print(f"check_manifest: OK ({len(entries)} entries)")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
