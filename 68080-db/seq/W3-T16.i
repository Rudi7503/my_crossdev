        ifnd W2_MAC
W2_MAC equ 1
W2_RUN macro
        lea scratch_a,a2
        lea scratch_b,a3
        lea scratch_c,a4
        moveq #64,d2
        moveq #96,d1
        moveq #8,d0
.loop\@:
        touch (a2,d2.w)
        touch (a6,d2.w)
        touch (a2,d1.w)
        touch (a6,d1.w)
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
        paddusb (a4)+,e8,e8
        paddusb (a4)+,e9,e9
        paddusb (a4)+,e10,e10
        paddusb (a4)+,e11,e11
        paddusb (a4)+,e12,e12
        paddusb (a4)+,e13,e13
        paddusb (a4)+,e14,e14
        paddusb (a4)+,e15,e15
        pack3216 e8,e9,(a3)+
        pack3216 e10,e11,(a3)+
        pack3216 e12,e13,(a3)+
        pack3216 e14,e15,(a3)+
        subq.l #1,d0
        bne.b .loop\@
        endm
        endif
        W2_RUN
