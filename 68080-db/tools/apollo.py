"""Index immutable blobs from ApolloKnowledgeBase. Never load code from the submodule."""
from contextlib import closing
from hashlib import sha256
import io
import json
import os
from pathlib import Path
import re
import sqlite3
import subprocess

import yaml
from check_knowledge import require

URL = "https://github.com/ApolloTeam-dev/ApolloKnowledgeBase"
AREAS = ("core", "hardware", "os", "toolchain", "examples", "conventions", "guides", "lessons")
CONTROL = ("tools/cores.json", "tools/schema.json", "templates/files/lesson.md", "CONTRIBUTING.md")


def git(path, *args, data=None, binary=False):
    env = dict(os.environ, GIT_TERMINAL_PROMPT="0", GCM_INTERACTIVE="Never",
               GIT_OPTIONAL_LOCKS="0", GIT_NO_REPLACE_OBJECTS="1")
    try:
        proc = subprocess.run(["git", "-c", "submodule.recurse=false", "-C", str(path), *args],
                              input=data or b"", capture_output=True, timeout=25, env=env)
    except subprocess.TimeoutExpired as exc:
        raise ValueError(f"Git timeout: {args[0]}") from exc
    # Keep credential-bearing URLs out of client responses and reports.
    require(proc.returncode == 0, f"Git {args[0]} failed in {path.name} ({proc.returncode})")
    return proc.stdout if binary else proc.stdout.decode("utf8").strip()


def module(root):
    return root.parent / "ApolloKnowledgeBase"


def cache(root):
    path = root / ".kb-session"
    require(path.resolve() == root.resolve() / path.name, "linked session directory")
    path.mkdir(exist_ok=True)
    return path


def fetch(repo, expected):
    require(git(repo, "remote", "get-url", "origin") == expected, "Unexpected origin")
    git(repo, "fetch", "--no-tags", "--no-recurse-submodules", "origin",
        "refs/heads/main:refs/remotes/origin/main")
    return git(repo, "rev-parse", "refs/remotes/origin/main")


def blobs(repo, revision):
    listing = git(repo, "ls-tree", "-r", "-l", "-z", revision, "--", *AREAS, *CONTROL, binary=True)
    selected = {}
    total = 0
    for entry in listing.split(b"\0"):
        if not entry:
            continue
        props, name = entry.split(b"\t", 1)
        mode, _, oid, size = props.split()
        name = name.decode()
        if name not in CONTROL and not name.endswith(".md"):
            continue
        require(mode in (b"100644", b"100755"), "Unexpected linked article")
        total += int(size)
        require(int(size) < 2_000_000 and total < 48_000_000, "Apollo corpus too large")
        selected[name] = oid
    require(set(CONTROL) <= selected.keys(), "Missing Apollo metadata")
    raw = git(repo, "cat-file", "--batch", data=b"\n".join(selected.values()) + b"\n", binary=True)
    stream = io.BytesIO(raw)
    for name, oid in selected.items():
        actual, kind, size = stream.readline().split()
        require(actual == oid and kind == b"blob", "Unexpected Git object")
        selected[name] = stream.read(int(size)).decode("utf-8-sig")
        require(stream.read(1) == b"\n", "Incomplete Git object")
    return selected


def covered(cores):
    return {name: (cores[key] or {}).get("core") for name, key in
            (("alpha-beta", "test"), ("official", "official"))}


def parse_docs(files, cores, schema):
    labels = covered(cores)
    for path, data in files.items():
        if path in CONTROL or not data.startswith("---\n"):
            continue
        head, sep, body = data[4:].partition("\n---\n")
        require(sep and body.strip() and len(head) < 65536, path)
        meta = yaml.safe_load(head)
        require(set(schema["required"]) <= meta.keys(), path)
        scope = meta["applies_to"]
        label = scope["core"]
        targets = list(labels.values()) if label == "both" else [labels.get(label, label)]
        status = meta["status"]
        require(status in schema["statuses"], path)
        item = dict(id="AKB:" + path, path=path, title=meta["title"], status=status,
                    components=meta["components"], applies_to=scope, cores=[c for c in targets if c],
                    confirmed_on=meta.get("confirmed_on"), measured_on=meta.get("measured_on"),
                    basis=meta.get("basis", []), tags=list(map(str, meta.get("tags", []))),
                    source="apollo", in_force=status in ("reviewed", "verified"),
                    sha256=sha256(data.encode()).hexdigest())
        yield item, body.strip()


def state(conn):
    value = conn.execute("SELECT content FROM revision").fetchone()
    return json.loads(value[0]) if value else {}


