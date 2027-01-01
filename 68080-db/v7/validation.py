"""Reproduce the published comparison, including the original controls."""
import json
import statistics
from audit import HERE, DB, KERNELS, read_run, report, inventory


def compare():
    rows = report(HERE/'results')
    for ident in list(KERNELS)[:3]:
        for version, count in [('v5',1), ('v6',10)]:
            parts = [read_run(DB/'tests/harness-comparison'/version/
                              f'{ident}.run{i:02d}.log', ident, 11350) for i in range(1,5)]
            rows[version+'-'+ident] = dict(
                kernel=ident, mode=version, repeats=count,
                medians=[statistics.median(d) for _,d,_ in parts],
                baselines=[b for b,_,_ in parts],
                raw_per_kernel=statistics.median(x for _,d,_ in parts for x in d)/count,
                perf=[sum(col) for col in zip(*(p for _,_,p in parts))])
    return rows


if __name__ == '__main__':
    rows = compare()
    print(json.dumps(rows, indent=2))
    print({risk:len(paths) for risk,paths in inventory().items()})
    for key in ('FFT-901','FFT-902','DCT-011','LAT','THR'):
        lo, hi = [statistics.median(rows[f'H7{n:02d}{key}']['medians']) for n in (1,10)]
        print(key, 'delta/window-repeat', (hi-lo)/9)
