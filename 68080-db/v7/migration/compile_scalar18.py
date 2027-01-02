"""Build the migration reference binary offline. No upload or autorun."""
import json
from pathlib import Path
import subprocess
import sys
from screen import HERE, DB, digest
from matrix import source, text_hash


def build(out, comp):
    asm=comp/'vasm-2.0f/bin/vasmm68k_mot'
    cc=comp/'GCC-6.50-Latest/bin/m68k-amigaos-gcc'
    out.mkdir(parents=True,exist_ok=True)
    uart=DB.parent/'Projects/Matrix_Mul'
    cases=json.loads((HERE/'scalar18.json').read_text())
    ids=[k.replace('-','_') for k in cases]
    header='enum { '+', '.join(ids)+', COUNT };\n'
    header+=''.join('extern void run_'+i+'(Frame *);\n' for i in ids)
    header+='static void (*const kernels[])(Frame *)={'+','.join('run_'+i for i in ids)+'};\n'
    header+='static const char *names[]={'+','.join(json.dumps(k) for k in cases)+'};\n'
    (out/'kernels.h').write_text(header)
    code='        section code,code\n'
    for k,i in zip(cases,ids):
        if text_hash(source(k))!=cases[k]:
            raise ValueError(k+' source changed')
        code+=(HERE/'scalar18.s').read_text().replace('@NAME@','run_'+i).replace('@SOURCE@',source(k))+'\n'
    (out/'cases.s').write_text(code)
    for name,f in [('cases',out/'cases.s'),('uart',uart/'uart_asm.s')]:
        subprocess.run([asm,'-quiet','-m68080','-Fhunk','-L',out/(name+'.lst'),
                        '-o',out/(name+'.o'),f],check=True)
    ls=(out/'cases.lst').read_text()
    for op in ('48E73F3E','4CDF7CFC','206F0004'):
        if ls.count(op)!=len(ids):
            raise ValueError('check register saves and input '+op)
    subprocess.run([cc,'-std=gnu99','-Wall','-O2','-m68020','-m68881','-ffast-math',
                    '-fomit-frame-pointer','-noixemul','-I',out,'-I',uart,HERE/'scalar18.c',
                    out/'cases.o',out/'uart.o','-o',out/'RefScalar18'],check=True)
    print(len(ids),digest(out/'RefScalar18'))


if __name__=='__main__':
    build(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve())
