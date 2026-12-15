        ifnd LAMP_MAC
LAMP_MAC equ 1
LAMP_RUN macro
        lea scratch_a,a1
        lea scratch_b,a0
        moveq #32,d0
.loop\@:
        unpack1632 (a1),e8:e9
        pmula (a0)+,e8,e8
        pmula (a0)+,e9,e9
        pack3216 e8,e9,(a1)+
        subq.l #1,d0
        bne.s .loop\@
        endm
        endif
        LAMP_RUN
