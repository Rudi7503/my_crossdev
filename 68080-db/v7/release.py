"""Verify the bounded v7 release. Offline only, never powers up a board."""
import argparse
import json
import sys
from pathlib import Path
from statistics import median

HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE/'extended'))
from matrix import CASES, DB, text_hash
from review import analyze
from validation import compare
sys.path.insert(0,str(DB/'tools'))
from migration.capture import audit

IDS = tuple(CASES) + ('FFT-901','FFT-902','DCT-011')


def approved(board='v4-standalone',core=11350,os='ApolloOS 9.5',copies=1):
    if (board,core,os,copies)!=('v4-standalone',11350,'ApolloOS 9.5',1):
        raise ValueError('No v7 release for this profile or repeat count')
    result={}
    controls=compare()
    ext={row['tag']:row for row in analyze()}
    for k in IDS:
        if k in CASES:
            tag='X7'+k
            row=ext[tag]
            if (row['iep_mismatch_runs'] or row['outside5'] or
                    row['median']!=ext['X5'+k]['median']):
                raise ValueError(k+' evidence changed')
            root=HERE/'extended/results'
        else:
            tag='H701'+k
            row=controls[tag]
            if row['retest'] or median(row['medians'])!=median(controls['v5-'+k]['medians']):
                raise ValueError(k+' evidence changed')
            root=HERE/'results'
        path=(DB/('tests/butterfly/seq' if k.startswith('FFT') else 'seq')/(k+'.i'))
        data=json.loads((root/'manifest.json').read_text())['tests'][tag]
        result[k]=dict(path=path.relative_to(DB).as_posix(),
                       sha256_lf=text_hash(path.read_text(encoding='utf8')),
                       tag=tag,sha256_binary=data['sha256'],
                       evidence=root.relative_to(DB).as_posix())
    evidence=audit()
    if evidence!=json.loads((HERE/'migration/reviewed.json').read_text()):
        raise ValueError('V4 capture changed')
    if result.keys() & evidence['qualified'].keys():
        raise ValueError('Duplicate release ID')
    result.update(evidence['qualified'])
    locked=json.loads((HERE/'release.json').read_text())
    if result!=locked:
        raise ValueError('Release differs from reviewed sources or binaries')
    return result


if __name__=='__main__':
    cli=argparse.ArgumentParser()
    cli.add_argument('--board',default='v4-standalone')
    cli.add_argument('--core',type=int,default=11350)
    cli.add_argument('--os',default='ApolloOS 9.5')
    cli.add_argument('--copies',type=int,default=1)
    cli.add_argument('--id')
    args=cli.parse_args()
    items=approved(args.board,args.core,args.os,args.copies)
    if args.id and args.id not in items:
        cli.error('No v7 release for '+args.id)
    print(json.dumps(items[args.id] if args.id else items,indent=2))
