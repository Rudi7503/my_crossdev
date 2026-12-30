"""Session-only refresh and explicit local article approvals. No Apollo publishing."""
import argparse
from contextlib import closing, contextmanager
from hashlib import sha256
import json
import os
from pathlib import Path
import sqlite3
import threading
import time

import yaml
import apollo
from apollo import cache, git
from check_knowledge import ROOT, require, validate
import exchange
import kb
import knowledge_backup as backup

ORIGIN = "https://github.com/Rudi7503/my_crossdev.git"
GENERATED = ("68080-db/knowledge-index.yaml", "68080-db/68080-best-practices.md")
INTERVAL = dict(origin=300, apollo=3600, review=86400, restore=604800)


@contextmanager
def lock(root):
    with closing(sqlite3.connect(cache(root) / "sync.lock", timeout=1)) as db:
        db.execute("BEGIN IMMEDIATE")
        yield


def status(root):
    return exchange.read_json(root / ".kb-session/status.json")


def signature(root):
    return kb.fingerprint(backup.snapshot(root / "knowledge"))


def rebuild(root):
    kb.build(root)
    return backup.build(root / "knowledge", root / "68080-best-practices.md")


def verify_backup(root):
    folder = root / "knowledge"
    data = (root / "68080-best-practices.md").read_bytes()
    with backup.workspace(cache(root)) as tmp:
        count = backup.restore(data, tmp / "restored")
        require(backup.snapshot(tmp / "restored") == backup.snapshot(folder), "Snapshot mismatch")
        return count


def approval(root, paths):
    repo = root.parent
    articles = validate(root / "knowledge")
    require(paths, "Specify reviewed article paths relative to 68080-db")
    approved = {}
    for name in paths:
        require(name.startswith("knowledge/"), "Only knowledge articles may be approved")
        backup.safe_name(name[len("knowledge/"):])
        path = root / name
        require(path.resolve() == root.resolve() / name, "Linked article")
        raw = path.read_bytes()
        meta = yaml.safe_load(raw.decode("utf-8-sig").split("---", 2)[1])
        info = meta["apollo68080db"]
        require(articles[info["id"]] == info and info["in_force"] and meta["status"] == "verified",
                "Only verified active articles may be approved")
        require(info["safety"] == "normal" and not name.startswith("knowledge/safety/"),
                "Safety changes need manual review")
        require(info["verification"] == "bit_exact" and info["harness"] == "v5",
                "Automatic publication requires bit_exact v5")
        for field in ("reference", "evidence"):
            proof = Path(info[field])
            require(not proof.is_absolute() and ".." not in proof.parts and not proof.drive
                    and (root / proof).resolve().is_relative_to(root.resolve())
                    and (root / proof).is_file(), "Missing local proof: " + field)
            git(repo, "ls-files", "--error-unmatch", "--", "68080-db/" + proof.as_posix())
        require(exchange.evidence(root, dict(info, sources=[])), "Invalid PERF evidence")
        relative = "68080-db/" + name
        require(not git(repo, "ls-files", "--", relative), "Create a new version instead of overwriting history")
        approved[relative] = sha256(raw).hexdigest()
    pending = cache(root) / "approved.json"
    require(not pending.exists(), "Another approval is pending")
    exchange.save(pending, dict(base=git(repo, "rev-parse", "HEAD"), hashes=approved))


def changed(repo):
    raw = git(repo, "status", "--porcelain=v1", "--untracked-files=all", "-z",
              "--ignore-submodules=none", binary=True)
    return [s.decode("utf8") for s in raw.split(b"\0") if s]


