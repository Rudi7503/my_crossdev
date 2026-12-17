; HUR-120 - 640-pixel RGB565 lamp row, LAMP160-BNE
; Uses: d0, a0, a1, e8, e9. MUST NOT touch: d5, d6, d7, a5, a6, a7
        ifnd LAMP4_MAC
LAMP4_MAC equ 1
LAMP4_RUN macro
        lea scratch_a,a1
        lea scratch_b,a0
        move.l #160,d0
.loop\@:
        unpack1632 (a1),e8:e9
        pmula (a0)+,e8,e8
        pmula (a0)+,e9,e9
        pack3216 e8,e9,(a1)+
        subq.l #1,d0
        bne.s .loop\@
        endm
        endif
        LAMP4_RUN
