; 8 signed high products per lane, two independent sums
; Uses: a0,a1,e0-e4
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        load    (a0)+,e0
        pmulh   (a1)+,e0,e2
        load    (a0)+,e0
        pmulh   (a1)+,e0,e3
        load    (a0)+,e0
        pmulh   (a1)+,e0,e1
        paddw   e1,e2,e2
        load    (a0)+,e0
        pmulh   (a1)+,e0,e1
        paddw   e1,e3,e3
        load    (a0)+,e0
        pmulh   (a1)+,e0,e1
        paddw   e1,e2,e2
        load    (a0)+,e0
        pmulh   (a1)+,e0,e1
        paddw   e1,e3,e3
        load    (a0)+,e0
        pmulh   (a1)+,e0,e1
        paddw   e1,e2,e2
        load    (a0)+,e0
        pmulh   (a1)+,e0,e1
        paddw   e1,e3,e3
        paddw   e3,e2,e2
