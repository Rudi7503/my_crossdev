; MP3 short pair x=-2, y=+1. Straight-line signed prefix, no branches.
; Uses: d0-d4,a1
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.w  #$fe16,d3
        move.l  #$08000000,d1
        moveq   #15,d2
        and.w   d3,d2
        add.l   d2,d4
        move.w  d3,d0
        asr.w   #8,d0
        ext.l   d0
        asr.b   #4,d3
        extb.l  d3
        move.l  d0,(a1)+
        move.l  d3,(a1)+
