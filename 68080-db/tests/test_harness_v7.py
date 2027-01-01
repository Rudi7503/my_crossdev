from pathlib import Path
import json
import shutil
import sys
import tempfile
import unittest

V7 = Path(__file__).resolve().parents[1]/'v7'
sys.path.insert(0, str(V7))
from audit import report, read_run
from build import generate
from validation import compare


class HarnessV7(unittest.TestCase):
    def test_comparison(self):
        rows = compare()
        self.assertEqual(len(rows), 22)
        self.assertEqual(sum(r.get('samples',0) for r in rows.values()), 6800)
        self.assertEqual(rows['H710DCT-011']['outliers'], 9)
        self.assertIn('spread', rows['H710DCT-011']['retest'])
        self.assertIn('IEP', rows['H6C10FFT-902']['retest'])
        self.assertTrue(rows['H701FFT-901']['no_subtraction'])
        for key,row in rows.items():
            if key.startswith(('H7','H5C')):
                self.assertFalse(set(row['retest']) - {'spread'}, key)
        for k in ('FFT-901','FFT-902','DCT-011'):
            self.assertEqual(rows['v5-'+k]['medians'], rows['H701'+k]['medians'])

    def test_assembly(self):
        for n in range(1,11):
            asm = generate('7',n,'        nop ; sentinel','DEMO')
            self.assertEqual(asm.count('; sentinel'), 2*n)
            for label in ('perf_baseline','perf_one_run'):
                self.assertIn('\n'+label+':\n        bsr     init_scratch',asm)
            self.assertIn('add.l   d6,perf_base_sum',asm)
            self.assertNotIn('@@',asm)
        for n in (0,11):
            with self.assertRaises(ValueError):
                generate('7',n,'nop','TEST')

    def test_core_and_identity(self):
        f = V7/'results/H701LAT.run01.log'
        for tag,core in [('H701THR',11350),('H701LAT',12900)]:
            with self.assertRaises(ValueError):
                read_run(f,tag,core)
        with self.assertRaises(ValueError):
            report(V7/'results',13083)

    def test_bad_reference_and_missing_run(self):
        with tempfile.TemporaryDirectory() as tmp:
            d = Path(tmp)/'copy'
            shutil.copytree(V7/'results',d)
            p = d/'reference.json'
            data = p.read_text()
            p.write_text(data.replace('diff=0 PASS','diff=1 FAIL'))
            with self.assertRaises(ValueError):
                report(d)
            p.write_text(data)
            (d/'H701LAT.run02.log').unlink()
            with self.assertRaises(ValueError):
                report(d)
