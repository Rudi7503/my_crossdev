"""Check loop-based Core 12900 benchmarks and recorded runs."""
from pathlib import Path

from check_log import parse
from check_sequences import FORBIDDEN, code_only

ROOT = Path(__file__).resolve().parents[1]
# Keep invalid historical measurements attached to the exact source run.
ARCHIVED = {"W3-T16": ROOT / "tests/archive/W3-T16"}


def main() -> int:
    sources = sorted((ROOT / "seq-v6").glob("*.i"))
    logs = ROOT / "log-v6"
    expected = set()
    actual = set(logs.glob("*.run*.log"))
    for folder in ARCHIVED.values():
        actual.update(folder.glob("*.run*.log"))
    errors = []
    if not sources:
        errors.append("No v6 sequences found")
    for source in sources:
        code = code_only(source.read_text(encoding="utf-8"))
        if not code.strip():
            errors.append(f"{source.name}: empty sequence")
        for match in FORBIDDEN.finditer(code):
            errors.append(f"{source.name}: reserved register {match.group()}")
        folder = ARCHIVED.get(source.stem, logs)
        if folder != logs and not (folder / source.name).is_file():
            errors.append(f"{source.name}: missing archived source")
        for run in range(1, 4):
            path = folder / f"{source.stem}.run{run:02d}.log"
            expected.add(path)
            try:
                ident, _, _, _, core = parse(path)
                if ident != source.stem or core != ("1088", "1", "12900"):
                    errors.append(f"{path.name}: unexpected ID or core {ident} {core}")
                rows = path.read_text(encoding="utf-8").splitlines()
                if sum(row.startswith("PERF;") for row in rows) != 1:
                    errors.append(f"{path.name}: expected one PERF record")
            except (OSError, ValueError) as exc:
                errors.append(f"{path.name}: {exc}")
    for path in sorted(actual - expected):
        errors.append(f"{path.name}: unmatched v6 log")
    if errors:
        print("\n".join(errors))
        return 1
    archived = sum(path.parent != logs for path in expected)
    print(f"OK: {len(sources)} v6 sequences, {len(expected)} logs ({archived} archived)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
