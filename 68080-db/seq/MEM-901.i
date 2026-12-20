; MEM-901 - MP2: interleaved channel clears
; Uses: a0, a1, e0 (32 bytes per channel)
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        peor    e0,e0,e0
        store   e0,(a0)+
        store   e0,(a1)+
        store   e0,(a0)+
        store   e0,(a1)+
        store   e0,(a0)+
        store   e0,(a1)+
        store   e0,(a0)+
        store   e0,(a1)+
