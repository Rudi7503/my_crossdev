"""Build, verify and restore the self-contained 68080 Markdown collection."""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import re
import sys
from contextlib import contextmanager
from shutil import rmtree
from uuid import uuid4

import yaml
from check_knowledge import ROOT, require, validate

ARTICLES = ROOT / "knowledge"
BACKUP = ROOT / "68080-best-practices.md"
MAGIC = b"<!-- 68080-db markdown v1 -->\n"
MARK = b"\n<!-- 68080-db payload -->\n"
FOOT = b"<!-- SHA256 "
GROUPS = ("Aktuelle Befunde", "Offene Widersprüche", "Entwürfe", "Historische und ersetzte Fassungen")
TOPICS = dict(ammx="AMMX", audio="Audio", emac="EMAC", fpu="FPU und Transformationen",
              graphics="Grafik", memory="Speicher", pipeline="Pipeline", safety="Sicherheit und Messung")


def digest(data):
    return sha256(data).hexdigest()


def safe_name(name):
    require(re.fullmatch(r"[a-z0-9-]+/bp-[a-z0-9]+-[0-9]{3,}-v[1-9][0-9]*\.md", name),
            f"unsafe article path: {name}")
    require(not re.fullmatch(r"(con|prn|aux|nul|com[0-9]|lpt[0-9])", name.split("/")[0]),
            "reserved directory name")


def snapshot(folder):
    files = {}
    for p in sorted(folder.rglob("*.md")):
        name = p.relative_to(folder).as_posix()
        safe_name(name)
        require(not p.is_symlink() and p.resolve().is_relative_to(folder.resolve()), name)
        files[name] = p.read_bytes()
    require(files, "empty knowledge directory")
    return files


def render(folder):
    current = validate(folder)
    files = snapshot(folder)
    groups = [{} for _ in GROUPS]
    warnings = []
    payload = bytearray()
    for name, raw in files.items():
        text = raw.decode("utf-8-sig")
        lines = text.splitlines()
        end = lines.index("---", 1)
        meta = yaml.safe_load("\n".join(lines[1:end]))
        info = meta["apollo68080db"]
        ident, version = info["id"], info["version"]
        topic = name.split("/")[0]
        if meta["status"] == "deprecated" or version < current[ident]["version"]:
            group = 3
        elif info["disputed"]:
            group = 1
        elif meta["status"] == "draft":
            group = 2
        else:
            group = 0 if info["in_force"] else 3
        target = meta["applies_to"]
        scope = " · ".join([target["core"], *target["board"], *target["os"],
                             *target.get("mode", []), info.get("os_version", "")]).strip(" ·")
        scope = " · ".join(x for x in scope.split(" · ") if x != "any") or "Übergreifend"
        key = f"{ident} v{version}"
        anchor = key.lower().replace(" ", "-")
        title = meta["title"]
        flag = {"warning": "Warnung", "prohibited": "Gesperrt", "normal": ""}[info["safety"]]
        if flag and group != 3:
            warnings.append(f"- **{flag}** · [{key}](#{anchor}) · {title} ({scope}) · {GROUPS[group]}")
        body = "\n".join(lines[end+1:]).strip()
        body = body.removeprefix("# " + title + "\n").lstrip()
        body = re.sub(r"^\*\*(Quellenbefund|Offener Widerspruch|Entwurf|Warnung|Gesperrt)\*\* · (Core \d+|Methodik)\n+", "", body)
        main, sep, limits = body.partition("\n## Quellen und Grenzen\n")
        if sep:
            notes = [line for line in limits.splitlines() if not re.fullmatch(r"- \[.*?\]\(.*?\)", line)]
            body = (main + "\n" + "\n".join(notes)).strip()
        body = body.replace("](../../", "](")
        sources = " · ".join(f"[{s}]({s})" if " " not in s else s for s in meta["sources"])
        status = " · ".join(x for x in (flag, scope, info["verification"]) if x)
        if info["superseded_by"]:
            status += " · Ersetzt durch " + info["superseded_by"]
        entry = (f'<a id="{anchor}"></a>\n\n#### {title}\n\n'
                 f'[{key}](knowledge/{name}) · **{status}**\n\n{body}\n\nQuellen · {sources}')
        groups[group].setdefault(topic, []).append(entry)
        fence = b"~" * max(4, 1 + max(map(len, re.findall(b"~+", raw)), default=0))
        payload.extend(f"<!-- file {name} {len(raw)} {digest(raw)} -->\n".encode())
        payload.extend(fence + b"markdown\n" + raw + b"\n" + fence + b"\n\n")

    heading = ["# 68080 Best Practices",
               f"**{len(current)} Wissens-IDs · {len(files)} Fassungen**",
               "Automatisch aus den [Einzelartikeln](knowledge/) erstellt. Änderungen dort pflegen. "
               "Dokumentierte Messwerte gelten für den jeweiligen Versuchsaufbau. "
               "Bei Konflikten haben die [Sicherheitsregeln](../AGENTS.md) Vorrang.",
               "## Inhalt"]
    for i, group in enumerate(groups):
        count = sum(map(len, group.values()))
        heading.append(f"- [{GROUPS[i]}](#gruppe-{i}) · {count}")
        if i == 0:
            heading.append(" · ".join(f"[{TOPICS.get(t, t)}](#fach-{i}-{t})" for t in sorted(group)))
    heading.extend(["[Wiederherstellung](#wiederherstellung)", "## Sicherheits- und Warnhinweise",
                    "\n".join(warnings) or "Keine Hinweise."])
    for i, group in enumerate(groups):
        heading.append(f'<a id="gruppe-{i}"></a>\n\n## {GROUPS[i]}')
        if not group:
            heading.append("Keine Einträge.")
        for topic, items in sorted(group.items()):
            heading.append(f'<a id="fach-{i}-{topic}"></a>\n\n### ' + TOPICS.get(topic, topic))
            heading.extend(items)
    heading.extend(['<a id="wiederherstellung"></a>\n\n## Wiederherstellung',
                    "Der Anhang enthält alle Markdown-Artikel einschließlich YAML und Versionsverlauf. "
                    "Messprotokolle und weitere verlinkte Dateien bleiben separat. "
                    "Siehe [Anleitung](KNOWLEDGE-BACKUP.md).",
                    "<details>\n<summary>Vollständige Quelldateien und SHA-256</summary>\n"])
    prefix = "\n\n".join(heading).encode()
    require(MARK not in prefix, "reserved payload marker")
    data = MAGIC + prefix + MARK + payload + b"</details>\n\n"
    return data + FOOT + digest(data).encode() + b" -->\n"


