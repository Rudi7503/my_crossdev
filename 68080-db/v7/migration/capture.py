"""Audit the immutable January V4 capture without executing any target code."""
import hashlib
import json
from pathlib import Path
from statistics import median

HERE=Path(__file__).resolve().parent
DB=HERE.parents[1]
FOLDER='measurements/v7-files/11350-20270102'
HOLD={'FFT-005':'indexed','MEM-907':'indexed','MEM-908':'indexed',
      'MEM-004':'pipe','HUR-038':'pipe','AMX-009':'BP-AMX-009'}


def audit():
    first=series(FOLDER,'batch.json','RefMigration7.txt',('candidate.s','cases.c','compile_cases.py'))
    second=series(FOLDER+'-scalar18','scalar18.json','RefScalar18.txt',
                  ('scalar18.s','scalar18.c','compile_scalar18.py'))
    if first['qualified'].keys() & second['qualified'].keys():
        raise ValueError('Duplicate ID')
    first['qualified'].update(second['qualified'])
    first['scalar18_sha256']=second['evidence_sha256']
    from migration.vector_audit import verify
    for series_name in ('vec7','more'):
        extra=verify(DB/(FOLDER+'-'+series_name))
        if first['qualified'].keys() & extra['qualified'].keys():
            raise ValueError('Duplicate vector release')
        first['qualified'].update(extra['qualified'])
        first[series_name+'_sha256']=extra['evidence_sha256']
    return first


def series(location,registry,report,sources):
    from check_log import parse
    folder=DB/location
    manifest=json.loads((folder/'target.json').read_text())
    records=json.loads((HERE/'catalog.json').read_text())['records']
    batch=json.loads((HERE/registry).read_text())
    refs=(folder/report).read_text().splitlines()
    if refs!=[k+' 0 PASS' for k in batch] or not batch:
        raise ValueError('Incomplete C comparison')
    if (manifest['board'],manifest['core'],manifest['os'],manifest['mhz'],manifest['pcr'])!=(
            'v4-standalone',11350,'ApolloOS 9.5',92,['1088','1']):
        raise ValueError('Unexpected capture profile')
    files=[folder/'target.json',folder/report]
    files.extend(HERE/name for name in (registry,*sources))
    results={}
    for k,expected in batch.items():
        rec=records[k]
        tag='M7'+k
        src=(DB/'seq'/(k+'.i')).read_text(encoding='utf8')
        sha=lambda s:hashlib.sha256(s.encode()).hexdigest()
        if (sha(src.strip())!=expected or sha(src)!=rec['source'] or
                rec['path']!='seq/'+k+'.i' or rec['tag']!=tag or
                rec['binary']!=manifest['migration'][k]):
            raise ValueError('Changed source or image '+k)
        count=sum(bool(l.split(';')[0].strip()) for l in src.splitlines())
        # Both signed clamps are skipped with the restored zero input bytes.
        if k=='HUR-006':
            count-=2
        meds=[]
        for i in range(1,5):
            f=folder/f'{tag}.run{i:02d}.log'
            files.append(f)
            name,base,values,_,core=parse(f)
            perf,=[line for line in f.read_text().splitlines() if line.startswith('PERF;')]
            cycles,a,b,c,*_=map(int,perf.split(';')[3::2])
            if (name!=tag or base!=5 or core!=('1088','1','11350') or
                    len(values)!=100 or cycles<=0 or
                    (k not in HOLD and (a+b+c!=100*count or (a>cycles and not b+c)))):
                raise ValueError('Review counters '+str(f))
            meds.append(median(values))
        if len(set(meds))!=1:
            raise ValueError('Review spread '+k)
        if k not in HOLD:
            results[k]=dict(path=rec['path'],tag=tag,sha256_lf=rec['source'],
                            sha256_binary=rec['binary'],evidence=location)
    digest=hashlib.sha256()
    for path in files:
        digest.update(path.name.encode()+b'\0'+path.read_bytes().replace(b'\r\n',b'\n')+b'\0')
    return dict(evidence_sha256=digest.hexdigest(),held=HOLD,qualified=results)


if __name__=='__main__':
    import sys
    sys.path[:0]=[str(DB/'tools'),str(DB/'v7')]
    print(json.dumps(audit(),indent=2))
