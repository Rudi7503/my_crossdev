"""Build the V4 validation matrix. Never upload or execute on hardware."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
DB = HERE.parent
FFT = DB / 'tests/butterfly/seq'
KERNELS = {'FFT-901': FFT/'FFT-901.i', 'FFT-902': FFT/'FFT-902.i',
           'DCT-011': DB/'seq/DCT-011.i', 'LAT': HERE/'latency.i',
           'THR': HERE/'throughput.i'}
MARK = '; @@INCLUDE_SEQ@@'


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def once(text, key, value):
    if text.count(key) != 1:
        raise ValueError(f'Unexpected template: {key}')
    return text.replace(key, value)


def generate(mode, count, source, tag):
    if mode not in ('5C', '6C', '7') or not 1 <= count <= 10:
        raise ValueError('bad mode or repeat count')
    if mode != '7' and count != (10 if mode == '6C' else 1):
        raise ValueError('fixed reference count')
    text = (DB / ('harness-v6.asm' if mode == '6C' else 'harness-v5.asm')).read_text()
    # Initialize both passes before reading any counters. In particular A0
    # must not point past perf_sum after the clearing loop.
    if mode == '6C':
        part = text.index('perf_baseline:')
        text = text[:part] + once(text[part:text.index('perf_one_run:')],
                                  '        bsr     init_scratch\n', '') + text[text.index('perf_one_run:'):]
    for name in ('perf_baseline:', 'perf_one_run:'):
        text = once(text, name+'\n', name+'\n        bsr     init_scratch\n')
    # Both IEP windows include the same subtract and accumulator update.
    start, end = text.index('perf_baseline:\n'), text.index('perf_one_run:\n')
    stop = '        movec.l CCC,d6\n'
    text = text[:start] + once(text[start:end], stop, stop +
        '        sub.l   d5,d6\n        add.l   d6,perf_base_sum\n') + text[end:]
    if mode == '7':
        text = text[:text.index('measure_100:\n')] + (HERE/'window.asm').read_text() + '\n' + text[text.index('perf_baseline:\n'):]
        text = once(text, '        lea     scratch_e,a4\n',
                    '        lea     scratch_e,a4\n'+(HERE/'seed.asm').read_text()+'\n')
        # BSS inputs are never written by the five audited kernels outside
        # this initialization. Give the input and prediction distinct values.
        text = once(text, '        ori     #$800,sr\n', '''        ori     #$800,sr
; Register | role
; A0,A2    | BSS sources, all remaining bytes start at zero
        lea     scratch_a,a0
        lea     scratch_c,a2
        move.l  #$0001ffff,(a0)
        move.l  #$00020003,4(a0)
        move.l  #$01020304,(a2)
        move.l  #$05060708,4(a2)
''')
    if text.count(MARK) != (2 if mode == '7' else 11):
        raise ValueError('wrong number of windows')
    return text.replace('@@ID@@', tag).replace(MARK, '\n'.join(
        [source] * (count if mode == '7' else 1)))


def build(out, asm, cc, repeats):
    out.mkdir(parents=True, exist_ok=True)
    uart = DB.parent/'Projects/Matrix_Mul'
    manifest = {}
    def assemble(name, src, obj=False):
        path = out/(name+'.asm')
        path.write_text(src)
        target = out/(name+'.o' if obj else name)
        subprocess.run([asm, '-quiet', '-Fhunk' if obj else '-Fhunkexe',
                        '-m68080', '-L', out/(name+'.lst'), '-o', target, path],
                       cwd=HERE, check=True)
        return target
    uart_obj = assemble('uart', (uart/'uart_asm.s').read_text(), True)
    for kind, (ident, path) in enumerate(KERNELS.items(), 1):
        source = path.read_text().strip()
        code = '\n'.join(x.split(';')[0] for x in source.splitlines())
        if re.search(r'\b(?:[da][567]|sp|sr|bflyw|touch)\b', code, re.I):
            raise ValueError(ident)
        for n in sorted(set(repeats) | ({1, 10} if kind <= 3 else set())):
            ref = f'R{n:02d}{ident}'
            stores = '\n'.join(f'        store e{i},{8*i}(a1)'
                               for i in range(0 if kind == 3 else 2 if kind <= 2 else 4))
            oracle = (HERE/'reference.s').read_text().replace(MARK, '\n'.join([source]*n))
            obj = assemble(ref, oracle.replace('; @@STORE@@', stores), True)
            subprocess.run([cc, '-std=gnu99', '-O2', '-m68020', '-m68881',
                            '-ffast-math', '-fomit-frame-pointer', '-noixemul',
                            '-I', uart, f'-DKIND={kind}', f'-DREPS={n}',
                            HERE/'reference.c', obj, uart_obj, '-o', out/ref], check=True)
            modes = ['7'] if n in repeats else []
            if kind <= 3 and n in (1, 10):
                modes.append('5C' if n == 1 else '6C')
            for mode in modes:
                tag = f'H{mode}{n:02d}{ident}'
                binary = assemble(tag, generate(mode, n, source, tag))
                manifest[tag] = dict(kernel=ident, mode=mode, repeats=n, kind=kind,
                    reference=ref, reference_sha256=digest(out/ref), sha256=digest(binary),
                    source_sha256=digest(path), asm_sha256=digest(out/(tag+'.asm')))
    meta = dict(profile='v4-standalone', core=11350, tests=manifest,
                sources={str(p.relative_to(DB.parent)): digest(p) for p in
                    [HERE/f for f in ('build.py','window.asm','seed.asm','reference.s','reference.c')]
                    + [DB/'harness-v5.asm', DB/'harness-v6.asm',uart/'uart_asm.s']},
                tools={p.name:digest(p) for p in (asm, cc)})
    (out/'manifest.json').write_text(json.dumps(meta, indent=2)+'\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('out', type=Path)
    parser.add_argument('--asm', type=Path, required=True)
    parser.add_argument('--cc', type=Path, required=True)
    parser.add_argument('--repeats', nargs='+', type=int, choices=range(1,11), default=[1,10])
    args = parser.parse_args()
    build(args.out.resolve(), args.asm.resolve(), args.cc.resolve(), args.repeats)
