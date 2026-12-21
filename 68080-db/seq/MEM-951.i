; Fenster wie MEM-938, je zwei LOAD, zwei PMULH, zwei PADDW.
; Uses: d1-d3,a0-a4,e0-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        movea.l a1,a0
        movea.l a3,a4
        move.l  #2047,d2
        move.l  #192,d1
        load    (a0)+,e0
        add.l   d1,d3
        load    (a0)+,e1
        pmulh   (a4)+,e0,e4
        pmulh   (a4)+,e1,e5
        paddw   e4,e8,e8
        paddw   e5,e9,e9
        load    (a0)+,e0
        and.l   d2,d3
        load    (a0)+,e1
        pmulh   (a4)+,e0,e4
        pmulh   (a4)+,e1,e5
        paddw   e4,e10,e10
        paddw   e5,e11,e11
        load    (a0)+,e0
        load    (a0)+,e1
        pmulh   (a4)+,e0,e4
        pmulh   (a4)+,e1,e5
        paddw   e4,e12,e12
        paddw   e5,e13,e13
        load    (a0)+,e0
        load    (a0)+,e1
        pmulh   (a4)+,e0,e4
        lea     (a2,d3.l),a0
        pmulh   (a4)+,e1,e5
        paddw   e4,e14,e14
        paddw   e5,e15,e15
