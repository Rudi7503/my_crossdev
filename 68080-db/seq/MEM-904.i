; MEM-904 - MP2: direct Q12 store
; Uses: a0, a1, d0 (four samples)
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.l  (a0)+,d0
        asr.l   #4,d0
        move.w  d0,(a1)+
        move.l  (a0)+,d0
        asr.l   #4,d0
        move.w  d0,(a1)+
        move.l  (a0)+,d0
        asr.l   #4,d0
        move.w  d0,(a1)+
        move.l  (a0)+,d0
        asr.l   #4,d0
        move.w  d0,(a1)+
