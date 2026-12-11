; seq/HUR-116.i - Opaque Copy 16-Byte (2-Quad) Loop (1600 Byte = 800 Pixel)
; Uses: d0-d4, a0-a4, e0-e1. MUST NOT touch: d5, d6, d7, a5, a6, a7
        ifnd    HUR116_MAC
HUR116_MAC equ 1
HUR116_BODY macro
        lea     (a0),a2                 ; Quelle
        lea     (a1),a3                 ; Ziel
        moveq   #99,d0                  ; 100 x 16 Byte = 1600 Byte
.lp_116\@:
        load    (a2)+,e0
        load    (a2)+,e1
        store   e0,(a3)+
        store   e1,(a3)+
        dbra    d0,.lp_116\@
        endm
        endif
        HUR116_BODY
