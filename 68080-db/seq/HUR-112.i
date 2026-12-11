; seq/HUR-112.i - TileCache Slot-Check Original (64 Slots: sequentielles cmp.w + swap + cmp.w)
; Uses: d0-d4, a0-a4. MUST NOT touch: d5, d6, d7, a5, a6, a7
; a0 = Slot-Tabelle (64 x 4 Byte = 256 Byte)
        ifnd    HUR112_MAC
HUR112_MAC equ 1
HUR112_BODY macro
        lea     (a0),a1                 ; a1 = Slot-Array
        move.l  #$12345678,d0           ; gesuchter 32-Bit Tile-Key
        move.l  d0,d1
        swap    d1                      ; d1.w = High-Word, d0.w = Low-Word
        moveq   #63,d2                  ; 64 Slots pruefen
        moveq   #0,d3                   ; Treffer-Zaehler
.lp_112\@:
        move.l  (a1)+,d4
        cmp.w   d0,d4
        bne.s   .nx_112\@
        swap    d4
        cmp.w   d1,d4
        bne.s   .nx_112\@
        addq.l  #1,d3
.nx_112\@:
        dbra    d2,.lp_112\@
        move.l  d3,d0
        endm
        endif
        HUR112_BODY
