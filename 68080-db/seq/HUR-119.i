; seq/HUR-119.i - Contiguous Black-Run Clearing (640 Pixel via 20x 64-Byte DDR3-Burst)
; Uses: d0-d4, a0-a4, e0. MUST NOT touch: d5, d6, d7, a5, a6, a7
        ifnd    HUR119_MAC
HUR119_MAC equ 1
HUR119_BODY macro
        lea     (a1),a2                 ; Zielzeile (1280 Byte = 640 Pixel)
        moveq   #0,d0
        vperm   #$00000000,d0,d0,e0     ; e0 = 0
        moveq   #19,d0                  ; 20 x 64 Byte = 1280 Byte (640 Pixel)
.bl_119\@:
        store   e0,(a2)+
        store   e0,(a2)+
        store   e0,(a2)+
        store   e0,(a2)+
        store   e0,(a2)+
        store   e0,(a2)+
        store   e0,(a2)+
        store   e0,(a2)+
        dbra    d0,.bl_119\@
        endm
        endif
        HUR119_BODY
