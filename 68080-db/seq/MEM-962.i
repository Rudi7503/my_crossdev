; Q16 Tap 5 mit PCM-Fortschaltung mit Stride in d1, Variante 962
; Uses: d1,a0-a4,e0-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        movea.l a1,a0
        movea.l a1,a4
        movea.l a1,a2
        movea.l a1,a3
        load    (a0)+,e0
        lea     64(a2),a2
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
        movea.l a3,a0
        pmulh   (a4)+,e1,e5
        pmulh   (a4)+,e2,e6
        pmulh   (a4)+,e3,e7
        paddw   e4,e12,e12
        adda.l  d1,a3
        paddw   e5,e13,e13
        paddw   e6,e14,e14
        paddw   e7,e15,e15
