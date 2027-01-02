"""Checked straight-line subset. Translate to scalar C and reject unknown operands."""
from pathlib import Path
import collections
import json
import re
import subprocess
import sys
from catalog import DB,HERE,load,digest,text_hash,candidate

WORD=dict(pmul88='((int16_t)x*(int16_t)y)>>8',paddw='y+x',psubw='y-x',pmull='y*x',pmulh='((int16_t)y*(int16_t)x)>>16',
          pcmpeqw='-(y==x)',pcmpgtw='-((int16_t)y>(int16_t)x)',
          pminuw='y<x?y:x',paddusw='x+y>65535?65535:x+y')
BYTE=dict(paddb='y+x',psubb='y-x',paddusb='sat(y+x)',psubusb='sat(y-x)',
          pcmpeqb='-(x==y)',pcmpgtb='-((int8_t)y>(int8_t)x)',
          pminub='y<x?y:x',pmaxub='y>x?y:x',
          pmaxsb='(int8_t)y>(int8_t)x?y:x',pminsb='(int8_t)y<(int8_t)x?y:x')
BITS=dict(pand='x.q&y.q',por='x.q|y.q',peor='x.q^y.q')


def reg(a,kind='e'):
    if not re.fullmatch(kind+r'(?:[0-9]|1[0-9]|2[0-3])',a) or (kind!='e' and int(a[1:])>4):
        raise ValueError(a)
    return int(a[1:])


