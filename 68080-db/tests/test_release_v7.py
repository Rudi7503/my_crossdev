import csv
import json
from pathlib import Path
import sys
import unittest

DB=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(DB/'v7'))
sys.path.insert(0,str(DB/'mcp'))
from actions import call
from release import approved, IDS
from review import inventory
from matrix import source, text_hash


class ReleaseTests(unittest.TestCase):
    def test_scope_and_mcp(self):
        items=approved()
        review=json.loads((DB/'v7/migration/reviewed.json').read_text())
        self.assertEqual(set(items),set(IDS)|set(review['qualified']))
        for ident in review['held']:
            self.assertNotIn(ident,items)
            rows=call('kb_measurements',dict(id=ident,harness='v7',include_experimental=True))
            self.assertEqual(len(rows['measurements']),4)
            self.assertTrue(all(x['experimental'] for x in rows['measurements']))
        for k,r in items.items():
            src=call('kb_sequence',dict(id=k,harness='v7'))
            self.assertEqual(src['sources'][0]['path'],r['path'])
            result=call('kb_measurements',dict(id=k,core=11350,harness='v7'))
            self.assertFalse(result['rejected'])
            self.assertGreaterEqual(len(result['measurements']),4)
            self.assertTrue(all(x['tag']==r['tag'] and x['copies']==1
                                for x in result['measurements']))
        for scope in (dict(core=12900),dict(board='a6000'),dict(os='ApolloOS 10'),dict(copies=10)):
            with self.assertRaises(ValueError):
                approved(**scope)
        for k,c in [('FFT-901',12900),('AMX-009',11350)]:
            self.assertFalse(call('kb_measurements',dict(id=k,harness='v7',core=c))['measurements'])

    def test_catalog_only(self):
        for k,state in [('DCT-002','released'),('MEM-004','counter-review'),
                        ('BLT-006','project-review'),('FFT-003','review')]:
            row=call('kb_sequence',dict(id=k,catalog_only=True))
            self.assertEqual(row['state'],state)
            self.assertFalse(row['execution_authorized'])
            self.assertNotIn('text',row)
        with self.assertRaises(ValueError):
            call('kb_sequence',dict(id='BLT-006',harness='v7'))

    def test_inventory(self):
        with (DB/'v7/migration/screen.csv').open(encoding='utf8') as fp:
            rows=list(csv.DictReader(fp))
        self.assertEqual({r['path']:r['sha256_lf'] for r in rows},
                         {p:sha for p,_,_,sha in inventory()})
        self.assertEqual({Path(r['path']).stem for r in rows if r['stage']=='v7-x1'},set(IDS))
        batch=json.loads((DB/'v7/migration/batch.json').read_text())
        self.assertFalse(set(batch)&set(IDS))
        self.assertEqual({k:text_hash(source(k)) for k in batch},batch)

    def test_preflight(self):
        pre=call('kb_preflight',dict(core=11350,board='v4-standalone'))
        self.assertIn('COM4',' '.join(pre['rules']))
        self.assertIn('v7 x1',' '.join(pre['rules']))
        self.assertFalse(pre['execution_authorized'])