def update(root, *, online=False):
    repo = module(root)
    require((repo / ".git").exists(), "Initialize ApolloKnowledgeBase first")
    if not online and (root / ".kb-session/apollo.db").exists():
        existing = cached_revision(root / ".kb-session/apollo.db")
        if existing:
            return existing
    revision = fetch(repo, URL + ".git") if online else git(repo, "rev-parse", "HEAD")
    return index_revision(root, revision)


def index_revision(root, revision):
    repo = module(root)
    require(re.fullmatch("[0-9a-f]{40}", revision), "Invalid revision")
    with closing(sqlite3.connect(cache(root) / "apollo.db", timeout=15)) as conn, conn:
        conn.execute("BEGIN IMMEDIATE")
        conn.execute("CREATE TABLE IF NOT EXISTS revision(content TEXT)")
        conn.execute("""CREATE VIRTUAL TABLE IF NOT EXISTS articles USING fts5(
            path, title, tags, body, meta UNINDEXED)""")
        old = state(conn)
        if old.get("commit") == revision:
            return old
        if old:
            git(repo, "merge-base", "--is-ancestor", old["commit"], revision)
        files = blobs(repo, revision)
        cores, schema = [json.loads(files[k]) for k in CONTROL[:2]]
        require(any(covered(cores).values()), "Missing Apollo core")
        previous = {p: json.loads(m)["sha256"] for p, m in conn.execute("SELECT path, meta FROM articles")}
        conn.execute("DELETE FROM articles")
        current = {}
        for item, body in parse_docs(files, cores, schema):
            path = item["path"]
            current[path] = item["sha256"]
            conn.execute("INSERT INTO articles VALUES (?,?,?,?,?)",
                         (path, item["title"], " ".join(item["tags"]), body, json.dumps(item)))
        require(current, "Empty Apollo index")
        changes = dict(added=sorted(current.keys() - previous.keys()),
                       removed=sorted(previous.keys() - current.keys()),
                       changed=sorted(k for k in previous.keys() & current.keys() if previous[k] != current[k]))
        instructions = [p for p in changes["changed"] + changes["added"] + changes["removed"]
                        if p.startswith(("core/cpu-68080/prm/", "core/cpu-68080/decoder/"))]
        info = dict(commit=revision, previous=old.get("commit"), cores=cores, count=len(current),
                    previous_cores=covered(old["cores"]) if old else None, changes=changes,
                    instruction_changes=instructions if old else [],
                    rules={k: sha256(files[k].encode()).hexdigest() for k in CONTROL})
        conn.execute("INSERT INTO articles(articles) VALUES('integrity-check')")
        conn.execute("DELETE FROM revision")
        conn.execute("INSERT INTO revision VALUES (?)", (json.dumps(info),))
        return info


def cached_revision(db):
    with closing(sqlite3.connect(db.resolve().as_uri() + "?mode=ro", uri=True)) as conn:
        if conn.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name='revision'").fetchone():
            return state(conn)
    return {}


def ready(root):
    db = root / ".kb-session/apollo.db"
    if db.exists() and cached_revision(db):
        return db
    if (module(root) / ".git").exists():
        update(root)
        return db
    return None


def lookup(root, match=None, *, ident=None, core=None, board=None, limit=10, active=False):
    path = ready(root)
    if not path:
        return {"available": False, "results": [], "total": 0}
    with closing(sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)) as conn:
        conn.execute("BEGIN")
        info = state(conn)
        sql, args = "SELECT meta,body FROM articles", ()
        if ident:
            sql += " WHERE path=?"
            args = (ident.removeprefix("AKB:"),)
        elif match:
            sql += " WHERE articles MATCH ? ORDER BY bm25(articles,2,7,5,1), path"
            args = (match,)
        results = []
        for raw, body in conn.execute(sql, args):
            item = json.loads(raw)
            boards = item["applies_to"].get("board", ["any"])
            if core and not {"any", f"Core {core}"}.intersection(item["cores"]):
                continue
            if board and "any" not in boards and board not in boards:
                continue
            if active and not item["in_force"]:
                continue
            item["url"] = f"{URL}/blob/{info['commit']}/{item['path']}"
            item["revision"] = info["commit"]
            if ident:
                item["body"] = body
            else:
                item["summary"] = re.sub(r"<!--.*?-->|^## Summary", "", body, flags=re.S | re.M).strip()[:350]
            results.append(item)
        return dict(available=True, revision=info["commit"], total=len(results), results=results[:limit])


def report(root):
    path = ready(root)
    if not path:
        return {}
    with closing(sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)) as conn:
        return state(conn)
