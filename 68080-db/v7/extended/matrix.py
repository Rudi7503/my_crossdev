"""Build the approved extension only. No target access."""
from pathlib import Path
import argparse
import hashlib
import json
import subprocess
import sys
HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent))
from build import DB, generate, once, MARK, digest

CASES = """AMX-001 AMX-002 AMX-003 AMX-007 ANTI-001 ANTI-002 ANTI-003
BND-001 BND-003 BND-005 FUS-001 FUS-002 FUS-003 FUS-004 MEM-003 MEM-906
PAT-001 PAT-003 TIM-001 TIM-003""".split()


def source(k):
    return (DB/'seq'/(k+'.i')).read_text().strip()


def text_hash(s):
    return hashlib.sha256(s.encode()).hexdigest()


def timing(tag, k):
    seq = source(k)
    if tag.startswith('X5'):
        return (DB/'harness-v5.asm').read_text().replace('@@ID@@',tag).replace(MARK,seq)
    if tag.startswith('X7'):
        return generate('7',1,seq,tag)
    # Identical addresses and kernel. The off arm calls Exec only around
    # one window. A5 and D7 are callee-saved. A0/A1,D0/D1 reset by init.
    masked = tag == 'XM-DCT'
    if k != 'DCT-011' or tag not in ('XM-DCT','XO-DCT'):
        raise ValueError(tag)
    code = generate('7',10,seq,tag)
    begin = '        jsr     _LVODisable(a6)' if masked else '        nop\n        nop'
    end = '        jsr     _LVOEnable(a6)' if masked else '        nop\n        nop'
    code = once(code, 'measure_100:\n        moveq   #99,d7\n.outer:\n',
                '''; Register | role
; A6 | Exec base
; A5,D7 | cursor and count preserved by Exec
; A0,A1,D0,D1 | reinitialized before timing
measure_100:
        moveq   #99,d7
.outer:
        move.l  exec_base,a6
'''+begin+'\n')
    return once(code,'        move.l  d6,(a5)+\n',
                '        move.l  d6,(a5)+\n        move.l  exec_base,a6\n'+end+'\n')


def build(out,asm,cc):
    out.mkdir(exist_ok=True,parents=True)
    uart = DB.parent/'Projects/Matrix_Mul'
    def assemble(tag, text, obj=False):
        f=out/(tag+'.asm')
        f.write_text(text)
        binary=out/(tag+'.o' if obj else tag)
        subprocess.run([asm,'-quiet','-Fhunk' if obj else '-Fhunkexe','-m68080',
                        '-L',out/(tag+'.lst'),'-o',binary,f],check=True)
        return binary
    u=assemble('uart',(uart/'uart_asm.s').read_text(),True)
    cases={}
    if json.loads((HERE/'approved.json').read_text()) != {
            k:text_hash(source(k)) for k in CASES+['DCT-011']}:
        raise ValueError('Kernel changed. Review before rebuilding.')
    for i,k in enumerate(CASES,1):
        ref='RX'+k
        obj=assemble(ref,once((HERE/'verify.s').read_text(),'; @@KERNEL@@',source(k)),True)
        subprocess.run([cc,'-std=gnu99','-O2','-m68020','-m68881','-ffast-math',
                        '-fomit-frame-pointer','-noixemul','-I',uart,f'-DCASE={i}',
                        HERE/'verify.c',obj,u,'-o',out/ref],check=True)
        for prefix in ('X5','X7'):
            tag=prefix+k
            code=timing(tag,k)
            cases[tag]=dict(kernel=k,ref=ref,case=i,ref_sha=digest(out/ref),
                            sha256=digest(assemble(tag,code)),asm=text_hash(code))
    for tag in ('XO-DCT','XM-DCT'):
        code=timing(tag,'DCT-011')
        cases[tag]=dict(kernel='DCT-011',ref='R10DCT-011',
                        sha256=digest(assemble(tag,code)),asm=text_hash(code))
    meta=dict(board='v4-standalone',core=11350,tests=cases,
              tools={p.name:digest(p) for p in (asm,cc)},
              sources={p.name:text_hash(p.read_text()) for p in
                       [HERE/'verify.c', HERE/'verify.s', HERE/'matrix.py', uart/'uart_asm.s']})
    (out/'manifest.json').write_text(json.dumps(meta,indent=2)+'\n')


if __name__=='__main__':
    p=argparse.ArgumentParser()
    for arg in ('out','asm','cc'):
        p.add_argument(arg,type=Path)
    a=p.parse_args()
    build(a.out.resolve(),a.asm.resolve(),a.cc.resolve())