def translate(lines):
    adjustment=None
    addr=[(i,0) for i in range(5)]
    out=[]
    def mem(a,n=8):
        match=re.fullmatch(r'(\d*)\(a([0-4])\)(\+?)',a)
        if not match:
            raise ValueError(a)
        delta,j,inc=match.groups()
        j=int(j)
        base,pos=addr[j]
        if inc:
            if delta:
                raise ValueError(a)
            addr[j]=(base,pos+n)
        pos+=int(delta or 0)
        if not 0<=pos<=256-n:
            raise ValueError('buffer')
        return f'f->mem[{base}]+{pos}'
    def v(a):
        if '(' in a:
            return f'fetch({mem(a)})'
        return f'f->e[{reg(a)}]'
    for line in lines:
        op,*tail=line.split(None,1)
        if op=='nop' and not tail:
            continue
        if not tail:
            raise ValueError(op)
        args=tail[0].replace(' ','').split(',')
        if op=='movea.l':
            addr[reg(args[1],'a')]=addr[reg(args[0],'a')]
        elif op=='lea':
            src=mem(args[0],0)
            b,p=map(int,re.findall(r'\d+',src))
            addr[reg(args[1],'a')]=(b,p)
        elif op=='load.w' and args==['#$8000','e10']:
            out.append('for(int i=0;i<4;i++)f->e[10].w[i]=32768;')
        elif op=='bflyw' and tail[0] in FORMS:
            a,b,pair=args
            c,d=pair.split(':')
            out.append(f'{{V x={v(a)},y={v(b)};for(int i=0;i<4;i++){{{v(c)}.w[i]=y.w[i]+x.w[i];{v(d)}.w[i]=y.w[i]-x.w[i];}}}}')
        elif op=='load':
            out.append(f'{v(args[1])}=fetch({mem(args[0])});')
        elif op=='store':
            out.append(f'save({mem(args[1])},{v(args[0])});')
        elif op=='storeilm':
            a,b,c=args
            out.append(f'{{uint8_t *p={mem(c)};V x={v(a)},y={v(b)};for(int i=0;i<8;i++)if(!(y.b[i]&1))p[i]=x.b[i];}}')
        elif op=='bsel':
            a,b,c=args
            out.append(f'{v(c)}.q=({v(a)}.q&{v(b)}.q)|({v(c)}.q&~{v(b)}.q);')
        elif op=='pack3216':
            a,b,c=args
            out.append(f'{{V x={v(a)},y={v(b)},z;for(int i=0;i<4;i++){{uint32_t t=i<2?x.l[i]:y.l[i-2];z.w[i]=((t>>8)&0xf800)|((t>>5)&0x7e0)|((t>>3)&31);}}{v(c)}=z;}}')
        elif op=='unpack1632':
            a,pair=args
            b,c=pair.split(':')
            out.append(f'{{V x={v(a)},y,z;for(int i=0;i<4;i++){{uint32_t t=x.w[i];uint32_t p=((t&0xf800)<<8)|((t&0x7e0)<<5)|((t&31)<<3);p|=((p>>5)&0x070007)|((p>>6)&0x0300);if(i<2)y.l[i]=p;else z.l[i-2]=p;}}{v(b)}=y;{v(c)}=z;}}')
        elif op=='pmula':
            a,b,c=args
            out.append(f'{{V x={v(a)},y={v(b)},z;for(int i=0;i<8;i++){{int alpha=x.b[i&4];z.b[i]=!(i&3)?0:alpha==255?y.b[i]:sat(x.b[i]+((alpha*y.b[i])>>8));}}{v(c)}=z;}}')
        elif op=='c2p':
            a,b=args
            out.append(f'{{V x={v(a)},z;z.q=0;for(int j=0;j<8;j++)for(int i=0;i<8;i++)z.b[j]|=((x.b[i]>>(7-j))&1)<<(7-i);{v(b)}=z;}}')
        elif op=='swap' and args==['d0']:
            out.append('f->d[0]=(f->d[0]<<16)|(f->d[0]>>16);')
        elif op=='move.l' and args[0].startswith('#'):
            value=int(args[0][1:].replace('$','0x'),0)
            out.append(f'f->d[{reg(args[1],"d")}]={value}u;')
        elif op in ('move.l','move.w','add.w') and args[0].endswith(')'):
            n=4 if op=='move.l' else 2
            j=reg(args[1],'d')
            expr=f'get{n}({mem(args[0],n)})'
            if op=='add.w':
                expr=f'(f->d[{j}]+{expr})'
            if n==2:
                expr=f'(f->d[{j}]&0xffff0000u)|({expr}&65535u)'
            out.append(f'f->d[{j}]={expr};')
        elif op in ('move.l','move.w') and args[1].endswith(')'):
            n=4 if op=='move.l' else 2
            out.append(f'put{n}({mem(args[1],n)},f->d[{reg(args[0],"d")}]);')
        elif op=='clr.w':
            out.append(f'put2({mem(args[0],2)},0);')
        elif op=='adda.l' and args[1]=='a3' and args[0] in ('d1','80(a1)'):
            if any('a3' in s for s in lines[lines.index(line)+1:]):
                raise ValueError('address reuse')
            adjustment='f->d[1]' if args[0]=='d1' else f'get4({mem(args[0],4)})'
        elif op in ('add.l','eor.l','subq.l','addq.l') and line in ('add.l   d0,d1','eor.l   d2,d3','subq.l  #1,d4','addq.l  #8,a2'):
            if op=='addq.l':
                base,pos=addr[2]
                addr[2]=(base,pos+8)
            else:
                out.append({'add.l':'f->d[1]+=f->d[0];','eor.l':'f->d[3]^=f->d[2];','subq.l':'f->d[4]--;'}[op])
        elif op=='move.l' and args[0].startswith('e'):
            out.append(f'f->d[{reg(args[1],"d")}]={v(args[0])}.l[1];')
        elif op=='vperm':
            mask,a,b,c=args
            if not re.fullmatch(r'#\$[0-9a-f]{1,8}',mask):
                raise ValueError(mask)
            out.append(f'{v(c)}=perm(0x{mask[2:]}u,{v(a)},{v(b)});')
        elif op in ('lsrq','lslq'):
            a,b,c=args
            shift='>>' if op=='lsrq' else '<<'
            out.append(f'{v(c)}.q={v(b)}.q{shift}f->d[{reg(a,"d")}];')
        elif op in WORD or op in BYTE:
            a,b,c=args
            typ,n,expression=('w',4,WORD[op]) if op in WORD else ('b',8,BYTE[op])
            out.append(f'{{V left={v(a)},right={v(b)},z; for(int i=0;i<{n};i++){{uint32_t x=left.{typ}[i],y=right.{typ}[i];z.{typ}[i]={expression};}}{v(c)}=z;}}')
        elif op in BITS:
            a,b,c=args
            out.append(f'{{V x={v(a)},y={v(b)};{v(c)}.q={BITS[op]};}}')
        elif op=='packuswb':
            a,b,c=args
            out.append(f'{{V x={v(a)},y={v(b)},z;for(int i=0;i<4;i++){{z.b[i]=sat((int16_t)x.w[i]);z.b[i+4]=sat((int16_t)y.w[i]);}}{v(c)}=z;}}')
        else:
            raise ValueError(op)
    out.extend(f'f->a[{j}]=input.mem[{base}]+{pos};' for j,(base,pos) in enumerate(addr))
    if adjustment:
        out.append(f'f->a[3]=(uint8_t*)((uintptr_t)f->a[3]+{adjustment});')
    return '\n'.join(out)

