; Ringposition und Butterfly-Ausschnitt, Byteindex in d0
; Uses: d0-d3,a0-a4,e0-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.l  #2047,d2
        load    0(a0),e8
        subi.l  #128,d0
        load    56(a0),e9
        and.l   d2,d0
        vperm   #$67452301,e9,e9,e9
        paddw   e9,e8,e4
        lea     (a2,d0.l),a4
        psubw   e9,e8,e0
        load    8(a0),e8
        move.l  d0,d3
        load    48(a0),e9
        addi.l  #768,d3
        vperm   #$67452301,e9,e9,e9
        paddw   e9,e8,e5
        and.l   d2,d3
        psubw   e9,e8,e1
        load    16(a0),e8
        move.l  #192,d1
