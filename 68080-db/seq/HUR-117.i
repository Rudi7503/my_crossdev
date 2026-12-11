; seq/HUR-117.i - Opaque Copy 64-Byte (8-Quad DDR3-Burst) Loop (1600 Byte = 800 Pixel)
; Uses: d0-d4, a0-a4, e0-e7. MUST NOT touch: d5, d6, d7, a5, a6, a7
        ifnd    HUR117_MAC
HUR117_MAC equ 1
HUR117_BODY macro
        lea     (a0),a2                 ; Quelle
        lea     (a1),a3                 ; Ziel
        moveq   #24,d0                  ; 25 x 64 Byte = 1600 Byte
.lp_117\@:
        load    (a2)+,e0
        load    (a2)+,e1
        load    (a2)+,e2
        load    (a2)+,e3
        load    (a2)+,e4
        load    (a2)+,e5
        load    (a2)+,e6
        load    (a2)+,e7
        store   e0,(a3)+
        store   e1,(a3)+
        store   e2,(a3)+
        store   e3,(a3)+
        store   e4,(a3)+
        store   e5,(a3)+
        store   e6,(a3)+
        store   e7,(a3)+
        dbra    d0,.lp_117\@
        endm
        endif
        HUR117_BODY
