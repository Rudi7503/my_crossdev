        ifnd W5_MAC
W5_MAC equ 1
RUN_W5 macro
        lea scratch_a,a0
        lea scratch_b,a1
        lea scratch_c,a2
        moveq #15,d0
.loop\@:
        load (a1)+,e8
        load (a1)+,e9
        load (a1)+,e10
        load (a1)+,e11
        paddusb e8,e8,e8
        paddusb e9,e9,e9
        paddusb e10,e10,e10
        paddusb e11,e11,e11
        paddusb (a0)+,e8,e8
        paddusb (a0)+,e9,e9
        paddusb (a0)+,e10,e10
        paddusb (a0)+,e11,e11
        store e8,(a2)+
        store e9,(a2)+
        store e10,(a2)+
        store e11,(a2)+
        dbra d0,.loop\@
        endm
        endif
        RUN_W5
