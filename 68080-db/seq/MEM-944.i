; MP2/MP3: Q14-Teilsumme auf +/-4096 begrenzen und auf Q16 bringen.
; Uses: a0,a1,e1-e3,e8-e15
; MUST NOT touch: d5, d6, d7, a5, a6, a7
; Scratch statt Konstanten. Nur Kosten der Befehlsfolge, kein PCM-Test.
            movea.l a1,a0
            load    (a0)+,e1            ; obere Grenze
            load    (a0)+,e2            ; untere Grenze
            load    (a0),e3             ; Faktor

            pminsw  e1,e8,e8
            pminsw  e1,e9,e9
            pminsw  e1,e10,e10
            pminsw  e1,e11,e11
            pminsw  e1,e12,e12
            pminsw  e1,e13,e13
            pminsw  e1,e14,e14
            pminsw  e1,e15,e15

            pmaxsw  e2,e8,e8
            pmaxsw  e2,e9,e9
            pmaxsw  e2,e10,e10
            pmaxsw  e2,e11,e11
            pmaxsw  e2,e12,e12
            pmaxsw  e2,e13,e13
            pmaxsw  e2,e14,e14
            pmaxsw  e2,e15,e15

            ; Q14 -> Q16. Erst begrenzen, dann ohne Ueberlauf vervierfachen.
            dc.w    $fecb,$001b         ; mullw e3,e8,e8
            dc.w    $fecb,$111b         ; mullw e3,e9,e9
            dc.w    $fecb,$221b         ; mullw e3,e10,e10
            dc.w    $fecb,$331b         ; mullw e3,e11,e11
            dc.w    $fecb,$441b         ; mullw e3,e12,e12
            dc.w    $fecb,$551b         ; mullw e3,e13,e13
            dc.w    $fecb,$661b         ; mullw e3,e14,e14
            dc.w    $fecb,$771b         ; mullw e3,e15,e15
