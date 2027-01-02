"""V7 x1, all-source build and per-target evidence inventory. No device I/O."""
import argparse
import csv
from collections import Counter
import json
from pathlib import Path
import re
import subprocess
import tempfile

from screen import HERE, DB, approved, generate, digest, classify
from matrix import text_hash
from review import inventory

BASE = ('v4-standalone',11350,'ApolloOS 9.5',92)
BOARDS = ('v4-standalone','a6000','v4-unicorn','v4-manticore','v4-icedrake','v4-firebird')
# Known incompatible old spellings, not a decoder for future cores.
OLD = re.compile(r'\b(load|store|pcmp\w*|pmin\w*|pmax\w*|vperm|bfly\w*|minterm)\b',re.I)


PROJECTS=('Hurrican_AMMX','Optimization_Suite','DWT_AMMX','NOP_Calibration',
          'Tree_Branchless','String_AMMX','Memory_AMMX','Sort_AMMX')


def extra_sources():
    for folder in PROJECTS:
        for path in sorted((DB.parent/'Projects'/folder).glob('*.i')):
            if not re.fullmatch(r'[A-Z0-9]+-[A-Z0-9]+',path.stem):
                continue
            text=path.read_text(encoding='utf8')
            lines=[t for x in text.splitlines() if (t:=x.split(';')[0].strip().lower())]
            from review import FLAGS
            flags=' '.join(k for k,pat in FLAGS.items() if re.search(pat,'\n'.join(lines)))
            name='../'+path.relative_to(DB.parent).as_posix()
            issues=classify(name,flags,lines)[0]
            yield dict(path=name,sha256_lf=text_hash(text),stage='project-review',
                       checks=' '.join(['historical-id']+issues))


def table():
    with (HERE/'screen.csv').open(encoding='utf8') as fp:
        rows=list(csv.DictReader(fp))
    actual={p:sha for p,_,_,sha in inventory()}
    if len(actual)!=len(rows) or any(actual.get(x['path'])!=x['sha256_lf'] for x in rows):
        raise ValueError('Source inventory changed. Repeat screen.py and review changes.')
    rows.extend(extra_sources())
    if len({Path(r['path']).stem for r in rows})!=len(rows):
        raise ValueError('Ambiguous sequence ID')
    return rows


def candidate(k,src,tag,batch):
    if k in json.loads((HERE/'vectors.json').read_text()):
        from vector_time import generate_vector
        return generate_vector(k,src)
    return plain_candidate(k,src,tag,batch)


def plain_candidate(k,src,tag,batch):
    # vasm macro labels must start in column one, directives must not.
    asm=generate('7',1,'\n'+src.rstrip()+'\n',tag)
    if k in batch:
        if text_hash(src.strip())!=batch[k]:
            raise ValueError('Reference out of date: '+k)
        # Re-seed all bytes read after a write in the reviewed group.
        # FFT-005 always uses indices 0 and 1. HUR-006 reads byte 0.
        if k in ('FFT-005','HUR-006'):
            seed='''; Register | role
; A0,A1 | restore input and index words before each copy
        move.l  #$0001ffff,(a0)
        move.l  #$00020003,4(a0)
        move.l  #$00000001,(a1)
'''
            asm=asm.replace('        lea     scratch_e,a4\n','        lea     scratch_e,a4\n'+seed)
    if k in ('HUR-030','HUR-065'):
        marker='        lea     scratch_e,a4\n'
        if asm.count(marker)!=1:
            raise ValueError('seed')
        asm=asm.replace(marker,marker+'''\
; Register | role
; A1 | reset 16 bytes of read-modify-write input before every window
        move.l  #$13572468,(a1)
        move.l  #$deadbeef,4(a1)
        move.l  #$a55a55aa,8(a1)
        move.l  #$87654321,12(a1)
''')
    return asm


