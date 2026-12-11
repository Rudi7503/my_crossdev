; seq/HUR-118.i - Fragmentiertes Black-Run Clearing (640 Pixel in 16-Byte Chunks mit Segment-Overhead)
; Uses: d0-d4, a0-a4, e0. MUST NOT touch: d5, d6, d7, a5, a6, a7
        ifnd    HUR118_MAC
HUR118_MAC equ 1
HUR118_BODY macro
        lea     (a1),a2                 ; Zielzeile (1280 Byte = 640 Pixel)
        moveq   #0,d0
        vperm   #$00000000,d0,d0,e0     ; e0 = 0
        moveq   #19,d1                  ; 20 fragmentierte Spans a 32 Pixel
.sp_118\@:
        moveq   #3,d0                   ; 4 x 16 Byte je Span
.in_118\@:
        store   e0,(a2)+
        store   e0,(a2)+
        dbra    d0,.in_118\@
        dbra    d1,.sp_118\@
        endm
        endif
        HUR118_BODY
