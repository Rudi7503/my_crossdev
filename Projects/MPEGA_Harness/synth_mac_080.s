        section code,code
        xdef    _synth_slot_mac_080

; MAAC d16(a5),d3,acc0  -> dc.w $4C2D,$3020,d16
; MSAC d16(a5),d3,acc0  -> dc.w $4C2D,$3C20,d16
; MAAC (a5),d3,acc0     -> dc.w $4C15,$3020
; MSAC (a5),d3,acc0     -> dc.w $4C15,$3C20
; MOVEC $81C,d0         -> dc.w $4E7A,$081C (read ACC0 & auto-clear)

TAP8_PO_MAAC macro
        move.l  0(\1),d3
        dc.w    $4C15,$3020
        move.l  4(\1),d3
        dc.w    $4C2D,$3020,56
        move.l  8(\1),d3
        dc.w    $4C2D,$3020,48
        move.l  12(\1),d3
        dc.w    $4C2D,$3020,40
        move.l  16(\1),d3
        dc.w    $4C2D,$3020,32
        move.l  20(\1),d3
        dc.w    $4C2D,$3020,24
        move.l  24(\1),d3
        dc.w    $4C2D,$3020,16
        move.l  28(\1),d3
        dc.w    $4C2D,$3020,8
        endm

TAP8_PO_MSAC macro
        move.l  0(\1),d3
        dc.w    $4C15,$3C20
        move.l  4(\1),d3
        dc.w    $4C2D,$3C20,56
        move.l  8(\1),d3
        dc.w    $4C2D,$3C20,48
        move.l  12(\1),d3
        dc.w    $4C2D,$3C20,40
        move.l  16(\1),d3
        dc.w    $4C2D,$3C20,32
        move.l  20(\1),d3
        dc.w    $4C2D,$3C20,24
        move.l  24(\1),d3
        dc.w    $4C2D,$3C20,16
        move.l  28(\1),d3
        dc.w    $4C2D,$3C20,8
        endm

TAP8_NEG_MAAC macro
        move.l  0(\1),d3
        dc.w    $4C2D,$3020,60
        move.l  4(\1),d3
        dc.w    $4C2D,$3020,68
        move.l  8(\1),d3
        dc.w    $4C2D,$3020,76
        move.l  12(\1),d3
        dc.w    $4C2D,$3020,84
        move.l  16(\1),d3
        dc.w    $4C2D,$3020,92
        move.l  20(\1),d3
        dc.w    $4C2D,$3020,100
        move.l  24(\1),d3
        dc.w    $4C2D,$3020,108
        move.l  28(\1),d3
        dc.w    $4C2D,$3020,116
        endm

_synth_slot_mac_080:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  48(sp),a0       ; a0 = fe
        move.l  52(sp),a1       ; a1 = fx
        move.l  56(sp),a2       ; a2 = fo
        move.l  60(sp),a3       ; a3 = D[0]
        move.l  64(sp),d6
        lsl.l   #2,d6           ; d6 = pe * 4
        move.l  68(sp),d7
        lsl.l   #2,d7           ; d7 = po * 4
        move.l  72(sp),a4       ; a4 = pcm1

        dc.w    $4E7A,$081C     ; clear ACC0

        ; --- sb = 0 ---
        lea     (a3,d7.l),a5    ; D[0] + po
        TAP8_PO_MSAC a1
        lea     (a3,d6.l),a5    ; D[0] + pe
        TAP8_PO_MAAC a0
        dc.w    $4E7A,$081C     ; read ACC0 -> d0 (auto-clear)
        lsl.l   #4,d0
        move.l  d0,(a4)+        ; pcm1[0]

        lea     120(a4),a6      ; a6 = &pcm1[31] (pcm2)
        moveq   #14,d5          ; sb = 1..15

.sb_loop:
        lea     32(a0),a0       ; ++fe
        lea     128(a3),a3      ; ++Dptr

        ; pcm1[sb]
        lea     (a3,d7.l),a5    ; *Dptr + po
        TAP8_PO_MSAC a2
        lea     (a3,d6.l),a5    ; *Dptr + pe
        TAP8_PO_MAAC a0
        dc.w    $4E7A,$081C     ; read ACC0 -> d0 (auto-clear)
        lsl.l   #4,d0
        move.l  d0,(a4)+

        ; pcm1[32 - sb]
        move.l  a3,a5
        sub.l   d6,a5           ; *Dptr - pe
        TAP8_NEG_MAAC a0
        move.l  a3,a5
        sub.l   d7,a5           ; *Dptr - po
        TAP8_NEG_MAAC a2
        dc.w    $4E7A,$081C     ; read ACC0 -> d0 (auto-clear)
        lsl.l   #4,d0
        move.l  d0,(a6)
        subq.l  #4,a6

        lea     32(a2),a2       ; ++fo
        dbf     d5,.sb_loop

        ; --- sb = 16 ---
        lea     128(a3),a3      ; ++Dptr (D[16])
        lea     (a3,d7.l),a5    ; *Dptr + po
        TAP8_PO_MSAC a2
        dc.w    $4E7A,$081C     ; read ACC0 -> d0 (auto-clear)
        lsl.l   #4,d0
        move.l  d0,(a4)         ; pcm1[16]

        movem.l (sp)+,d2-d7/a2-a6
        rts
