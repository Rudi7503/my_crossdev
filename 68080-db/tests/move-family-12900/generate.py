from pathlib import Path as P
s="""        section code,code
        xdef _alias
; a0 source A/B separated by 64, a1 sole output, a2 first write
; a3 second write, a4 read, d0-d1 table offsets, a5 table base
_alias:
        move.l 4(sp),a0
        move.l 8(sp),a1
        move.l 12(sp),d0
        move.l 16(sp),d1
        movem.l d2-d7/a2-a6,-(sp)
        lea .load(pc),a5
        move.l (a5,d0.l*4),a2
        move.l (a5,d1.l*4),a3
        lea .save(pc),a5
        move.l (a5,d0.l*4),a4
        jsr (a2)
        lea 64(a0),a0
        jsr (a3)
        jsr (a4)
        movem.l (sp)+,d2-d7/a2-a6
        rts
"""
for label,t in [('load','l'),('save','s')]:
 s+='.'+label+':\n'
 for i in range(128):s+=f'        dc.l .{t}{i}\n'
 for i in range(128):
  k,r=divmod(i,32)
  if k==3:
   reg='d'+str(r) if r<8 else 'e'+str(r-8)
   op='load (a0),'+reg if t=='l' else f'store {reg},(a1)'
  else:
   v=0x4400+(k<<12)
   op=f'dc.w $0ed0,${v+64*(r//8)+(r%8):04x}' if t=='l' else f'dc.w ${0xec0+r%8:04x},${v+256*(r//8)+17:04x}'
  s+=f'.{t}{i}:  {op}\n        rts\n'
P('alias.s').write_text(s)
