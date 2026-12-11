; seq/HUR-115.i - 13x16 Masked Sprite Blit AMMX storeilm (16 Zeilen, 13 Pixel/Zeile)
; Uses: d0-d4, a0-a4, e0-e4. MUST NOT touch: d5, d6, d7, a5, a6, a7
; a0 = Quelle (Pitch 26), a1 = Ziel (Pitch 1280), a2 = TailMask
        ifnd    HUR115_MAC
HUR115_MAC equ 1
HUR115_BODY macro
        lea     (a0),a3                 ; Quelle
        lea     (a1),a4                 ; Ziel
        move.l  #$F81F,d0
        vperm   #$67676767,d0,d0,e0     ; e0 = Colorkey $F81F in allen 4 Words
        move.l  #$FFFFFFFF,d0
        moveq   #0,d1
        vperm   #$00004567,d0,d1,e4     ; e4 = 1-Pixel Maske fuer Pixel #13 ($FFFF000000000000)
        moveq   #15,d3                  ; 16 Zeilen
.row_115\@:
        load    (a3),e1                 ; Pixel 0..3
        load    8(a3),e2                ; Pixel 4..7
        load    16(a3),e3               ; Pixel 8..11
        storeilm e1,e0,(a4)
        storeilm e2,e0,8(a4)
        storeilm e3,e0,16(a4)
        load    24(a3),e1               ; Pixel 12 (Rest-Pixel)
        pcmpeqw e1,e0,e2                ; Key-Match?
        pandn   e2,e4,e2                ; Maske fuer non-key Pixel 12
        storem  e1,e2,24(a4)            ; bedingt schreiben
        lea     26(a3),a3
        lea     1280(a4),a4
        dbra    d3,.row_115\@
        endm
        endif
        HUR115_BODY
