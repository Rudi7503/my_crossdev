        ifnd LAMP_MAC
LAMP_MAC equ 1
LAMP_RUN macro
        lea scratch_a,a1
        lea scratch_b,a0
        load .mask\@(pc),e1
        moveq #16,d0
        moveq #1,d1
.loop\@:
        load (a1),e4
        load 8(a1),e5
        lsrq d1,e4,e4
        lsrq d1,e5,e5
        pand e1,e4,e4
        pand e1,e5,e5
        store e4,(a1)+
        store e5,(a1)+
        subq.l #1,d0
        bne.s .loop\@
        bra.s .done\@
.mask\@: dc.w $7bef,$7bef,$7bef,$7bef
.done\@:
        endm
        endif
        LAMP_RUN
