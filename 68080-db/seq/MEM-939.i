; MP3 short pair x=-2, y=+1. Straight-line old path, two signs, no branches.
; Uses: d0-d4,a1
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.w  #$4210,d3
        move.l  #$08000000,d1
        move.w  d3,d2
        moveq   #12,d0
        lsr.w   d0,d2
        add.l   d2,d4
        lsl.l   d2,d1
        move.w  d3,d0
        lsr.w   #8,d0
        andi.l  #15,d0
        lsr.w   #4,d3
        andi.l  #15,d3
        neg.l   d0
        add.l   d1,d1
        addq.l  #1,d4
        move.l  d0,(a1)+
        addq.l  #1,d4
        move.l  d3,(a1)+
