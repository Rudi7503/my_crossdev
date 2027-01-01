"""Scalar-only bring-up. Optional hash-locked export, never connects to hardware."""
from pathlib import Path
import argparse
import json
import re
import subprocess
import tempfile
from statistics import median
from catalog import DB, HERE, load, generate, digest, text_hash, plan
from matrix import CASES
from check_log import parse

CONTROLS=('EMPTY','ANTI-001','ANTI-002','ANTI-003','BND-001','BND-003',
          'BND-005','FUS-001','FUS-002','FUS-003','TIM-001')


def scalar(k):
    if k not in CONTROLS:
        raise ValueError('Not a scalar control')
    src='' if k=='EMPTY' else (DB/'seq'/(k+'.i')).read_text(encoding='utf8')
    code='\n'.join(x.split(';')[0] for x in src.splitlines())
    if re.search(r'\b[abe]\d+\b|\b(?:sp|sr|fp\d+)\b|\(',code,re.I):
        raise ValueError('Non-scalar operand')
    asm=generate('7',1,src.strip(),'I7-'+k)
    seed=(DB/'v7/seed.asm').read_text(encoding='utf8')
    if asm.count(seed)!=1:
        raise ValueError('Unknown seed')
    asm=asm.replace(seed,'')
    # No E or FP register is live, so no task-state change or FP stack frame.
    for line in ('ori     #$800,sr','fmovem.x fp2-fp7,-(sp)','fmovem.x (sp)+,fp2-fp7'):
        if asm.count(line)!=1:
            raise ValueError('State prologue changed')
        asm=asm.replace(line,'')
    lines=[line.split(';')[0].strip() for line in asm.splitlines()]
    if any(re.search(r'\b(?:load|store|e\d+|fp\d+|fmovem|sr)\b',line,re.I) for line in lines):
        raise ValueError('Legacy setup still present')
    return '; Offline scalar control. Verify PCR/CCC/IEP/OS before any hardware use.\n'+asm


def inspect(vasm,cc,out,export=None):
    load()
    if export:
        expected=json.loads((HERE/'scalar.json').read_text())
        if digest(vasm)!=expected['assembler']:
            raise ValueError('Unreviewed assembler')
        export.mkdir(exist_ok=True,parents=True)
    result={}
    ext=DB/'v7/extended'
    uart=DB.parent/'Projects/Matrix_Mul'
    if out:
        out.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory() as w:
        tmp=Path(w)
        subprocess.run([vasm,'-quiet','-m68080','-Fhunk','-o',tmp/'uart.o',
                        uart/'uart_asm.s'],check=True)
        for k in CONTROLS:
            source=scalar(k)
            (tmp/'probe.asm').write_text(source,encoding='utf8')
            subprocess.run([vasm,'-quiet','-m68080','-Fhunkexe','-L',tmp/'probe.lst',
                            '-o',tmp/'probe',tmp/'probe.asm'],cwd=tmp,check=True)
            result[k]=dict(asm=text_hash(source),image=digest(tmp/'probe'),
                           tag='I7-'+k,hardware_validated=False)
            if out:
                # Only export review artifacts. Hardware release is separate.
                for suffix in ('.asm','.lst'):
                    (out/(k+suffix)).write_bytes((tmp/('probe'+suffix)).read_bytes())
            if export:
                if result[k]['image']!=expected['controls'][k]['image']:
                    raise ValueError(k+' binary changed')
                (export/('I7-'+k)).write_bytes((tmp/'probe').read_bytes())
            if k=='EMPTY':
                continue
            ref=(ext/'verify.s').read_text().replace('        ori #$800,sr','')
            ref=ref.replace('; @@KERNEL@@',(DB/'seq'/(k+'.i')).read_text())
            (tmp/'ref.s').write_text(ref,encoding='utf8')
            subprocess.run([vasm,'-quiet','-m68080','-Fhunk','-L',tmp/'ref.lst',
                            '-o',tmp/'ref.o',tmp/'ref.s'],check=True)
            subprocess.run([cc,'-std=gnu99','-O2','-m68020','-m68881','-ffast-math',
                            '-fomit-frame-pointer','-noixemul','-I',uart,
                            '-DCASE='+str(CASES.index(k)+1),ext/'verify.c',
                            tmp/'ref.o',tmp/'uart.o','-o',tmp/'oracle'],check=True)
            result[k]['reference']=digest(tmp/'oracle')
            if export:
                if result[k]['reference']!=expected['controls'][k]['reference']:
                    raise ValueError(k+' reference changed')
                (export/('C7-'+k)).write_bytes((tmp/'oracle').read_bytes())
            if out:
                (out/(k+'.ref.lst')).write_bytes((tmp/'ref.lst').read_bytes())
    return dict(assembler=digest(vasm),controls=result)


