; ADPCM 4-bit signed delta, eight updates with a hot row
; Uses: d0 code, d1 step index, d2 accumulator, d3/d4 scratch, a1 table
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        moveq   #5,d0
        moveq   #1,d1
        moveq   #0,d2
        rept    8
        move.w  d1,d4
        lsl.w   #4,d4
        add.w   d0,d4
        add.l   (a1,d4.w*4),d2
        endr
