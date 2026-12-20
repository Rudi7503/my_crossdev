; A6000 Core 12900: MACL / AMMX scheduling, 16 operations per stream, four vector destinations
; Uses: d0,d1,d2,d3,a0,a1,a2,a3,a4,ACC0,ACC1,e0-e7
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        movea.l a1,a0            ; reset MAC stream (64 bytes max)
        movea.l a3,a2            ; reset second MAC stream
        load    (a4),e0
        load    8(a4),e1
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e4
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e5
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e6
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e7
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e4
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e5
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e6
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e7
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e4
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e5
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e6
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e7
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e4
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e5
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e6
        dc.w    $4C18,$3020      ; MACL (a0)+,d3,ACC0
        pmulh   (a4),e1,e7
        dc.w    $4E7A,$081C      ; read and clear ACC0
        dc.w    $4E7A,$181D      ; read and clear ACC1
