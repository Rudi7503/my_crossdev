; MEM-903 - MP2: Q16 to Q12 conversion and store
; Uses: a0, a1, a2, d0 (four samples)
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.l  (a0)+,d0
        move.l  d0,(a2)+
        move.l  (a0)+,d0
        move.l  d0,(a2)+
        move.l  (a0)+,d0
        move.l  d0,(a2)+
        move.l  (a0)+,d0
        move.l  d0,(a2)+
        move.l  -16(a2),d0
        asr.l   #4,d0
        move.w  d0,(a1)+
        move.l  -12(a2),d0
        asr.l   #4,d0
        move.w  d0,(a1)+
        move.l  -8(a2),d0
        asr.l   #4,d0
        move.w  d0,(a1)+
        move.l  -4(a2),d0
        asr.l   #4,d0
        move.w  d0,(a1)+
