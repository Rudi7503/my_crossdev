from pathlib import Path
import statistics
import sys

root = Path(__file__).resolve().parent
sys.path.insert(0, str(root.parents[1] / 'tools'))
from check_log import parse

for ident in ('FFT-901', 'FFT-902', 'DCT-011'):
    for version, count in [('v5', 1), ('v6', 10)]:
        sums = [0] * 8
        values, bases, medians = [], [], []
        for run in range(1, 5):
            path = root / version / f'{ident}.run{run:02d}.log'
            name, base, data, _, core = parse(path)
            if name != ident or core != ('1088', '1', '11350') or len(data) != 100:
                raise ValueError(path)
            perf, = [line for line in path.read_text().splitlines() if line.startswith('PERF;100;')]
            sums = [x + int(y) for x, y in zip(sums, perf.split(';')[3::2])]
            values.extend(data)
            bases.append(base)
            medians.append(statistics.median(data))
        ccc, a, b, c, bpc, bpw, dch, dcm = sums
        total = a + b + c
        print(f'| {ident} | {version} | {min(values)}–{max(values)} | '
              f'{min(medians):g}–{max(medians):g} | {min(bases)}–{max(bases)} | '
              f'{min(medians)/count:g}–{max(medians)/count:g} | {ccc} | {a}/{b}/{c} | '
              f'{total/ccc:.3f} | {100*a/total:.2f}/{100*b/total:.2f}/{100*c/total:.2f} | '
              f'{dch}/{dcm}/{bpc}/{bpw} |')
