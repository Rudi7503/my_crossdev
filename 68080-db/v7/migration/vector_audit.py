"""Verify independent C reports, source identity and hardware logs per vector series."""
import hashlib
import json
from pathlib import Path
from statistics import median

DB=Path(__file__).resolve().parents[2]
HERE=DB/'v7/migration'


def verify(root):
    from check_log import parse
    meta=json.loads((root/'target.json').read_text())
    if (meta['board'],meta['core'],meta['os'],meta['mhz'],meta['pcr'])!=(
            'v4-standalone',11350,'ApolloOS 9.5',92,['1088','1']):
        raise ValueError('capture target')
    selected=json.loads((root/'selection.json').read_text())
    rows=(root/'RefVector7.txt').read_text().splitlines()
    if [line.split()[-3] for line in rows]!=list(selected):
        raise ValueError('C report order')
    released={}
    held={}
    records=json.loads((HERE/'catalog.json').read_text())['records']
    files=[root/f for f in ('selection.json','RefVector7.txt','target.json')]
    tags=set()
    for line in rows:
        k,diff,result=line.split()[-3:]
        if result!='PASS' or diff!='0':
            held[k]='C-model'
            continue
        r=records[k]
        source=(DB/r['path']).read_text(encoding='utf8')
        tag='M7'+k
        if (hashlib.sha256(source.encode()).hexdigest()!=selected[k] or
            selected[k]!=r['source'] or meta['migration'][k]!=r['binary'] or tag!=r['tag']):
            raise ValueError(k)
        count=sum(bool(l.split(';')[0].strip()) for l in source.splitlines())
        medians=[]
        for i in range(1,5):
            f=root/f'{tag}.run{i:02d}.log'
            tags.add(f.name)
            files.append(f)
            name,base,values,_,core=parse(f)
            perf,=[l for l in f.read_text().splitlines() if l.startswith('PERF;100;')]
            cycles,a,b,c,*_=map(int,perf.split(';')[3::2])
            if name!=tag or core!=('1088','1','11350') or len(values)!=100 or base!=5:
                raise ValueError(f.name)
            if cycles<=0 or a+b+c!=count*100 or (a>cycles and not b+c):
                held[k]='counters'
            medians.append(median(values))
        if max(medians)>1.05*min(medians):
            held[k]='spread'
        if k not in held:
            released[k]=dict(path=r['path'],tag=tag,sha256_lf=r['source'],
                sha256_binary=r['binary'],evidence=root.relative_to(DB).as_posix())
    if tags!={f.name for f in root.glob('*.log')}:
        raise ValueError('unexpected logs')
    h=hashlib.sha256()
    for f in files:
        h.update(f.name.encode()+b'\0'+f.read_bytes().replace(b'\r\n',b'\n')+b'\0')
    return dict(qualified=released,held=held,evidence_sha256=h.hexdigest())
