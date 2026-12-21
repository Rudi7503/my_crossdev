; Vergleich mit MEM-938, identischer Prolog. Ein vorberechneter
; Zeiger ersetzt ADD/AND/LEA. Scratchwert wird nie dereferenziert.
; Uses: d1,d2,d3,a0,a1,a2,a3,a4,e0-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        movea.l a1,a0
        movea.l a3,a4
        move.l  #2047,d2
        move.l  #192,d1
            load    (a0)+,e0
            load    (a0)+,e1
            load    (a0)+,e2
            load    (a0)+,e3
            pmulh   (a4)+,e0,e4
            pmulh   (a4)+,e1,e5
            pmulh   (a4)+,e2,e6
            pmulh   (a4)+,e3,e7
            paddw   e4,e8,e8
            paddw   e5,e9,e9
            paddw   e6,e10,e10
            paddw   e7,e11,e11
            load    (a0)+,e0
            load    (a0)+,e1
            load    (a0)+,e2
            load    (a0)+,e3
            pmulh   (a4)+,e0,e4
        movea.l 64(a2),a0
            pmulh   (a4)+,e1,e5
            pmulh   (a4)+,e2,e6
            pmulh   (a4)+,e3,e7
            paddw   e4,e12,e12
            paddw   e5,e13,e13
            paddw   e6,e14,e14
            paddw   e7,e15,e15
