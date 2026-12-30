"""Review queues and English Apollo lesson proposals. No publication code."""
from datetime import date
import json
from pathlib import Path
import re
from uuid import uuid4

import yaml
import apollo
import kb
from check_knowledge import require
from check_log import parse

PRM = "core/cpu-68080/prm/index.md"
STREAM = "core/best-practices/one-stream-per-loop.md"
RULES = (
    ("TOUCH", PRM, "BP-MEM-002", "Instruction availability differs from the older prefetch guidance."),
    ("MOVE32", PRM, "BP-MEMORY-132", "The earlier test used a decoder encoding, not a supported 32-byte copy."),
    ("stream", STREAM, "BP-MEMORY-158", "The short store test does not measure large separate streaming loops."),
)


def write(path, content):
    path.parent.mkdir(exist_ok=True, parents=True)
    tmp = path.with_name("." + uuid4().hex)
    try:
        tmp.write_text(content, encoding="utf-8", newline="\n")
        tmp.replace(path)
    finally:
        tmp.unlink(missing_ok=True)


def read_json(path):
    return json.loads(path.read_bytes()) if path.exists() else {}


def save(path, data):
    write(path, json.dumps(data, ensure_ascii=False, indent=2) + "\n")


def compare(root, articles):
    candidates = []
    for term, path, ident, explanation in RULES:
        if ident not in articles:
            continue
        hits = apollo.lookup(root, ident="AKB:" + path)["results"]
        if not hits:
            continue
        other = hits[0]
        if term not in other["body"]:
            continue
        if path == PRM and not re.search(r"DON'T use[^\n]*" + term, other["body"]):
            continue
        candidates.append(dict(term=term, id=ident, local_core=articles[ident]["applies_to"]["core"],
                               apollo_cores=other["cores"], url=other["url"], status=other["status"],
                               note=explanation, kind="scope" if path == STREAM else "availability"))
    return candidates


def evidence(root, item):
    rows = []
    for ref in dict.fromkeys(item["sources"] + [item.get("evidence", "")]):
        if not ref.endswith(".log") or not ref.startswith(("measurements/", "cores/", "log-v6/")):
            continue
        path = root / ref
        if not path.is_file() or not path.resolve().is_relative_to(root.resolve()):
            continue
        try:
            seq, base, _, summary, identity = parse(path)
            lines = path.read_text(encoding="utf-8").splitlines()
            perf = [s for s in lines if s.startswith("PERF;100;")]
            if len(perf) != 1 or "FILESTAT;1;0" not in lines:
                continue
            fields = perf[0].split(";")
            pmu = dict(zip(fields[2::2], map(int, fields[3::2])))
            total = sum(pmu[f"IEP{i}"] for i in range(1, 4))
            ipc = round(total / pmu["CCC"], 3) if pmu["CCC"] else None
            split = [round(100 * pmu[f"IEP{i}"] / total, 2) if total else None for i in range(1, 4)]
            rows.append(dict(seq=seq, path=ref, raw_min_max_avg=summary, baseline=base, identity=identity,
                             perf=pmu, ipc=ipc, pipe_percent=split))
        except (ValueError, OSError):
            continue
    return rows


