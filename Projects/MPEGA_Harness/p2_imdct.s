; =============================================================================
; III_overlap_080 für Motorola 68080 (Apollo Vampire V4)
; vasmm68k_mot -m68080 -Fhunk
; =============================================================================

        section .text,code

        xdef    _III_overlap_080

; C-Signatur:
; void III_overlap_080(const int32_t output[36],
;                      int32_t overlap[18],
;                      int32_t sample[18][32],
;                      unsigned int sb);
;
; Stack-Offsets NACH movem.l d2-d4/a2-a3,-(sp) (5 Register = 20 Bytes):
; 4(sp)+20  = 24(sp) : output
; 8(sp)+20  = 28(sp) : overlap
; 12(sp)+20 = 32(sp) : sample
; 16(sp)+20 = 36(sp) : sb

_III_overlap_080:
        movem.l d2-d4/a2-a3,-(sp)

        move.l  24(sp),a0       ; a0 = output
        move.l  28(sp),a1       ; a1 = overlap
        move.l  32(sp),a2       ; a2 = &sample[0][0]
        move.l  36(sp),d0       ; d0 = sb

        lsl.l   #2,d0
        add.l   d0,a2           ; a2 = &sample[0][sb]
        moveq   #8,d4           ; 9 Iterationen à 2 = 18 Durchläufe

.loop:
        ; --- Iteration 1 ---
        move.l  (a0),d0         ; output[i]
        move.l  (a1),d1         ; overlap[i]
        add.l   d1,d0           ; output[i] + overlap[i]
        move.l  d0,(a2)         ; sample[i][sb]
        move.l  72(a0),d2       ; output[i + 18]
        move.l  d2,(a1)+        ; overlap[i] = output[i + 18], a1 vorrücken

        lea     128(a2),a2      ; a2 = &sample[i+1][sb]
        addq.l  #4,a0           ; a0 = &output[i+1]

        ; --- Iteration 2 ---
        move.l  (a0),d0         ; output[i+1]
        move.l  (a1),d1         ; overlap[i+1]
        add.l   d1,d0           ; output[i+1] + overlap[i+1]
        move.l  d0,(a2)         ; sample[i+1][sb]
        move.l  72(a0),d2       ; output[i+1 + 18]
        move.l  d2,(a1)+        ; overlap[i+1] = output[i+1 + 18], a1 vorrücken

        lea     128(a2),a2      ; a2 = &sample[i+2][sb]
        addq.l  #4,a0           ; a0 = &output[i+2]

        dbf     d4,.loop

        movem.l (sp)+,d2-d4/a2-a3
        rts
