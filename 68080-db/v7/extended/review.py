"""Offline matrix analysis and conservative triage. No automatic hardware execution."""
from collections import Counter
import csv
import json
import re
from statistics import median
from matrix import HERE, DB, CASES, source, text_hash, timing
from audit import read_run

RESULTS = HERE/'results'
FLAGS = {
    'reserved': r'\b(?:[da][567]|sp|sr)\b',
    'isa': r'\b(?:touch|bflyw?|fsmul|fsadd|movec|dc\.[wl]|move16)\b',
    'control': r'(?m)^\s*(?:\w+:|(?:b(?:ra|sr|eq|ne|mi|pl|gt|lt|ge|le|hi|ls|cc|cs|vs|vc)|db\w+|j\w+|rts)\b)',
    'floating': r'\bfp[0-7]\b',
    'A0': r'\ba0\b',
    'advance': r'\)\+|-\(a[0-7]\)|\blea\b',
    'indexed': r'\(a\d\s*,',
    'extended': r'\b(?:e\d+|b[0-7])\b',
}


def inventory():
    approved=json.loads((HERE/'approved.json').read_text())
    previous=json.loads((HERE.parent/'results/manifest.json').read_text())['tests']
    for folder in ('seq','seq-v6','tests/butterfly/seq'):
        for f in sorted((DB/folder).glob('*.i')):
            text=f.read_text()
            code='\n'.join(x.split(';')[0] for x in text.splitlines()).lower()
            flags=[key for key,pattern in FLAGS.items() if re.search(pattern,code)]
            old=previous.get('H701'+f.stem,{})
            if folder=='seq' and f.stem in CASES and approved[f.stem]==text_hash(text.strip()):
                status='paired'
            elif old and old['source_sha256'] in {text_hash(text),text_hash(text.replace('\n','\r\n'))}:
                status='prior'
            elif folder=='seq-v6' or set(flags)&{'reserved','isa','control','indexed','floating'}:
                status='manual'
            else:
                status='fixture'
            yield [f.relative_to(DB).as_posix(),status,' '.join(flags),text_hash(text)]


def analyze(folder=RESULTS):
    manifest=json.loads((folder/'manifest.json').read_text())
    refs=json.loads((folder/'reference.json').read_text())
    for name in ('verify.c','verify.s','matrix.py'):
        if text_hash((HERE/name).read_text()) != manifest['sources'][name]:
            raise ValueError('changed source '+name)
    if (manifest['board'],manifest['core'])!=('v4-standalone',11350):
        raise ValueError('target')
    expected={prefix+k for k in CASES for prefix in ('X5','X7')}|{'XO-DCT','XM-DCT'}
    if set(manifest['tests'])!=expected:
        raise ValueError('matrix')
    for tag,m in manifest['tests'].items():
        k=m['kernel']
        mpeg=tag in ('XO-DCT','XM-DCT')
        if k!=('DCT-011' if mpeg else tag[2:]) or text_hash(timing(tag,k))!=m['asm']:
            raise ValueError(tag+' source')
        if mpeg:
            old=json.loads((HERE.parent/'results/reference.json').read_text())
            if old[m['ref']]!='kind=3 reps=10 cases=1024 diff=0 PASS':
                raise ValueError('DCT reference')
        else:
            case=CASES.index(k)+1
            if refs['RX'+k]!=f'case={case} cases=1024 diff=0 PASS':
                raise ValueError(k+' reference')
        n=16 if mpeg else 4
        instructions=sum(bool(x.split(';')[0].strip()) for x in source(k).splitlines())
        values=[]
        counts=[0]*8
        meds=[]
        misses=0
        for i in range(1,n+1):
            base,data,perf=read_run(folder/f'{tag}.run{i:02d}.log',tag,11350)
            values.extend(data)
            meds.append(median(data))
            counts=[a+b for a,b in zip(counts,perf)]
            misses+=sum(perf[1:4])!=instructions*100*(10 if mpeg else 1)
        total=sum(counts[1:4])
        center=median(values)
        yield dict(tag=tag,kernel=k,n=len(values),minimum=min(values),median=center,
                   maximum=max(values),med_min=min(meds),med_max=max(meds),
                   outside5=sum(abs(x-center)>center*.05 for x in values),
                   above5000=sum(x>5000 for x in values),iep_mismatch_runs=misses,
                   **dict(zip('CCC IEP1 IEP2 IEP3 BPC BPW DCH DCM'.split(),counts)),
                   ipc=round(total/counts[0],4),
                   **{key:round(100*x/total,2) if total else None
                      for key,x in zip(('Anton','Bruno','Cesar'),counts[1:4])})


if __name__=='__main__':
    items=list(inventory())
    print(Counter(r[1] for r in items))
    with (HERE/'inventory.csv').open('w',newline='',encoding='utf8') as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(['path','status','flags','sha256_lf'])
        w.writerows(items)
    rows=list(analyze())
    with (HERE/'comparison.csv').open('w',newline='',encoding='utf8') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n')
        w.writeheader()
        w.writerows(rows)
