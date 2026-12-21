; MP2 nine-bit index into a hot four-byte row. Timing only, dummy data.
; Uses: d0-d2 outputs, d3 bits remaining, d4 input then index, a0 row, a1 base
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.l  #$0000b671,d4
        moveq   #16,d3
        subi.l  #9,d3
        lsr.l   d3,d4
        andi.l  #511,d4
        lea     (a1,d4.l*4),a0
        move.b  (a0),d0
        extb.l  d0
        move.b  1(a0),d1
        extb.l  d1
        move.b  2(a0),d2
        extb.l  d2
