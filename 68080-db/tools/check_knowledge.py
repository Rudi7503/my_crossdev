"""Validate local Markdown articles. Requires PyYAML, no network or writes."""
import argparse
import datetime
import json
from pathlib import Path
import re
import sys

import yaml

ROOT = Path(__file__).resolve().parents[1]
VALUES = json.loads(Path(__file__).with_name("knowledge-schema.json").read_text(encoding="utf-8"))
ID = r"BP-[A-Z][A-Z0-9]{1,15}-[0-9]{3,}"
CORE = r"Core [1-9][0-9]*"


class Loader(yaml.SafeLoader):
    def construct_mapping(self, node, deep=False):
        result = super().construct_mapping(node, deep)
        if len(result) != len(node.value):
            raise ValueError("duplicate YAML key")
        return result


def require(condition, message):
    if not condition:
        raise ValueError(message)


def fields(obj, required, optional=""):
    require(isinstance(obj, dict), "expected a mapping")
    missing = set(required.split()) - obj.keys()
    extra = obj.keys() - set((required + " " + optional).split())
    require(not missing and not extra, f"missing {missing}, unknown {extra}")


def string(value):
    return isinstance(value, str) and bool(value.strip())


def check_list(obj, key):
    items = obj[key]
    require(isinstance(items, list) and items and all(map(string, items)), key)
    require(len(items) == len(set(items)), f"duplicate in {key}")
    if key in VALUES:
        require(set(items) <= set(VALUES[key]), key)
        require("any" not in items or len(items) == 1, key)


def parse(text, *, with_status=False):
    lines = text.splitlines()
    require(lines and lines[0] == "---" and "---" in lines[1:], "missing YAML header")
    end = lines.index("---", 1)
    require(any(line.strip() for line in lines[end+1:]), "empty article")
    meta = yaml.load("\n".join(lines[1:end]), Loader=Loader)
    fields(meta, "title type owner status origin basis components applies_to tags sources apollo68080db",
           "related last_verified measured_on confirmed_on")
    require(string(meta["title"]), "title")
    require(string(meta["owner"]) and re.fullmatch(r"@?[A-Za-z0-9][A-Za-z0-9-]{0,38}", meta["owner"]), "owner")
    for key in ("type", "status", "origin"):
        require(meta[key] in VALUES[key], key)
    for key in ("basis", "components", "tags", "sources", "related"):
        if key in meta:
            check_list(meta, key)
    target = meta["applies_to"]
    fields(target, "core os board", "mode")
    for key in ("os", "board", "mode"):
        if key in target:
            check_list(target, key)
    core = target["core"]
    require(string(core) and (core == "any" or re.fullmatch(CORE, core)), "explicit core or any")
    if "confirmed_on" in meta:
        require(core != "any" and meta["confirmed_on"] == core, "confirmed_on")

    local = meta["apollo68080db"]
    fields(local, "schema id version in_force disputed safety verification harness superseded_by",
           "evidence reference diff os_version")
    require(type(local["schema"]) is int and local["schema"] == 1, "schema")
    require(string(local["id"]) and re.fullmatch(ID, local["id"]), "id")
    require(type(local["version"]) is int and local["version"] >= 1, "version")
    for key in ("in_force", "disputed"):
        require(type(local[key]) is bool, key)
    for key in ("safety", "verification"):
        require(local[key] in VALUES[key], key)
    for key in ("evidence", "reference", "os_version"):
        if key in local:
            require(string(local[key]), key)

    status = meta["status"]
    proof = local["verification"]
    measured = "measured" in meta["basis"]
    require(measured == (proof in ("measured", "bit_exact", "tolerance_pass")), "basis and verification disagree")
    if measured:
        require(core != "any" and meta.get("measured_on") == core, "measured_on")
        require(len(target["board"]) == 1 and target["board"] != ["any"], "specific board")
        require(local["harness"] in VALUES["harness"] and "evidence" in local, "harness and evidence")
    else:
        require("measured_on" not in meta and local["harness"] is None, "unexpected measurement")
    if local["harness"] == "v7":
        require(core == "Core 11350" and target["board"] == ["v4-standalone"]
                and target["os"] == ["apolloos-9.5"], "v7 profile")
        released = json.loads((ROOT / "v7/release.json").read_text(encoding="utf-8"))
        matches = [item for item in released.values()
                   if any(re.fullmatch(re.escape(folder + "/" + item["tag"]) +
                                       r"\.run[0-9]{2}\.log", local["evidence"])
                          for folder in (item["evidence"], "measurements/v7-files"))]
        require(len(matches) == 1 and (ROOT / local["evidence"]).is_file(), "v7 evidence")
        require(local.get("reference") == matches[0]["evidence"] + "/reference.json",
                "v7 reference")
    if proof in ("bit_exact", "tolerance_pass"):
        require("reference" in local, "reference")
    if proof == "bit_exact":
        require(type(local.get("diff")) is int and local["diff"] == 0, "bit_exact requires diff = 0")
    elif "diff" in local:
        require(type(local["diff"]) is int and local["diff"] >= 0 and measured, "diff")
    if status == "verified":
        require(measured and "last_verified" in meta, "hardware verification and date required")
    if "last_verified" in meta:
        date = str(meta["last_verified"])
        require(re.fullmatch(r"\d{4}-\d{2}-\d{2}", date), "last_verified")
        datetime.date.fromisoformat(date)
    successor = local["superseded_by"]
    if status == "deprecated":
        require(string(successor) and re.fullmatch(ID, successor), "missing successor")
    else:
        require(successor is None, "unexpected successor")
    if local["in_force"]:
        require(not local["disputed"] and status in ("reviewed", "verified"), "inactive status")
        require(proof != "unverified" and (not measured or status == "verified"), "unverified")
        if measured and meta["type"] == "best-practice" and local["safety"] == "normal":
            require(proof == "bit_exact" and local["harness"] in ("v5", "v7"), "optimization requires bit_exact v5/v7")
    return (local, status) if with_status else local


def visible(local):
    """Default search must also return warnings and disputed findings."""
    return local["in_force"] or local["disputed"] or local["safety"] != "normal"


def validate(folder):
    require(folder.is_dir(), f"missing directory {folder}")
    latest = {}
    versions = {}
    for path in sorted(folder.rglob("*.md")):
        try:
            item, status = parse(path.read_text(encoding="utf-8-sig"), with_status=True)
            ident, version = item["id"], item["version"]
            require(path.name == f"{ident.lower()}-v{version}.md", "filename does not match ID/version")
            history = versions.setdefault(ident, {})
            require(version not in history, "duplicate ID/version")
            history[version] = (item, status)
        except (ValueError, yaml.YAMLError, RecursionError, OverflowError) as error:
            raise ValueError(f"{path}: {error}") from error
    for ident, history in versions.items():
        require(len(history) == max(history), f"{ident}: missing version")
        for version in sorted(history):
            item, status = history[version]
            if status != "draft" or visible(item) or ident not in latest:
                latest[ident] = item
    for ident in latest:
        seen = set()
        current = ident
        while current is not None:
            require(current in latest, f"{ident}: missing successor {current}")
            require(current not in seen, f"{ident}: replacement cycle")
            seen.add(current)
            current = latest[current]["superseded_by"]
    return latest


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, nargs="?", default=ROOT / "knowledge")
    args = parser.parse_args()
    try:
        articles = validate(args.folder)
    except (OSError, ValueError) as error:
        sys.exit(f"check_knowledge: FAIL: {error}")
    print(f"check_knowledge: OK ({len(articles)} IDs, {sum(map(visible, articles.values()))} visible)")