def build(vasm,out=None):
    """Produce fingerprints for every x1 image. Retain only release or test group."""
    current=approved()
    batch=json.loads((HERE/'batch.json').read_text())
    rows=table()
    if out:
        out.mkdir(parents=True,exist_ok=True)
    records={}
    with tempfile.TemporaryDirectory() as work:
        work=Path(work)
        for row in rows:
            path=Path(row['path'])
            k=path.stem
            src=(DB/path).read_text(encoding='utf8')
            live=current.get(k)
            tag=live['tag'] if live else 'M7'+k
            asm=generate('7',1,src.strip(),tag) if live and not tag.startswith('M7') else candidate(k,src,tag,batch)
            if re.search(r'(?im)^\s*(include|incbin|output|section|org)\b',src):
                raise ValueError('External directive: '+k)
            f=work/'unit.asm'
            exe=work/'unit'
            listing=work/'unit.lst'
            f.write_text(asm,encoding='utf8')
            subprocess.run([vasm,'-quiet','-m68080','-Fhunkexe','-L',listing,
                            '-o',exe,f],cwd=work,check=True,timeout=15)
            binary=digest(exe)
            if live and binary!=live['sha256_binary']:
                raise ValueError('Released binary changed: '+k)
            lines=listing.read_text(errors='replace').splitlines()
            outer=[l for l in lines if l.startswith('00:') and 'dbra    d7,.outer' in l]
            if len(outer)!=1 or '51CF' not in outer[0]:
                raise ValueError('Window branch: '+k)
            code='\n'.join(x.split(';')[0] for x in src.splitlines())
            item=dict(path=path.as_posix(),source=row['sha256_lf'],tag=tag,
                      asm=text_hash(asm),binary=binary,bytes=exe.stat().st_size,
                      legacy_ops=sorted(set(OLD.findall(code.lower()))),
                      checks=row['checks'].split(),stage=row['stage'])
            records[k]=item
            if out and (live or k in batch):
                dest=out/('released' if live else 'experimental')
                dest.mkdir(exist_ok=True)
                for file,ext in ((exe,''),(f,'.asm'),(listing,'.lst')):
                    (dest/(tag+ext)).write_bytes(file.read_bytes())
    return dict(schema=1,template='v7-x1',assembler=digest(vasm),records=records)


def load():
    obj=json.loads((HERE/'catalog.json').read_text())
    rows=table()
    records=obj['records']
    if set(records)!={Path(row['path']).stem for row in rows}:
        raise ValueError('Inventory mismatch')
    batch=json.loads((HERE/'batch.json').read_text())
    current=approved()
    for row in rows:
        k=Path(row['path']).stem
        record=records[k]
        src=(DB/row['path']).read_text(encoding='utf8')
        tag=current[k]['tag'] if k in current else 'M7'+k
        code=generate('7',1,src.strip(),tag) if k in current and not tag.startswith('M7') else candidate(k,src,tag,batch)
        if (row['sha256_lf']!=record['source'] or row['path']!=record['path']
            or record['tag']!=tag or text_hash(code)!=record['asm']
            or (k in current and current[k]['sha256_binary']!=record['binary'])):
            raise ValueError('Stale '+k)
    return records


def plan(target,records=None):
    board,core,os,mhz=target
    if board not in BOARDS or type(core)!=int or core<=0 or not os.strip() or mhz<=0:
        raise ValueError('Incomplete target')
    records=load() if records is None else records
    base=target==BASE
    live=approved() if base else {}
    batch=json.loads((HERE/'batch.json').read_text())
    result={}
    for k,item in records.items():
        if not base:
            state='target-review'
        elif k in live:
            state='released'
        elif k in batch:
            state='counter-review'
        elif 'other-core' in item['checks'] or 'MEM-918'<=k<='MEM-935':
            state='deferred-12900'
        else:
            state=item['stage']
        result[k]=dict(state=state,sha256_lf=item['source'],checks=item['checks'],
                       legacy_ops=item['legacy_ops'],tag=live[k]['tag'] if k in live else None)
    return dict(board=board,core=core,os=os,mhz=mhz,copies=1,
                release_profile=base,hardware_execution=False,
                harness_checks=[] if base else ['identify board and core','decoder and ABI',
                   'AMMX LOAD in seed.asm','Apollo bit and task context','CCC and IEP1/2/3',
                   'DCH/DCM/BPC/BPW','UART, empty window, C oracle and hardware retest'],
                counts=dict(Counter(r['state'] for r in result.values())),cases=result)


if __name__=='__main__':
    cli=argparse.ArgumentParser()
    cli.add_argument('--vasm',type=Path)
    cli.add_argument('--out',type=Path)
    cli.add_argument('--board',choices=BOARDS)
    cli.add_argument('--core',type=int)
    cli.add_argument('--os')
    cli.add_argument('--mhz',type=int)
    args=cli.parse_args()
    target=(args.board,args.core,args.os,args.mhz)
    if any(v is not None for v in target) and None in target:
        cli.error('Specify --board, --core, --os and --mhz together')
    if args.vasm:
        if target[0] and target!=BASE:
            cli.error('No builds for unverified targets')
        obj=build(args.vasm.resolve(),args.out)
        (HERE/'catalog.json').write_text(json.dumps(obj,indent=2)+'\n',encoding='utf8')
    elif args.out:
        cli.error('--out requires --vasm')
    print(json.dumps(plan(target if target[0] else BASE),indent=2))