def unpack(data):
    content, marker, checksum = data.rpartition(FOOT)
    require(content.startswith(MAGIC) and marker and checksum == digest(content).encode() + b" -->\n",
            "invalid format or SHA-256 mismatch")
    pos = content.index(MARK) + len(MARK)
    files = {}
    header = re.compile(rb"<!-- file (\S+) ([0-9]+) ([0-9a-f]{64}) -->\n(~{4,})markdown\n")
    while content.startswith(b"<!-- file ", pos):
        match = header.match(content, pos)
        require(match, "invalid file header")
        path, size, expected, fence = match.groups()
        name = path.decode("ascii")
        safe_name(name)
        require(name not in files, f"duplicate {name}")
        pos = match.end() + int(size)
        raw = content[match.end():pos]
        require(digest(raw).encode() == expected, f"SHA-256 mismatch: {name}")
        close = b"\n" + fence + b"\n\n"
        require(content.startswith(close, pos), f"invalid length: {name}")
        pos += len(close)
        files[name] = raw
    require(files and content[pos:] == b"</details>\n\n", "incomplete archive")
    return files


@contextmanager
def workspace(parent):
    # Windows TemporaryDirectory uses a private ACL that survives a rename.
    # A normal sibling directory inherits the permissions of the destination.
    parent = parent.resolve()
    stage = parent / (".kb-stage-" + uuid4().hex)
    stage.mkdir()
    try:
        yield stage
    finally:
        if stage.resolve() == stage and stage.parent == parent:
            rmtree(stage)


def restore(data, destination):
    files = unpack(data)
    require(not destination.exists() and not destination.is_symlink(), "destination must be new")
    with workspace(destination.parent) as tmp:
        stage = Path(tmp) / "articles"
        for name, raw in files.items():
            path = stage / name
            path.parent.mkdir(parents=True, exist_ok=True)
            with path.open("xb") as stream:
                stream.write(raw)
        require(snapshot(stage) == files, "restore mismatch")
        validate(stage)
        require(not destination.exists(), "destination already exists")
        stage.rename(destination)
    return len(files)


def build(folder, output):
    old = output.read_bytes() if output.exists() else None
    if old is not None and not old.startswith(MAGIC):
        manual = output.parent / "entry-backup-phase4-manual" / output.name
        require(manual.is_file() and manual.read_bytes() == old, "save original before migration")
    previous = unpack(old) if old and old.startswith(MAGIC) else {}
    files = snapshot(folder)
    require(previous.keys() <= files.keys(), "missing previous articles, refusing overwrite")
    data = render(folder)
    with workspace(output.parent) as tmp:
        candidate = Path(tmp) / "new.md"
        candidate.write_bytes(data)
        target = Path(tmp) / "restored"
        restore(candidate.read_bytes(), target)
        require(snapshot(target) == files == snapshot(folder), "source or restore mismatch")
        require(render(target) == data, "non-reproducible backup")
        require((output.read_bytes() if output.exists() else None) == old, "output changed")
        if data != old:
            os.replace(candidate, output)
    return len(files)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["build", "check", "restore"])
    parser.add_argument("destination", type=Path, nargs="?")
    parser.add_argument("--archive", type=Path, default=BACKUP)
    args = parser.parse_args()
    require((args.action == "restore") == bool(args.destination), "only restore needs a new directory")
    if args.action == "restore":
        count = restore(args.archive.read_bytes(), args.destination)
    elif args.action == "build":
        require(args.archive == BACKUP, "build writes only the standard backup")
        count = build(ARTICLES, BACKUP)
    else:
        data = args.archive.read_bytes()
        files = unpack(data)
        require(files == snapshot(ARTICLES) and render(ARTICLES) == data, "backup out of date")
        count = len(files)
    print(f"{args.action}: OK ({count} files)")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, yaml.YAMLError) as exc:
        sys.exit(f"knowledge_backup: {exc}")