FORMS={'e1,e0,e2:e3':'FE098A1D','e3,e2,e12:e13':'FE4BA41D',
       'e5,e0,e12:e13':'FE4D841D','e5,e6,e12:e13':'FE4DE41D'}


def eligible(k,item):
    return item['stage'] in ('reference','project-review') or k in ('FFT-003','FFT-004','FFT-006')


def wrapper(k,src):
    return f"""; Register | role
; A0..A4 | independent 256-byte slices
; D0..D4 | scalars, initially 0..31
; E0..E23 | full 64-bit inputs and outputs
; A5 | frame base after loading the argument
; D2..D7/A2..A6 | preserved, no FP use
        xdef _{k}
_{k}:
        move.l 4(sp),a0
        movem.l d2-d7/a2-a6,-(sp)
        move.l a0,a5
        ori #$800,sr
        movem.l (a5),d0-d4
"""+''.join(f'        load {40+8*i}(a5),e{i}\n' for i in range(24))+''.join(
        f'        lea {232+i*256}(a5),a{i}\n' for i in range(5))+src+'\n'+''.join(
        f'        store e{i},{40+8*i}(a5)\n' for i in range(24))+"""        movem.l d0-d4/a0-a4,(a5)
        movem.l (sp)+,d2-d7/a2-a6
        rts
"""


def build(out,comp):
    out.mkdir(exist_ok=True,parents=True)
    records=load()
    first=json.loads((HERE/'batch.json').read_text())
    scalar=json.loads((HERE/'scalar18.json').read_text())
    code='        section code,code\n'
    h=[]
    rows=[]
    blocked={}
    selected={}
    for k,item in records.items():
        if k not in json.loads((HERE/'more.json').read_text()) or not eligible(k,item) or k in first or k in scalar:
            continue
        src=(DB/item['path']).read_text(encoding='utf8')
        lines=[s.split(';')[0].strip().lower() for s in src.splitlines() if s.split(';')[0].strip()]
        if any('bflyw' in l for l in lines) and not k.startswith('FFT-'):
            raise ValueError(k)
        try:
            model=translate(lines)
        except (ValueError,IndexError) as err:
            blocked[k]=str(err)
            continue
        name='run_'+k.replace('-','_')
        code+=wrapper(name,src)
        h.append(f'extern void {name}(Frame *);\nstatic void ref_{name}(Frame *f){{\n{model}\n}}')
        rows.append(f'{{"{k}",ref_{name},{name}}}')
        selected[k]=item['source']
    h.append('static const struct {const char *name;void (*model)(Frame*);void (*kernel)(Frame*);} tests[]={'+',\n'.join(rows)+'};')
    (out/'vector.h').write_text('\n'.join(h))
    (out/'vector.s').write_text(code)
    (out/'selection.json').write_text(json.dumps(selected,indent=2)+'\n')
    (out/'blocked.json').write_text(json.dumps(blocked,indent=2)+'\n')
    print(len(selected),'models',len(blocked),'untranslated',flush=True)
    asm=comp/'vasm-2.0f/bin/vasmm68k_mot'
    cc=comp/'GCC-6.50-Latest/bin/m68k-amigaos-gcc'
    uart=DB.parent/'Projects/Matrix_Mul'
    for name,f in [('vector',out/'vector.s'),('uart',uart/'uart_asm.s')]:
        subprocess.run([asm,'-quiet','-m68080','-Fhunk','-L',out/(name+'.lst'),
                        '-o',out/(name+'.o'),f],check=True)
    listing=(out/'vector.lst').read_text(errors='replace')
    for opcode in ('48E73F3E','4CDF7CFC','206F0004'):
        if listing.count(opcode)!=len(rows):
            raise ValueError(opcode)
    for line in listing.splitlines():
        if 'bflyw ' in line.lower() and line.startswith('00:'):
            if not any(opcode in line and form in line.lower() for form,opcode in FORMS.items()):
                raise ValueError(line)
    subprocess.run([cc,'-std=gnu99','-Wall','-O2','-m68020','-m68881','-ffast-math',
                    '-fomit-frame-pointer','-noixemul','-I',out,'-I',uart,HERE/'more.c',
                    out/'vector.o',out/'uart.o','-o',out/'RefVector7'],check=True)
    print(digest(out/'RefVector7'))


if __name__=='__main__':
    build(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve())
