    section code,code

    xdef _mad_synth_tap16_080

; int32_t mad_synth_tap16_080(const int32_t *fx, const int32_t *fe,
;                             const int32_t *d_po, const int32_t *d_pe);
_mad_synth_tap16_080:
    movem.l d2-d4/a2-a3,-(sp)
    move.l 24(sp),a0        ; fx
    move.l 28(sp),a1        ; fe
    move.l 32(sp),a2        ; d_po
    move.l 36(sp),a3        ; d_pe

    ; d0:d1 = 64-bit accumulator (d0=hi, d1=lo)
    move.l (a0)+,d3
    muls.l (a2),d2:d3       ; d2=hi, d3=lo
    move.l d2,d0
    move.l d3,d1
    lea 56(a2),a2           ; &d_po[14]

    moveq #6,d4             ; 7 iterations (fx[1..7] * d_po[14,12..2])
.loop1:
    move.l (a0)+,d3
    muls.l (a2),d2:d3
    subq.l #8,a2
    add.l d3,d1
    addx.l d2,d0
    dbf d4,.loop1

    ; MLN: negate 64-bit accumulator
    neg.l d1
    negx.l d0

    ; 8 taps fe * d_pe
    move.l (a1)+,d3
    muls.l (a3),d2:d3
    add.l d3,d1
    addx.l d2,d0
    lea 56(a3),a3           ; &d_pe[14]

    moveq #6,d4
.loop2:
    move.l (a1)+,d3
    muls.l (a3),d2:d3
    subq.l #8,a3
    add.l d3,d1
    addx.l d2,d0
    dbf d4,.loop2

    ; MAD_F_MLZ(d0, d1): (((hi:lo >> 27) + 1) >> 1)
    moveq #27,d2
    lsr.l d2,d1
    lsl.l #5,d0
    or.l d1,d0
    addq.l #1,d0
    asr.l #1,d0

    movem.l (sp)+,d2-d4/a2-a3
    rts
