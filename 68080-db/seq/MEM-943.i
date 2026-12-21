; IMDCT36 zwei Taps, zweiten aufrunden
; Uses: a0,a1,a3,e0-e6,e8-e12
; MUST NOT touch: d5, d6, d7, a5, a6, a7
; a1 bleibt beim Start des Eingangs, a0 liest 80 Byte aus a3.
            movea.l a3,a0
            load    (a1),e6
            vperm   #$01010101,e6,e6,e0
            pmulh   (a0)+,e0,e1
            paddw   e1,e8,e8
            pmulh   (a0)+,e0,e2
            paddw   e2,e9,e9
            pmulh   (a0)+,e0,e3
            paddw   e3,e10,e10
            pmulh   (a0)+,e0,e4
            paddw   e4,e11,e11
            pmulh   (a0)+,e0,e5
            paddw   e5,e12,e12

            ; Ungerader Tap: Tabelle enthaelt -c. Subtraktion rundet nach oben.
            vperm   #$23232323,e6,e6,e0
            pmulh   (a0)+,e0,e1
            psubw   e1,e8,e8
            pmulh   (a0)+,e0,e2
            psubw   e2,e9,e9
            pmulh   (a0)+,e0,e3
            psubw   e3,e10,e10
            pmulh   (a0)+,e0,e4
            psubw   e4,e11,e11
            pmulh   (a0)+,e0,e5
            psubw   e5,e12,e12
