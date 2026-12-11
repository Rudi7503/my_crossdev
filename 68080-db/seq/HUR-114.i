; seq/HUR-114.i - 13x16 Masked Sprite Blit Skalar (Colorkey $F81F Pixel-fuer-Pixel)
; Uses: d0-d4, a0-a4. MUST NOT touch: d5, d6, d7, a5, a6, a7
; a0 = Quelle (13x16 RGB565, Pitch 26), a1 = Ziel (640x480 Pitch 1280)
        ifnd    HUR114_MAC
HUR114_MAC equ 1
HUR114_BODY macro
        lea     (a0),a2                 ; Quelle
        lea     (a1),a3                 ; Ziel
        move.w  #$F81F,d4               ; Colorkey
        moveq   #15,d3                  ; 16 Zeilen
.row_114\@:
        moveq   #12,d2                  ; 13 Pixel
        movea.l a3,a4
.col_114\@:
        move.w  (a2)+,d0
        cmp.w   d4,d0
        beq.s   .sk_114\@
        move.w  d0,(a4)
.sk_114\@:
        addq.l  #2,a4
        dbra    d2,.col_114\@
        lea     1280(a3),a3             ; naechste Zielzeile
        dbra    d3,.row_114\@
        endm
        endif
        HUR114_BODY
