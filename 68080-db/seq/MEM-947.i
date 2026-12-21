; IMDCT36: sechs Werte, ohne Schleifensteuerung und Rueckfall.
; Uses: d0-d4,a0-a3. a2 = Quelle, a3 = Ziel, beide unveraendert.
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        movea.l a2,a0
        movea.l a3,a1
        moveq   #0,d4
        move.l  #16384,d0
        move.l  (a0)+,d3
        move.l  (a0)+,d2
        asr.l   #4,d3
        asr.l   #4,d2
        move.w  d3,(a1)+
        move.w  d2,(a1)+
        add.l   d0,d3
        add.l   d0,d2
        or.l    d3,d4
        or.l    d2,d4
        move.l  (a0)+,d3
        move.l  (a0)+,d2
        asr.l   #4,d3
        asr.l   #4,d2
        move.w  d3,(a1)+
        move.w  d2,(a1)+
        add.l   d0,d3
        add.l   d0,d2
        or.l    d3,d4
        or.l    d2,d4
        move.l  (a0)+,d3
        move.l  (a0)+,d2
        asr.l   #4,d3
        asr.l   #4,d2
        move.w  d3,(a1)+
        move.w  d2,(a1)+
        add.l   d0,d3
        add.l   d0,d2
        or.l    d3,d4
        or.l    d2,d4
        cmpi.l  #32768,d4
