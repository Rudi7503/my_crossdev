        ifnd FILL_MAC
FILL_MAC equ 1
RUN_FILL macro
        lea scratch_a,a0
        lea scratch_b,a1
        moveq #31,d1
        load (a0),e0
        load 8(a0),e1
.loop\@:
        store e0,(a1)+
        store e1,(a1)+
        store e0,(a1)+
        store e1,(a1)+
        store e0,(a1)+
        store e1,(a1)+
        store e0,(a1)+
        store e1,(a1)+
        store e0,(a1)+
        store e1,(a1)+
        store e0,(a1)+
        store e1,(a1)+
        store e0,(a1)+
        store e1,(a1)+
        store e0,(a1)+
        store e1,(a1)+
        dbra d1,.loop\@
        endm
        endif
        RUN_FILL
