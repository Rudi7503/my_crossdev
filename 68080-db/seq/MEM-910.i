; A6000 DCT odd, four products
; Uses: a0,a1,e0-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
            load    (a1)+,e0
            vperm   #$01010101,e0,e0,e5
            pmulh   (a0)+,e5,e1
            pmulh   (a0)+,e5,e2
            pmulh   (a0)+,e5,e3
            pmulh   (a0)+,e5,e4
            paddw   e1,e12,e12
            paddw   e2,e13,e13
            paddw   e3,e14,e14
            paddw   e4,e15,e15
