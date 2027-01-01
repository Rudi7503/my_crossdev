"""Emit only v7 x1 programs that match the verified hardware binaries."""
from pathlib import Path
import argparse
import subprocess
import tempfile
from screen import DB, approved, generate, digest


def build(out, vasm, ident=None):
    records=approved()
    if ident:
        records={ident:records[ident]}
    out.mkdir(exist_ok=True,parents=True)
    with tempfile.TemporaryDirectory() as work:
        for record in records.values():
            tag=record['tag']
            asm=Path(work)/(tag+'.asm')
            exe=Path(work)/tag
            listing=Path(work)/(tag+'.lst')
            source=(DB/record['path']).read_text(encoding='utf8')
            asm.write_text(generate('7',1,source.strip(),tag),encoding='utf8')
            subprocess.run([vasm,'-quiet','-m68080','-Fhunkexe','-L',listing,'-o',exe,asm],
                           check=True)
            if digest(exe)!=record['sha256_binary']:
                raise ValueError(f'{tag}: differs from verified binary')
            for path in (asm,listing,exe):
                (out/path.name).write_bytes(path.read_bytes())
    print(len(records),'verified v7 binaries')


if __name__=='__main__':
    cli=argparse.ArgumentParser()
    cli.add_argument('out',type=Path)
    cli.add_argument('vasm',type=Path)
    cli.add_argument('--id')
    args=cli.parse_args()
    build(args.out,args.vasm,args.id)
