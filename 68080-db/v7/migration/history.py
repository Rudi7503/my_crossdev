"""Read-only historical log import. Retain protocol, core provenance and failed records."""
from collections import Counter, defaultdict
from pathlib import Path
import csv
import json
import tempfile

from catalog import DB, HERE, load
from check_log import parse


def archives():
    for core in (11350,12250):
        base=DB/'cores'/f'core-{core}'
        yield base/'logs','v5',core
    for name in ('v5','v6'):
        yield DB/('log-'+name),name,None
        yield DB/'cores/core-11350'/('suites' if name=='v5' else 'suites_v6'),name,11350
    yield DB/'measurements/v5-files','v5',None
    # Deliberately exclude invalidated tests/archive and synthetic test fixtures.


def identify(folder_core,reported):
    if folder_core and reported and folder_core!=reported:
        return None,'conflict'
    if folder_core:
        return folder_core,'archive+log' if reported else 'archive'
    return (reported,'log-only') if reported else (None,'unknown')


def read(path,temp):
    raw=path.read_bytes()
    if raw.startswith((b'\xff\xfe',b'\xfe\xff')):
        path=temp
        path.write_text(raw.decode('utf-16'),encoding='utf8')
    return parse(path)


def index():
    records=load()
    # Keep one-off diagnostics out of the automatic build set.
    records['FFT-903']={'path':'tests/butterfly/exception/FFT-903.i'}
    history=defaultdict(Counter)
    skipped=[]
    with tempfile.TemporaryDirectory() as work:
        for folder,version,origin in archives():
            for path in sorted(folder.rglob('*.log')):
                name=path.relative_to(DB).as_posix()
                try:
                    k,_,_,_,identity=read(path,Path(work)/'converted.log')
                except (ValueError,UnicodeError) as e:
                    skipped.append([name,'format',str(e)])
                    continue
                reported=int(identity[-1]) if identity else 0
                core,how=identify(origin,reported)
                if k not in records or not core:
                    skipped.append([name,'no-source' if k not in records else how,k])
                    continue
                history[k][f'{version}/{core}/{how}']+=1
    return [[k,records[k]['path'],sum(history[k].values()),
             json.dumps(history[k],sort_keys=True)] for k in sorted(records)],skipped


if __name__=='__main__':
    rows,skipped=index()
    for name,header,data in [('history','id path matched groups',rows),
                             ('unassigned','path reason detail',skipped)]:
        with (HERE/(name+'.csv')).open('w',newline='',encoding='utf8') as fp:
            w=csv.writer(fp,lineterminator='\n')
            w.writerow(header.split())
            w.writerows(data)
    print(sum(x[2] for x in rows),'historical logs by ID,',sum(bool(x[2]) for x in rows),
          'IDs,',len(skipped),'unassigned',Counter(x[1] for x in skipped))