def lesson(root, item, info):
    target = apollo.covered(info["cores"])
    newest = target["alpha-beta"] or target["official"]
    core = item["applies_to"]["core"]
    proof = evidence(root, item)
    ident = item["id"]
    label = "alpha-beta" if target["alpha-beta"] else "official"
    topic = ", ".join(item["tags"])
    sources = [item["path"]] + [p for p in item["sources"] if p.startswith(("seq/", "seq-v6/"))]
    sources.extend(row["path"] for row in proof)
    header = dict(title=f"Reproduce {ident} on the current Apollo core", type="lesson",
                  owner="Rudi7503", status="draft", origin="ai-assisted", basis=["source-code"],
                  components=item["components"], applies_to=dict(item["applies_to"], core=label),
                  tags=item["tags"], sources=sources)
    if item["status"] == "verified" and core == newest and proof:
        header.update(measured_on=core, confirmed_on=core, basis=["measured", "source-code"])
    parts = ["---", yaml.safe_dump(header, sort_keys=False).strip(), "---", "",
             "## Project", f"Rudi7503/my_crossdev · {ident} v{item['version']} · {date.today()}",
             f"Board: {', '.join(item['applies_to']['board'])}. Local scope: {core}. Review target: {newest}.",
             "Local working draft. Check core coverage, attribution and evidence before submission.",
             "## What went well", f"The local database records a reproducible question about {topic}.",
             "## What went wrong", "A result for one instruction form does not establish a general speedup.",
             "## What the AI got wrong", "No specific AI error is attributed without a recorded example.",
             "## Evidence", "| Claim | Source | Core | Method |", "|---|---|---|---|"]
    if item.get("reference"):
        parts.insert(-3, f"Reference: {item['reference']}. Verification: {item['verification']}. "
                         f"Reported diff: {item.get('diff', 'not recorded')}.")
    for row in proof:
        parts.append(f"| {row['seq']} raw cycles (min/max/avg) {row['raw_min_max_avg']} "
                     f"| {row['path']} | {core} | {item.get('harness') or 'see source'}; "
                     f"baseline {row['baseline']}; {row['perf']}; IPC {row['ipc']}; "
                     f"Anton/Bruno/Cesar (%) {row['pipe_percent']} |")
    if not proof:
        parts.append(f"| Evidence needs review | {item['path']} | {core} | {item['verification']} |")
    if ident == "BP-MEMORY-158":
        parts += ["Compare eight stores across two 32-byte destinations in alternating and grouped order.",
                  "Repeat with longer independent loops before drawing conclusions about streaming.",
                  f"Related: {STREAM}"]
    parts += ["## Candidates for distillation", f"Review {topic} for core/best-practices/ after a matching retest.",
              f"Review against Apollo revision {info['commit']} and its lesson template."]
    return "\n\n".join(["\n".join(parts[:3])] + parts[4:]).replace("\n\n|", "\n|") + "\n"


def review(root):
    kb.build(root)
    info = apollo.report(root)
    require(info, "Apollo index unavailable")
    items = {a["id"]: a for a in yaml.safe_load((root / "knowledge-index.yaml").read_bytes())["articles"]
             if a["selected"]}
    exchange = root / "exchange"
    for folder in ("conflicts", "pending-retests", "lessons"):
        path = exchange / folder
        require(path.resolve() == root.resolve() / "exchange" / folder, "Linked exchange folder")
        path.mkdir(parents=True, exist_ok=True)
    newest = apollo.covered(info["cores"])
    target = newest["alpha-beta"] or newest["official"]
    conflicts = compare(root, items)
    retests, drafts = [], []
    ledger = read_json(exchange / "lessons/submissions.json")
    for ident, item in items.items():
        core = item["applies_to"]["core"]
        if core not in ("any", target) or item["disputed"]:
            retests.append(dict(id=ident, source=core, target=target, disputed=item["disputed"]))
        if (item["status"] != "verified" and ident != "BP-MEMORY-158") or not item["in_force"] or item["safety"] != "normal":
            continue
        key = f"{ident}-v{item['version']}"
        if key in ledger:
            continue
        matches = apollo.lookup(root, kb.query(ident), limit=5)["results"]
        if any(m["path"].startswith("lessons/") for m in matches):
            continue
        drafts.append(key)
        base = exchange / "lessons"
        if not list(base.glob(f"????-??-{key.lower()}.md")):
            path = base / f"{date.today():%Y-%m}-{key.lower()}.md"
            with path.open("x", encoding="utf-8", newline="\n") as out:
                out.write(lesson(root, item, info))
    save(exchange / "pending-retests/current.json", retests)
    save(exchange / "conflicts/current.json", conflicts)
    return dict(target=target, scanned=len(items), retests=len(retests), candidates=drafts, comparisons=conflicts)
