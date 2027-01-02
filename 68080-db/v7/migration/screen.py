"""Static review and disposable assembly smoke tests. No uploads."""
import argparse
import csv
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent))
from release import approved, DB
from review import inventory
from build import generate, digest


def classify(path, flags, lines):
    issues=[]
    def note(s):
        if s not in issues:
            issues.append(s)
    if path.startswith('seq-v6/'):
        note('other-core')
    for key in ('reserved','isa','control','indexed','floating'):
        if key in flags.split():
            note(key)
    writes=set()
    steps={}
    used=set()
    for line in lines:
        op,*args=line.split(None,1)
        a=args[0] if args else ''
        if op.startswith(('div','fmove','fmul','fadd','fs','dc.','move16')):
            note('special-op')
        if op in ('ifnd','endm','macro','rept') or 'macro' in a:
            note('expand')
        if re.search(r'\bb\d+\b',a):
            note('bank')
        if re.search(r'\b(a[0-4])\s*,',a) and '(' in a:
            if re.search(r'\(a[0-4]\s*,',a):
                note('indexed')
        if re.search(r'\b(?:sp|sr|ccr|usp)\b',a):
            note('state')
        if re.search(r'\b(?:a[0-4])$',a) and op.startswith(('lea','move','add','sub')):
            note('address-result')
        used.update(re.findall(r'\ba[0-4]\b',a))
        for reg in re.findall(r'\((a[0-4])\)\+',a):
            steps[reg]=steps.get(reg,0)+1
        if '-(' in a:
            note('predec')
        dest=re.search(r'\((a[0-4])(?:,[^)]*)?\)\+?$',a)
        if dest and not op.startswith(('cmp','tst','btst','touch','jmp','jsr')):
            writes.add(dest[1])
            if dest[1] in ('a0','a2'):
                note('seed-write')
        if op.startswith('div') and '#' not in a:
            note('divisor')
    if 'extended' in flags:
        note('E-inputs')
    if steps:
        note('stride')
    return issues,','.join(sorted(used)),','.join(sorted(writes)),','.join(
        f'{key}:{val}' for key,val in sorted(steps.items()))


def scan(asm):
    known={k:v for k,v in approved().items() if not v['tag'].startswith('M7')}  # original screen snapshot
    with tempfile.TemporaryDirectory() as work:
        tmp=Path(work)
        for path,group,flags,sha in inventory():
            f=DB/path
            s=f.read_text(encoding='utf8')
            lines=[t for x in s.splitlines() if (t:=x.split(';')[0].strip().lower())]
            issues,used,writes,steps=classify(path,flags,lines)
            level='review' if group=='manual' or set(issues)-{
                'stride','E-inputs','seed-write','address-result'} else 'reference'
            if f.stem in known and known[f.stem]['path']==path:
                level='v7-x1'
            if any(re.match(r'^(include|incbin|output|section|org)\b',x) for x in lines):
                raise ValueError(path)
            src=tmp/'probe.asm'
            # Keep column-sensitive directives and macro labels intact.
            src.write_text(generate('7',1,'\n'+s.rstrip()+'\n','CHECK'))
            p=subprocess.run([asm,'-quiet','-Fhunkexe','-m68080','-o',tmp/'probe',src],
                             cwd=tmp,timeout=10,capture_output=True,text=True)
            result='error' if p.returncode else 'warning' if p.stderr.strip() else 'ok'
            if result!='ok':
                print(path,p.stderr.strip()[:140])
            if result!='ok':
                level='review'
            yield [path,group,level,result,len(lines),used,writes,steps,
                   ' '.join(issues),sha]


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('vasm',type=Path)
    p=parser.parse_args().vasm.resolve()
    rows=list(scan(p))
    with (HERE/'screen.csv').open('w',newline='',encoding='utf8') as fp:
        w=csv.writer(fp,lineterminator='\n')
        w.writerow('path old_group stage assembly lines addresses memory_dest postincrements checks sha256_lf'.split())
        w.writerows(rows)
    print(digest(p),len(rows))
