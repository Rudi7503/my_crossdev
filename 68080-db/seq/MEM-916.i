; MP2 Q16 extraction, double numerator and signed 64-bit product
; Uses: a0,a1,d0-d3
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.l  #715827882,d2
        moveq   #18,d3
        moveq   #0,d0
        move.b  (a0)+,d0
        andi.l  #3,d0
        subq.l  #1,d0
        add.l   d0,d0
        muls.l  d2,d1:d0
        lsr.l   #8,d0
        lsr.l   #6,d0
        lsl.l   d3,d1
        or.l    d1,d0
        move.l  d0,(a1)+
        moveq   #0,d0
        move.b  (a0)+,d0
        andi.l  #3,d0
        subq.l  #1,d0
        add.l   d0,d0
        muls.l  d2,d1:d0
        lsr.l   #8,d0
        lsr.l   #6,d0
        lsl.l   d3,d1
        or.l    d1,d0
        move.l  d0,(a1)+
        moveq   #0,d0
        move.b  (a0)+,d0
        andi.l  #3,d0
        subq.l  #1,d0
        add.l   d0,d0
        muls.l  d2,d1:d0
        lsr.l   #8,d0
        lsr.l   #6,d0
        lsl.l   d3,d1
        or.l    d1,d0
        move.l  d0,(a1)+
