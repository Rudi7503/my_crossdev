; A6000 window, eight independent sums
; Uses: a0,a4,e0-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
            load    (a0),e0
            load    8(a0),e1
            load    16(a0),e2
            load    24(a0),e3
            pmulh   (a4),e0,e4
            pmulh   8(a4),e1,e5
            pmulh   16(a4),e2,e6
            pmulh   24(a4),e3,e7
            paddw   e4,e8,e8
            paddw   e5,e9,e9
            paddw   e6,e10,e10
            paddw   e7,e11,e11
            load    32(a0),e0
            load    40(a0),e1
            load    48(a0),e2
            load    56(a0),e3
            pmulh   32(a4),e0,e4
            pmulh   40(a4),e1,e5
            pmulh   48(a4),e2,e6
            pmulh   56(a4),e3,e7
            paddw   e4,e12,e12
            paddw   e5,e13,e13
            paddw   e6,e14,e14
            paddw   e7,e15,e15