def sync_origin(root, expected=ORIGIN):
    repo = root.parent
    require(git(repo, "branch", "--show-current") == "main", "Not on main")
    remote = apollo.fetch(repo, expected)
    require(git(repo, "remote", "get-url", "--push", "--all", "origin") == expected, "Unexpected push URL")
    head = git(repo, "rev-parse", "HEAD")
    queue = cache(root) / "approved.json"
    approved = exchange.read_json(queue)
    changes = changed(repo)
    if approved.get("commit"):
        require(not changes and head == approved["commit"], "Pending commit changed or dirty tree")
        require(head == remote or remote == approved["base"], "Remote changed, review pending commit")
    elif not approved:
        if changes:
            return dict(paused="Local changes", count=len(changes), remote=remote)
        if remote != head:
            git(repo, "merge-base", "--is-ancestor", head, remote)
            git(repo, "merge", "--ff-only", remote)
        return dict(commit=remote)
    else:
        require(remote == head == approved["base"], "Unexpected local or upstream commit")
        hashes = approved["hashes"]
        require(hashes and all(p.startswith("68080-db/knowledge/") for p in hashes), "Invalid approval")
        for p, checksum in hashes.items():
            backup.safe_name(p.removeprefix("68080-db/knowledge/"))
            require(sha256((repo / p).read_bytes()).hexdigest() == checksum, "Approved article changed")
        allowed = set(hashes).union(GENERATED)
        def clean():
            require(all(line[:3] in ("?? ", " M ") and line[3:] in allowed for line in changed(repo)),
                    "Other local or staged changes")
        clean()
        rebuild(root)
        clean()
        paths = sorted(allowed)
        require(git(repo, "rev-parse", "HEAD") == head, "Branch advanced")
        git(repo, "add", "--", *paths)
        git(repo, "diff", "--cached", "--check", "--", *paths)
        git(repo, "commit", "--only", "-m", "68080-db: publish approved knowledge versions", "--", *paths)
        head = git(repo, "rev-parse", "HEAD")
        require(git(repo, "rev-parse", head + "^") == remote, "Unexpected outgoing history")
        outgoing = set(git(repo, "diff", "--name-only", remote, head).splitlines())
        require(set(hashes) <= outgoing <= allowed, "Unexpected outgoing files")
        for p, checksum in hashes.items():
            require(sha256(git(repo, "show", head + ":" + p, binary=True)).hexdigest() == checksum,
                    "Unexpected committed article")
        approved["commit"] = head
        exchange.save(queue, approved)
    if head != remote:
        require(git(repo, "rev-list", "--parents", "-1", head) == head + " " + remote,
                "Only one approved commit may be pushed")
        git(repo, "push", "--no-follow-tags", "--recurse-submodules=no", "origin", head + ":refs/heads/main")
    queue.unlink()
    return dict(commit=head, published=True)


def tick(root=ROOT, *, offline=False, start=False, now=None):
    now = int(time.time()) if now is None else now
    with lock(root):
        state = status(root)
        def job(name, func, force=False):
            prior = state.get(name, {})
            if not force and now - prior.get("attempt", 0) < INTERVAL[name]:
                return False
            try:
                result = func()
                state[name] = dict(attempt=now, success=now, result=result)
                return True
            except (ValueError, OSError, sqlite3.Error, yaml.YAMLError, KeyError, TypeError) as error:
                state[name] = dict(prior, attempt=now, error=str(error))
                return False

        generation = signature(root)
        if state.get("generation") != generation:
            rebuild(root)
        if not offline:
            job("origin", lambda: sync_origin(root), start)
        def refresh():
            info = apollo.update(root, online=not offline)
            return dict(commit=info["commit"], count=info["count"], cores=apollo.covered(info["cores"]),
                        changes={k: len(v) for k, v in info["changes"].items()})
        job("apollo", refresh, start or "apollo" not in state)
        current = signature(root)
        try:
            info = apollo.report(root)
        except (ValueError, OSError, sqlite3.Error, yaml.YAMLError, KeyError, TypeError) as error:
            state["apollo"]["fallback_error"] = str(error)
            info = {}
        if current != generation:
            rebuild(root)
        state["generation"] = current
        if info and job("review", lambda: exchange.review(root), state.get("reviewed_generation") != current
               or state.get("reviewed_revision") != info.get("commit")):
            state.update(reviewed_generation=current, reviewed_revision=info["commit"])
        job("restore", lambda: verify_backup(root))
        exchange.save(cache(root) / "status.json", state)
        return state


def start_session(root=ROOT):
    stop = threading.Event()
    def worker():
        first = True
        while not stop.is_set():
            try:
                tick(root, start=first)
            except Exception as exc:
                import sys
                print(f"68080 sync paused: {exc}", file=sys.stderr, flush=True)
            first = False
            stop.wait(30)
    if os.environ.get("KB68080_NO_SYNC") != "1":
        threading.Thread(target=worker, daemon=True, name="kb-sync").start()
    return stop


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("action", choices=["once", "local", "status", "approve"])
    cli.add_argument("paths", nargs="*")
    args = cli.parse_args()
    if args.action == "approve":
        with lock(ROOT):
            approval(ROOT, args.paths)
    result = status(ROOT) if args.action == "status" else tick(ROOT, start=True, offline=args.action == "local")
    print(json.dumps(result, indent=2, ensure_ascii=False))