def summarize(folder):
    # Compare only paired runs of this same scalar build. V7 tags are distinct.
    manifest=json.loads((folder/'target.json').read_text(encoding='utf8'))
    profile=(manifest['board'],manifest['core'],manifest['os'],manifest['mhz'])
    plan(profile)
    if type(manifest['core']) is not int or not manifest['core']:
        raise ValueError('Unknown core')
    controls=json.loads((HERE/'scalar.json').read_text(encoding='utf8'))['controls']
    stats={}
    for k,item in controls.items():
        if text_hash(scalar(k))!=item['asm'] or manifest['images'][k]!=item['image']:
            raise ValueError(k+' binary mismatch')
        if k!='EMPTY':
            expected=f'case={CASES.index(k)+1} cases=1024 diff=0 PASS'
            ref=folder/f'C7-{k}.txt'
            if (manifest.get('references',{}).get(k)!=item['reference']
                    or not ref.is_file() or ref.read_text().strip()!=expected):
                raise ValueError(k+' missing or failed C reference')
        tag=item['tag']
        medians=[]
        for i in range(1,5):
            f=folder/f'{tag}.run{i:02d}.log'
            name,_,data,_,identity=parse(f)
            if (name!=tag or not identity or identity[-1]!=str(profile[1])
                or list(identity[:2])!=manifest['pcr']):
                raise ValueError('Mixed or missing core: '+str(f))
            lines=f.read_text().splitlines()
            for key in ('PERF;100;', 'CORE;', 'BASELINE;', 'SUMMARY;'):
                if sum(x.startswith(key) for x in lines)!=1:
                    raise ValueError('Missing or duplicated '+key)
            medians.append(median(data))
        stats[k]=median(medians)
    return profile,stats


def compare(first,second):
    a,x=summarize(first)
    b,y=summarize(second)
    if a[0]!=b[0] or a[2:]!=b[2:] or a[1]==b[1]:
        raise ValueError('Require different cores and identical board, OS and clock')
    return dict(before=a,after=b,unit='raw cycles per window',
                delta={k:y[k]-x[k] for k in CONTROLS})


if __name__=='__main__':
    cli=argparse.ArgumentParser()
    group=cli.add_mutually_exclusive_group(required=True)
    group.add_argument('--vasm',type=Path)
    group.add_argument('--compare',nargs=2,type=Path)
    cli.add_argument('--cc',type=Path)
    cli.add_argument('--review',type=Path)
    cli.add_argument('--export-reviewed',type=Path)
    args=cli.parse_args()
    if args.vasm:
        if not args.cc:
            cli.error('Specify --cc to build independent references')
        report=inspect(args.vasm.resolve(),args.cc.resolve(),args.review,args.export_reviewed)
        if not args.export_reviewed:
            (HERE/'scalar.json').write_text(json.dumps(report,indent=2)+'\n')
        print(len(report['controls']),'offline builds')
    else:
        print(json.dumps(compare(*args.compare),indent=2))
