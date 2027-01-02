"""Build reviewed vector timings. No device I/O."""
import json
from pathlib import Path
import subprocess
import sys
from catalog import DB,HERE,load,digest,text_hash,plain_candidate
from more import FORMS,translate


def generate_vector(k,src):
    lines=[x.split(';')[0].strip().lower() for x in src.splitlines() if x.split(';')[0].strip()]
    translate(lines)
    if any('bflyw' in x for x in lines) and k not in ('FFT-003','FFT-004','FFT-006'):
        raise ValueError(k)
    asm=plain_candidate(k,src,'M7'+k,{})
    old=(HERE.parent/'seed.asm').read_text(encoding='utf8')
    if asm.count(old)!=1 or 'ori     #$800,sr' not in asm:
        raise ValueError('initialization')
    seed='; Register | role\n; A0..A4 | independent scratch areas, E0..E23 | defined input state\n'
    for i in range(5):
        for j in range(0,256,4):
            seed+='        move.l  #$%08x,%d(a%d)\n'%((0x13572468+0x1010101*(i*64+j//4))&0xffffffff,j,i)
    seed+=''.join(f'        load    {8*i}(a0),e{i}\n' for i in range(24))
    return asm.replace(old,seed)


def build(out,vasm):
    catalog=load()
    selection=json.loads((out/'selection.json').read_text())
    images={}
    for k,expected in selection.items():
        rec=catalog[k]
        if rec['source']!=expected:
            raise ValueError(k)
        src=(DB/rec['path']).read_text(encoding='utf8')
        code=generate_vector(k,src)
        exe=out/('M7'+k)
        f=exe.with_suffix('.asm')
        listing=exe.with_suffix('.lst')
        f.write_text(code,encoding='utf8')
        subprocess.run([vasm,'-quiet','-m68080','-Fhunkexe','-L',listing,'-o',exe,f],check=True)
        lines=listing.read_text(errors='replace').splitlines()
        if sum('51CF' in x and 'dbra    d7,.outer' in x for x in lines)!=1:
            raise ValueError('loop '+k)
        for form,opcode in FORMS.items():
            if 'bflyw' in src and form in src and sum(opcode in x and form in x for x in lines)!=2:
                raise ValueError('BFLYW '+k)
        images[k]=dict(tag=exe.name,binary=digest(exe),asm=text_hash(code),bytes=exe.stat().st_size)
    (out/'images.json').write_text(json.dumps(images,indent=2)+'\n')
    print(len(images),'programs')


if __name__=='__main__':
    build(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
