"""Local 68080 knowledge search. No server, network or background process."""
import argparse
from contextlib import closing
from hashlib import sha256
import json
from pathlib import Path
import re
import sqlite3
import sys
from uuid import uuid4

import yaml
import apollo
from check_knowledge import ROOT, VALUES, require, validate
from knowledge_backup import snapshot

FORMAT = 2
ALIASES = [
    "speicher memory", "ausrichtung alignment", "vorladen prefetch touch",
    "überlauf overflow", "sättigung saturation", "schmetterling schmetterlinge butterfly butterflies bflyw",
    "sicherung preservation registererhalt erhalt abi", "latenz latency", "cache zwischenspeicher",
    "register registers abi", "instructions instruction befehl instruktions",
    "messung benchmark harness", "zyklen cycles takte", "gefahr trap privilege",
    "entrollen unrolling", "kopieren copy", "transparenz transparency",
    "wasser water", "grafik graphics", "bildschirm display", "bandbreite bandwidth",
    "rundung rounding", "akkumulator accumulator", "taskwechsel switching",
    "skalierte scaled", "indizes index", "fusion fusing", "breite width",
    "fehler error", "compiler übersetzen", "stall stalls wartezeiten",
    "paarbildung pairing bonding", "suche search", "maske mask",
]
TERMS = {word: group.split() for group in ALIASES for word in group.split()}
BOARDS = {"a6000": "v4-unicorn", "unicorn": "v4-unicorn", "v4": "v4-standalone"}


def query(text):
    """Only literal prefixes enter MATCH, never user-supplied FTS operators."""
    tokens = re.findall(r"[^\W_]+", text.lower())
    require(0 < len(tokens) <= 24, "Bitte 1 bis 24 Suchbegriffe angeben.")
    return " AND ".join("(" + " OR ".join(f'"{w}"*' for w in TERMS.get(t, [t])) + ")"
                        for t in tokens)


def fingerprint(files):
    return sha256(json.dumps([FORMAT, [(p, sha256(b).hexdigest()) for p, b in files.items()]],
                             sort_keys=True).encode()).hexdigest()


def read_only(path):
    return sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)


def entries(folder, files):
    selected = validate(folder)
    for name, raw in files.items():
        lines = raw.decode("utf-8-sig").splitlines()
        end = lines.index("---", 1)
        meta = yaml.safe_load("\n".join(lines[1:end]))
        info = meta["apollo68080db"]
        article = dict(id=info["id"], version=info["version"], path="knowledge/" + name,
                       sha256=sha256(raw).hexdigest(), selected=selected[info["id"]] == info,
                       title=meta["title"], status=meta["status"], type=meta["type"],
                       applies_to=meta["applies_to"], tags=meta["tags"], sources=meta["sources"],
                       components=meta["components"], basis=meta["basis"],
                       **{k: v for k, v in info.items() if k not in ("id", "version", "schema")})
        yield article, "\n".join(lines[end+1:]).strip()


def build(root=ROOT, force=False):
    folder, db, catalog = root / "knowledge", root / "knowledge.db", root / "knowledge-index.yaml"
    files = snapshot(folder)
    key = fingerprint(files)
    if not force and db.is_file() and catalog.is_file():
        try:
            with closing(read_only(db)) as conn:
                if conn.execute("SELECT digest, catalog FROM state").fetchone() == (
                        key, sha256(catalog.read_bytes()).hexdigest()):
                    conn.execute("SELECT rowid FROM articles LIMIT 1").fetchone()
                    return db
        except sqlite3.DatabaseError:
            pass

    # A sibling directory inherits the repository ACL on Windows.
    work = root / (".kb-index-" + uuid4().hex)
    work.mkdir()
    new_db, new_yaml = work / db.name, work / catalog.name
    try:
        index = []
        with closing(sqlite3.connect(new_db)) as conn, conn:
            conn.execute("CREATE TABLE state(digest TEXT, catalog TEXT)")
            conn.execute("""CREATE VIRTUAL TABLE articles USING fts5(
                ident, title, keywords, body, metadata UNINDEXED,
                tokenize='unicode61 remove_diacritics 2')""")
            for item, body in entries(folder, files):
                index.append(item)
                keywords = " ".join([item["path"].split("/")[1], *item["tags"]])
                conn.execute("INSERT INTO articles VALUES (?,?,?,?,?)",
                             (item["id"], item["title"], keywords, body,
                              json.dumps(item, ensure_ascii=False, default=str)))
            doc = dict(format=FORMAT, digest=key, articles=index)
            content = yaml.safe_dump(doc, allow_unicode=True, sort_keys=False, width=120).encode()
            require(yaml.safe_load(content) == doc, "Katalogprüfung fehlgeschlagen")
            new_yaml.write_bytes(content)
            conn.execute("INSERT INTO state VALUES (?,?)", (key, sha256(content).hexdigest()))
            conn.execute("INSERT INTO articles(articles) VALUES('integrity-check')")
            require(conn.execute("SELECT count(*) FROM articles").fetchone()[0] == len(files),
                    "Index unvollständig")
        require(snapshot(folder) == files, "Artikel während des Aufbaus geändert")
        if not catalog.exists() or catalog.read_bytes() != content:
            new_yaml.replace(catalog)
        new_db.replace(db)
    finally:
        for path in (new_db, new_yaml, work / "knowledge.db-journal"):
            path.unlink(missing_ok=True)
        work.rmdir()
    return db


