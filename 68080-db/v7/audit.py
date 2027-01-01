"""Offline acceptance checks. No target access, no implicit retest."""
import argparse
import hashlib
import json
import statistics
import sys
from pathlib import Path

from build import DB, HERE, KERNELS, generate
sys.path.insert(0, str(DB/'tools'))
from check_log import parse


def same_source(path, sha):
    # The assembler loader reads text with universal newlines.
    data = path.read_bytes().replace(b'\r\n', b'\n')
    return any(hashlib.sha256(v).hexdigest() == sha
               for v in (data, data.replace(b'\n', b'\r\n')))


def read_run(path, tag, core):
    name, base, data, _, profile = parse(path)
    if name != tag or profile != ('1088', '1', str(core)):
        raise ValueError(f'{path}: wrong binary or core {profile}')
    lines = path.read_text().splitlines()
    for key in ('CORE', 'PERF', 'BASELINE', 'SUMMARY'):
        if sum(x.startswith(key+';') for x in lines) != 1:
            raise ValueError(f'{path}: invalid {key} count')
    perf, = [l for l in lines if l.startswith('PERF;100;')]
    totals = list(map(int, perf.split(';')[3::2]))
    if base < 0 or min(data) <= 0 or totals[0] <= 0:
        raise ValueError(f'{path}: invalid cycle count')
    return base, data, totals


def report(folder, core=11350, repeats=(1, 10)):
    meta = json.loads((folder/'manifest.json').read_text())
    refs = json.loads((folder/'reference.json').read_text())
    if (meta['profile'], meta['core'], core) != ('v4-standalone', 11350, 11350):
        raise ValueError('Unvalidated target. Retest on a separately reviewed profile.')
    tests = meta['tests']
    expected = {f'H7{n:02d}{k}' for k in KERNELS for n in repeats}
    expected.update('H'+v+k for k in list(KERNELS)[:3] for v in ('5C01','6C10'))
    if set(tests) != expected:
        raise ValueError('Incomplete or unexpected build matrix')
    stale = [p for p, sha in meta['sources'].items() if not same_source(DB.parent/p, sha)]
    rows = {}
    for tag, test in tests.items():
        k, n, mode = test['kernel'], test['repeats'], test['mode']
        ref = f'R{n:02d}{k}'
        kind = list(KERNELS).index(k) + 1
        if (tag != f'H{mode}{n:02d}{k}' or ref != test['reference'] or
                test['kind'] != kind or refs[ref] != f'kind={kind} reps={n} cases=1024 diff=0 PASS'):
            raise ValueError(f'{tag}: wrong identity or C comparison')
        src = KERNELS[k].read_text().strip()
        asm = generate(mode, n, src, tag).encode()
        reasons = []
        if not same_source(KERNELS[k], test['source_sha256']) or stale or (
                hashlib.sha256(asm).hexdigest() != test['asm_sha256']):
            reasons.append('source')
        instructions = sum(bool(x.split(';')[0].strip()) for x in src.splitlines())
        medians, bases, values, perf = [], [], [], [0]*8
        files = sorted(folder.glob(tag+'.run*.log'))
        if len(files) < 4 or [p.name for p in files] != [
                f'{tag}.run{i:02d}.log' for i in range(1, len(files)+1)]:
            raise ValueError(f'{tag}: missing run')
        for run in range(1, len(files)+1):
            path = folder/f'{tag}.run{run:02d}.log'
            base, data, counts = read_run(path, tag, core)
            bases.append(base)
            medians.append(statistics.median(data))
            values.extend(data)
            perf = [x+y for x,y in zip(perf, counts)]
            if sum(counts[1:4]) != instructions*100*n or min(counts[1:4]) < 0:
                reasons.append('IEP')
        if max(medians) > 1.05*min(medians):
            reasons.append('median')
        if max(bases) != min(bases):
            reasons.append('baseline')
        median = statistics.median(values)
        outliers = sum(abs(x-median) > median*.05 for x in values)
        if outliers:
            reasons.append('spread')
        ccc, a, b, c, bpc, bpw, dch, dcm = perf
        total = a+b+c
        rows[tag] = dict(kernel=k, mode=mode, repeats=n, raw=[min(values),max(values)],
                         medians=medians, baselines=bases, perf=perf, ipc=total/ccc,
                         samples=len(values), outliers=outliers, raw_per_kernel=median/n,
                         pipes=[100*x/total for x in (a,b,c)] if total else None,
                         no_subtraction=min(values) <= max(bases),
                         retest=sorted(set(reasons)))
    return rows


def inventory():
    """Conservative triage, not a certificate for old logs."""
    import re
    groups = {}
    for folder in ('seq','seq-v6','tests/butterfly/seq'):
        for path in sorted((DB/folder).glob('*.i')):
            code = '\n'.join(x.split(';')[0] for x in path.read_text().splitlines())
            risk = 'A0' if re.search(r'\ba0\b',code,re.I) else 'other'
            groups.setdefault(risk,[]).append(str(path.relative_to(DB)).replace('\\','/'))
    return groups


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('folder', type=Path, nargs='?', default=HERE/'results')
    parser.add_argument('--core', type=int, default=11350)
    parser.add_argument('--inventory', action='store_true')
    parser.add_argument('--repeats', type=int, nargs='+', default=[1,10])
    args = parser.parse_args()
    if args.inventory:
        print(json.dumps(inventory(), indent=2))
    else:
        results = report(args.folder, args.core, args.repeats)
        print(json.dumps(results, indent=2))
        if any(row['retest'] for row in results.values()):
            sys.exit(2)
