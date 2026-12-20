; Core 12900: 16 lane products plus vector addition, two memory streams
; Uses: d0,d1,d2,d3,a0,a1,a2,a3,a4,ACC0,ACC1,e0-e7
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        movea.l a1,a0            ; reset MAC stream (64 bytes max)
        movea.l a3,a2            ; reset second stream
        load    (a4),e0
        load    8(a4),e1
        load    (a0)+,e0
        load    (a0)+,e1
        load    (a0)+,e2
        load    (a0)+,e3
        pmulh   (a2)+,e0,e4
        pmulh   (a2)+,e1,e5
        pmulh   (a2)+,e2,e6
        pmulh   (a2)+,e3,e7
        paddw   e4,e0,e0
        paddw   e5,e1,e1
        paddw   e6,e2,e2
        paddw   e7,e3,e3
        dc.w    $4E7A,$081C      ; read and clear ACC0
        dc.w    $4E7A,$181D      ; read and clear ACC1
