        ifnd W2_MAC
W2_MAC equ 1
W2_RUN macro
        lea scratch_a,a2
        lea scratch_b,a3
        lea scratch_c,a4
        moveq #16,d0
.loop\@:
        unpack1632 (a3),e8:e9
        unpack1632 8(a3),e10:e11
        pavgb (a2)+,e8,e8
        pavgb (a2)+,e9,e9
        pavgb (a2)+,e10,e10
        pavgb (a2)+,e11,e11
        paddusb (a4)+,e8,e8
        paddusb (a4)+,e9,e9
        paddusb (a4)+,e10,e10
        paddusb (a4)+,e11,e11
        pack3216 e8,e9,(a3)+
        pack3216 e10,e11,(a3)+
        subq.l #1,d0
        bne.b .loop\@
        endm
        endif
        W2_RUN
