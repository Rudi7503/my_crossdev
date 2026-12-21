; IMDCT36, erster Tap mit Nullsummen
; Uses: a0-a2,e0-e12
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        movea.l a1,a0
        peor    e8,e8,e8            ; c0[0..3]
        peor    e9,e9,e9            ; c0[4..7]
        peor    e10,e10,e10         ; c1[0..3]
        peor    e11,e11,e11         ; c1[4..7]
        peor    e12,e12,e12         ; {c0[8], c1[8], 0, 0}
        load    (a2),e6
        vperm   #$01010101,e6,e6,e0
        pmulh   (a0)+,e0,e1
        paddw   e1,e8,e8
        pmulh   (a0)+,e0,e2
        paddw   e2,e9,e9
        pmulh   (a0)+,e0,e3
        paddw   e3,e10,e10
        pmulh   (a0)+,e0,e4
        paddw   e4,e11,e11
        pmulh   (a0)+,e0,e5
        paddw   e5,e12,e12
