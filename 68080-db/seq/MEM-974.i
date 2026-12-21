; DCT32 obere Butterfly-Gruppen, vorher. Eingabe a0, e4/e5.
; Uses: a0,e2-e9,e12-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
            load    16(a0),e8
            load    40(a0),e9
            vperm   #$67452301,e9,e9,e9
            paddw   e9,e8,e6
            psubw   e9,e8,e2
            load    24(a0),e8
            load    32(a0),e9
            vperm   #$67452301,e9,e9,e9
            paddw   e9,e8,e7
            psubw   e9,e8,e3
            vperm   #$67452301,e7,e7,e7
            paddw   e7,e4,e12
            psubw   e7,e4,e14
            vperm   #$67452301,e6,e6,e6
            paddw   e6,e5,e13
            psubw   e6,e5,e15
