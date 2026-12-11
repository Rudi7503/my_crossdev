; seq/HUR-113.i - TileCache Slot-Check Optimiert (64 Slots: direkter 32-Bit cmp.l)
; Uses: d0-d4, a0-a4. MUST NOT touch: d5, d6, d7, a5, a6, a7
; a0 = Slot-Tabelle (64 x 4 Byte = 256 Byte)
        ifnd    HUR113_MAC
HUR113_MAC equ 1
HUR113_BODY macro
        lea     (a0),a1                 ; a1 = Slot-Array
        move.l  #$12345678,d0           ; gesuchter 32-Bit Tile-Key
        moveq   #63,d2                  ; 64 Slots pruefen
        moveq   #0,d3                   ; Treffer-Zaehler
.lp_113\@:
        cmp.l   (a1)+,d0
        bne.s   .nx_113\@
        addq.l  #1,d3
.nx_113\@:
        dbra    d2,.lp_113\@
        move.l  d3,d0
        endm
        endif
        HUR113_BODY
