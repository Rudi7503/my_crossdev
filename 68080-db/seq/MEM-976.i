; MP2 ungrouped 3-bit triplet, enough bits already buffered.
; Uses: d0-d2 outputs, d3 bits remaining, d4 packed input
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.l  #$0000b671,d4
        moveq   #16,d3
        subq.l  #3,d3
        move.l  d4,d0
        lsr.l   d3,d0
        andi.l  #7,d0
        subq.l  #3,d0
        subq.l  #3,d3
        move.l  d4,d1
        lsr.l   d3,d1
        andi.l  #7,d1
        subq.l  #3,d1
        subq.l  #3,d3
        move.l  d4,d2
        lsr.l   d3,d2
        andi.l  #7,d2
        subq.l  #3,d2
