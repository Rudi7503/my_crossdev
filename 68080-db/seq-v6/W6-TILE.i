        ifnd W6_MAC
W6_MAC equ 1
W6_RUN macro
        lea scratch_a,a0
        lea scratch_b,a1
        moveq #6,d2
.c1\@:
        moveq #20,d1
.r1\@:
        move.l a0,a2
        move.l a1,a3
        moveq #1,d0
.l1\@:
        unpack1632 (a3),e8:e9
        unpack1632 8(a3),e10:e11
        unpack1632 16(a3),e12:e13
        unpack1632 24(a3),e14:e15
        pavgb (a2)+,e8,e8
        pavgb (a2)+,e9,e9
        pavgb (a2)+,e10,e10
        pavgb (a2)+,e11,e11
        pavgb (a2)+,e12,e12
        pavgb (a2)+,e13,e13
        pavgb (a2)+,e14,e14
        pavgb (a2)+,e15,e15
        pack3216 e8,e9,(a3)+
        pack3216 e10,e11,(a3)+
        pack3216 e12,e13,(a3)+
        pack3216 e14,e15,(a3)+
        subq.l #1,d0
        bne .l1\@
        unpack1632 (a3),e8:e9
        pavgb (a2)+,e8,e8
        pavgb (a2)+,e9,e9
        pack3216 e8,e9,(a3)+
        lea 512(a0),a0
        lea 1280(a1),a1
        subq.l #1,d1
        bne .r1\@
        lea -10160(a0),a0
        lea -25560(a1),a1
        subq.l #1,d2
        bne .c1\@
        endm
        endif
        W6_RUN
