; IMDCT36, erster Tap direkt in die Summen
; Uses: a0-a2,e0-e12
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        movea.l a1,a0
        load    (a2),e6
        vperm   #$01010101,e6,e6,e0
        pmulh   (a0)+,e0,e8
        pmulh   (a0)+,e0,e9
        pmulh   (a0)+,e0,e10
        pmulh   (a0)+,e0,e11
        pmulh   (a0)+,e0,e12
