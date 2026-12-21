; MP3 count1: offset and length to four output words (32 bit).
; Uses: d2-d4,a0,a1,a4,e0,e1
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.w  #$0281,d3
        moveq   #15,d2
        and.w   d3,d2
        add.l   d2,d4
        andi.w  #$fff0,d3
        lea     (a4,d3.w),a0
        load    (a0)+,e0
        load    (a0),e1
        store   e0,(a1)+
        store   e1,(a1)+
