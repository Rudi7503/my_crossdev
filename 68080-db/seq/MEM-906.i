; MP3 tail clear: 8 coefficients, unrolled stores only
; Uses: a1, e0
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        peor    e0,e0,e0
        store   e0,(a1)+
        store   e0,(a1)+
        store   e0,(a1)+
        store   e0,(a1)+
