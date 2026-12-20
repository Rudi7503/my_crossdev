"""Separate Core 12900 audio series from the Core 11350 reference corpus."""
from pathlib import Path

from check_log import parse

ROOT = Path(__file__).resolve().parents[1]
CHAPTER = "46-a6000-audio.md"
IDS = {f"MEM-{i}" for i in range(901, 936)}


def check_audio(errors: list[str]) -> None:
    chapter = (ROOT / CHAPTER).read_text(encoding="utf-8")
    for name in ("index.md", "README.md"):
        if f"]({CHAPTER})" not in (ROOT / name).read_text(encoding="utf-8"):
            errors.append(f"{name}: missing audio chapter link")
    for ident in sorted(IDS):
        source = f"seq/{ident}.i"
        if not (ROOT / source).is_file() or f"[{ident}]({source})" not in chapter:
            errors.append(f"{ident}: missing source or chapter entry")
        for run in range(1, 6):
            rel = f"measurements/v5-files/{ident}.run{run:02d}.log"
            path = ROOT / rel
            if run == 1 and f"]({rel})" not in chapter:
                errors.append(f"{ident}: missing first log link")
            try:
                found, _, _, _, core = parse(path)
                if found != ident or core != ("1088", "1", "12900"):
                    errors.append(f"{rel}: unexpected ID or core {found} {core}")
                rows = path.read_text(encoding="utf-8").splitlines()
                if "FILESTAT;1;0" not in rows or sum(r.startswith("PERF;") for r in rows) != 1:
                    errors.append(f"{rel}: expected successful file output and one PERF row")
            except (OSError, ValueError) as exc:
                errors.append(f"{rel}: {exc}")
