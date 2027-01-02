from pathlib import Path
import csv
import json
import sys
import tempfile
import unittest

DB=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(DB/'v7/migration'))
sys.path.insert(0,str(DB/'mcp'))
from actions import call
from catalog import HERE,BASE,load,plan,text_hash
from next_core import CONTROLS,CASES,scalar,compare,summarize
from check_log import parse
from history import identify


class CoreChange(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.records=load()

    def test_v4_11350_capture(self):
        root=DB/'measurements/v7-files/11350-20270102'
        profile,stats=summarize(root)
        self.assertEqual(profile,BASE)
        self.assertEqual(stats['EMPTY'],1)
        target=json.loads((root/'target.json').read_text())
        batch=json.loads((HERE/'batch.json').read_text())
        self.assertEqual(target['migration'],{k:self.records[k]['binary'] for k in batch})
        self.assertEqual((root/'RefMigration7.txt').read_text().splitlines(),
                         [k+' 0 PASS' for k in batch])
        tags=['I7-'+k for k in CONTROLS]+[self.records[k]['tag'] for k in batch]
        self.assertEqual(len(list(root.glob('*.log'))),188)
        for tag in tags:
            for run in range(1,5):
                path=root/f'{tag}.run{run:02d}.log'
                name,_,values,_,core=parse(path)
                self.assertEqual((name,len(values),core),(tag,100,('1088','1','11350')))
                self.assertEqual(path.read_text().count('PERF;100;'),1)

    def test_inventory(self):
        rows=plan(BASE,self.records)
        self.assertEqual(len(rows['cases']),414)
        self.assertEqual(rows['counts']['released'],len(json.loads((DB/'v7/release.json').read_text())))
        self.assertEqual(rows['counts']['counter-review'],len(json.loads((HERE/'reviewed.json').read_text())['held']))
        self.assertEqual(rows['counts']['deferred-12900'],50)
        self.assertEqual(sum(rows['counts'].values()),len(self.records))
        self.assertNotIn('FFT-903',self.records)
        self.assertEqual(len({x['tag'] for x in self.records.values()}),len(self.records))
        self.assertFalse(rows['hardware_execution'])
        with (HERE/'history.csv').open() as fp:
            history=list(csv.DictReader(fp))
        self.assertEqual({x['id'] for x in history},set(self.records)|{'FFT-903'})
        self.assertEqual(identify(11350,12900),(None,'conflict'))
        self.assertEqual(identify(None,0),(None,'unknown'))

    def test_target_isolation(self):
        for target in [('v4-standalone',13083,'ApolloOS 9.5',92),
                       ('a6000',11350,'ApolloOS 9.5',92),
                       ('v4-standalone',11350,'ApolloOS 9.5',99),
                       ('v4-standalone',11350,'ApolloOS 10',92)]:
            data=plan(target,self.records)
            self.assertEqual(data['counts'],{'target-review':414})
            self.assertTrue(all(x['tag'] is None for x in data['cases'].values()))
        self.assertEqual(call('kb_preflight',dict(core=13083,board='v4'))['v7']['status'],
                         'target-review')

    def test_scalar_generation(self):
        manifest=json.loads((HERE/'scalar.json').read_text())
        for k in CONTROLS:
            self.assertEqual(text_hash(scalar(k)),manifest['controls'][k]['asm'])
        with self.assertRaises(ValueError):
            scalar('DCT-011')

    def test_comparison(self):
        controls=json.loads((HERE/'scalar.json').read_text())['controls']
        with tempfile.TemporaryDirectory() as tmp:
            dirs=[]
            for core in (10001,10002):
                d=Path(tmp)/str(core)
                d.mkdir()
                dirs.append(d)
                profile=dict(board='v4-standalone',core=core,os='test',mhz=92,
                             pcr=['1088','1'],images={k:v['image'] for k,v in controls.items()})
                profile['references']={k:v['reference'] for k,v in controls.items() if k!='EMPTY'}
                (d/'target.json').write_text(json.dumps(profile))
                for k,entry in controls.items():
                    if k!='EMPTY':
                        (d/f'C7-{k}.txt').write_text(f'case={CASES.index(k)+1} cases=1024 diff=0 PASS\n')
                    tag=entry['tag']
                    n=core-10000
                    log=[f'BEGIN;{tag}',f'CORE;1088;1;{core}','BASELINE;5']
                    log.extend(f'RES;{i};{n}' for i in range(1,101))
                    log.extend([f'SUMMARY;{n};{n};{n}',
                                'PERF;100;CCC;100;IEP1;100;IEP2;0;IEP3;0;BPC;0;BPW;0;DCH;0;DCM;0',
                                f'END;{tag}'])
                    for i in range(1,5):
                        (d/f'{tag}.run{i:02d}.log').write_text('\n'.join(log)+'\n')
            self.assertEqual(set(compare(*dirs)['delta'].values()),{1})
            reference=d/'C7-ANTI-001.txt'
            original=reference.read_text()
            reference.write_text('case=5 cases=1024 diff=1 FAIL')
            with self.assertRaisesRegex(ValueError,'failed C reference'):
                compare(*dirs)
            reference.write_text(original)
            profile['mhz']=99
            (d/'target.json').write_text(json.dumps(profile))
            with self.assertRaises(ValueError):
                compare(*dirs)
            profile.update(core=9999,mhz=92)
            (d/'target.json').write_text(json.dumps(profile))
            with self.assertRaises(ValueError):
                compare(*dirs)