def search(text="", *, core=None, board=None, verification=None, in_force=True,
           limit=10, root=ROOT, source="both"):
    require(limit > 0, "limit muss positiv sein")
    require(core is None or (str(core).isdigit() and int(core) > 0), "Ungültiger Core")
    require(verification is None or verification in VALUES["verification"], "Unbekannter Nachweis")
    board = BOARDS.get(board, board)
    if board:
        require(board in VALUES["board"], "Unbekanntes Board")
    match = query(text) if text.strip() else None
    require(source in ("local", "apollo", "both"), "Unknown source")
    external = {}
    if source != "local":
        try:
            external = apollo.lookup(root, match, board=board, core=core, limit=limit,
                                     active=in_force)
            if verification:
                external = dict(results=[], total=0, note="Verification filter is local only")
        except (OSError, sqlite3.Error, ValueError, yaml.YAMLError) as exc:
            external = dict(available=False, error=str(exc), results=[], total=0)
    sql = "SELECT metadata, body FROM articles"
    sql += (" WHERE articles MATCH ? ORDER BY bm25(articles,15,7,5,1), ident"
            if match else " ORDER BY ident")
    results, warnings = [], []
    with closing(read_only(build(root))) as conn:
        for encoded, body in conn.execute(sql, [match] if match else []):
            item = json.loads(encoded)
            scope = item["applies_to"]
            if not item["selected"]:
                continue
            if core and scope["core"] not in ("any", f"Core {core}"):
                continue
            if board and "any" not in scope["board"] and board not in scope["board"]:
                continue
            paragraphs = [p for p in body.split("\n\n") if not p.startswith(("#", "**"))]
            item["summary"] = paragraphs[0] if paragraphs else body[:400]
            if item["disputed"] or item["safety"] != "normal":
                warnings.append(item)
            if in_force and not item["in_force"]:
                continue
            if verification and item["verification"] != verification:
                continue
            if source != "apollo":
                results.append(item)
    warnings.sort(key=lambda item: item["safety"] != "prohibited")
    return dict(total=len(results), results=results[:limit], warnings=warnings, apollo=external)


def get(ident, version=None, root=ROOT):
    if ident.startswith("AKB:"):
        require(version is None, "Apollo articles use a Git revision")
        hits = apollo.lookup(root, ident=ident)["results"]
        require(hits, "Unknown Apollo ID")
        return hits[0]
    with closing(read_only(build(root))) as conn:
        for raw, body in conn.execute("SELECT metadata, body FROM articles WHERE ident=?",
                                      (ident.upper(),)):
            item = json.loads(raw)
            wanted = item["selected"] if version is None else item["version"] == version
            if wanted:
                return dict(item, body=body)
    raise ValueError(f"Unbekannte ID oder Version: {ident}")


def stats(root=ROOT):
    with closing(read_only(build(root))) as conn:
        rows = [json.loads(row[0]) for row in conn.execute("SELECT metadata FROM articles")]
    items = [r for r in rows if r["selected"]]
    return dict(versions=len(rows), ids=len(items), active=sum(r["in_force"] for r in items),
                disputed=sum(r["disputed"] for r in items),
                drafts=sum(r["status"] == "draft" for r in items))


def display(item):
    if item.get("source") == "apollo":
        print(f"\n{item['id']} · {item['title']} · {item['status']} · {item['cores']}")
        print(item.get("body") or item["summary"])
        print(item["url"])
        return
    scope = item["applies_to"]
    flags = [scope["core"], *scope["board"], item["verification"], item["status"]]
    if not item["in_force"]:
        flags.append("inaktiv")
    if item["disputed"]:
        flags.append("Konflikt")
    if item["safety"] != "normal":
        flags.append(item["safety"])
    print(f"\n{item['id']} v{item['version']} · {item['title']}")
    print(" · ".join(flags))
    print(item.get("body") or item["summary"])
    print(item["path"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    for name in ("build", "stats", "get", "search"):
        cmd = commands.add_parser(name)
        cmd.add_argument("--json", action="store_true")
        if name == "get":
            cmd.add_argument("id")
            cmd.add_argument("--version", type=int)
        elif name == "search":
            cmd.add_argument("--source", choices=["local", "apollo", "both"], default="both")
            cmd.add_argument("terms", nargs="*")
            cmd.add_argument("--core", type=int)
            cmd.add_argument("--board", "--hardware", type=str.lower, choices=[*BOARDS, *VALUES["board"]])
            cmd.add_argument("--verification", choices=VALUES["verification"])
            cmd.add_argument("--all", action="store_true", help="Auch inaktive Einträge")
            cmd.add_argument("--limit", type=int, default=10)
    args = parser.parse_args()
    if args.action == "search":
        data = search(" ".join(args.terms), core=args.core, board=args.board,
                      verification=args.verification, in_force=not args.all, limit=args.limit,
                      source=args.source)
    elif args.action == "get":
        data = get(args.id, args.version)
    else:
        if args.action == "build":
            build(force=True)
        data = stats()
    if args.json:
        print(json.dumps(data, ensure_ascii=False))
    elif args.action == "search":
        if data["warnings"]:
            print("Warnungen und Konflikte zum Suchbereich")
            for item in data["warnings"]:
                display(item)
        print(f"\nTreffer: {data['total']} · davon ausgewählt: {len(data['results'])}")
        for item in data["results"]:
            if item not in data["warnings"]:
                display(item)
            else:
                print(item["id"], "· siehe Warnungen")
        if data["apollo"]:
            remote = data["apollo"]
            print("Apollo ·", remote.get("error") or remote.get("note") or remote["total"])
            for item in remote["results"]:
                display(item)
    elif args.action == "get":
        display(data)
    else:
        print(" · ".join(f"{key}: {value}" for key, value in data.items()))


if __name__ == "__main__":
    try:
        main()
    except (ValueError, sqlite3.Error, OSError, yaml.YAMLError) as exc:
        sys.exit(f"kb: {exc}")
