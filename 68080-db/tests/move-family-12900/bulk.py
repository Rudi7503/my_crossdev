from pathlib import Path as P
h=P('../../harness-v6.asm').read_text()
s="""        section code,code
        xdef _bulk
; a0 source, a1 destination, d1 inner counter, d0 mode, a2 entry
_bulk:
        move.l 4(sp),a0
        move.l 8(sp),a1
        move.l 12(sp),d0
        movem.l d2-d7/a2-a6,-(sp)
        lea .tab(pc),a2
        move.l (a2,d0.l*4),a2
        jsr (a2)
        movem.l (sp)+,d2-d7/a2-a6
        rts
.tab:   dc.l .k0,.k1,.k2,.k3,.k4,.k5,.k6,.k7,.k8
"""
for k in range(9):
 n=k%3
 v=0x4400+(n<<12)
 w=[8,16,16][n]
 header=f'        moveq #{4096//w//8-1},d1\n'
 if k<6:
  if k<3:
   body=f'        dc.w $0ed8,${v+25:04x}\n'
  else:
   header+=f'        dc.w $0ed0,${v+64:04x}\n'
   body=f'        dc.w $0ec0,${v+256+25:04x}\n'
  instr=header+'.loop@:\n'+body*8+'        dbra d1,.loop@\n'
  name='MF-'+('M' if k<3 else 'R')+str([8,16,32][n])
  seq=r"""        ifnd MF_MAC
MF_MAC equ 1
RUN_MF macro
        lea scratch_a,a0
        lea scratch_b,a1
"""+instr.replace('@',chr(92)+'@')+"""        endm
        endif
        RUN_MF"""
  P(name+'.i').write_text(seq)
  P(name+'.asm').write_text(h.replace('; @@INCLUDE_SEQ@@',seq).replace('@@ID@@',name))
 else:
  instr=''.join(f'        dc.w $0ed8,${v+r//8*64+r%8:04x}\n' for r in range(32))
  instr+=''.join(f'        dc.w ${0xec0+r%8:04x},${v+r//8*256+25:04x}\n' for r in range(32))
 s+=f'.k{k}:\n'+instr.replace('@',str(k))+'        rts\n'
P('bulk.s').write_text(s)
