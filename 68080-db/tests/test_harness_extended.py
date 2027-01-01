from pathlib import Path
import csv
import json
import sys
import unittest

EXT = Path(__file__).resolve().parents[1]/'v7/extended'
sys.path.insert(0,str(EXT))
import review
import matrix


class ExtendedHarness(unittest.TestCase):
    def test_inventory(self):
        rows = list(review.inventory())
        self.assertEqual(len({x[0] for x in rows}),311)
        with (EXT/'inventory.csv').open(encoding='utf8') as f:
            self.assertEqual(list(csv.reader(f))[1:],rows)
        self.assertEqual({Path(x[0]).stem for x in rows if x[1]=='paired'},set(matrix.CASES))

    def test_approval(self):
        ids = matrix.CASES + ['DCT-011']
        self.assertEqual(json.loads((EXT/'approved.json').read_text()),
                         {k:matrix.text_hash(matrix.source(k)) for k in ids})
        self.assertEqual(len(set(matrix.CASES)),20)

    def test_summary(self):
        rows = list(review.analyze())
        with (EXT/'comparison.csv').open(encoding='utf8') as f:
            self.assertEqual(list(csv.DictReader(f)),
                             [{k:str(v) for k,v in row.items()} for row in rows])
        self.assertEqual(len(rows),42)
        self.assertEqual(sum(r['n'] for r in rows),19200)

    def test_interrupt_pair(self):
        arms = [matrix.timing(t,'DCT-011') for t in ('XM-DCT','XO-DCT')]
        for code in arms:
            self.assertEqual(code.count('_LVODisable(a6)'),code.count('_LVOEnable(a6)'))
        self.assertEqual(arms[0].count('_LVODisable(a6)'),2)
        self.assertEqual(arms[1].count('_LVODisable(a6)'),1)
        self.assertEqual(*(a.split('.outer:\n')[1].split('bsr     init_scratch\n')[1]
                           .split('move.l  d6,(a5)+')[0] for a in arms))
