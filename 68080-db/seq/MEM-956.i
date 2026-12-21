; Ringposition und Butterfly-Ausschnitt, Wortindex in Scratch
; Uses: d0-d3,a0-a4,e0-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.l  #2047,d2
        move.l  64(a1),d0
        subi.l  #64,d0
        andi.l  #1023,d0
        move.l  d0,64(a1)
        load    0(a0),e8
        load    56(a0),e9
        vperm   #$67452301,e9,e9,e9
        paddw   e9,e8,e4
        psubw   e9,e8,e0
        load    8(a0),e8
        load    48(a0),e9
        vperm   #$67452301,e9,e9,e9
        paddw   e9,e8,e5
        psubw   e9,e8,e1
        load    16(a0),e8
        move.l  64(a1),d0
        add.l   d0,d0
        lea     (a2,d0.l),a4
        addi.l  #768,d0
        and.l   d2,d0
        move.l  d0,d3
        move.l  #192,d1
