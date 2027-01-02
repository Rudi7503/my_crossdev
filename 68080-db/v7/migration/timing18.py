"""Offline x1 images for the second batch. Never runs programs."""
import json
from pathlib import Path
import subprocess
import sys
from catalog import candidate, load, HERE, DB, digest, text_hash


def timing(k,src):
    batch=json.loads((HERE/'scalar18.json').read_text())
    if k not in batch or text_hash(src.strip())!=batch[k]:
        raise ValueError(k)
    code=candidate(k,src,'M7'+k,batch)
    return code


def build(out,vasm):
    catalog=load()
    result={}
    out.mkdir(exist_ok=True,parents=True)
    for k in json.loads((HERE/'scalar18.json').read_text()):
        asm=timing(k,(DB/catalog[k]['path']).read_text(encoding='utf8'))
        exe=out/('M7'+k)
        f=exe.with_suffix('.asm')
        listing=exe.with_suffix('.lst')
        f.write_text(asm,encoding='utf8')
        subprocess.run([vasm,'-quiet','-m68080','-Fhunkexe','-L',listing,'-o',exe,f],check=True)
        if digest(exe)!=catalog[k]['binary']:
            raise ValueError(k)
        result[k]=dict(tag=exe.name,binary=digest(exe),asm=text_hash(asm))
    (out/'images.json').write_text(json.dumps(result,indent=2)+'\n')


if __name__=='__main__':
    build(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
