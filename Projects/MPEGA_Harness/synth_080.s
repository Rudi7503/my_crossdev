        section code,code
        xdef    _synth_slot_080

; Accumulate 8 products: sum += src[0]*d[0] + src[1]*d[14] + ... + src[7]*d[2]
; d2,d3 scratch; a5 = ptr; src = \1; acc = \2
TAP8_PO macro
        move.l  0(\1),d3
        muls.l  0(a5),d2:d3
        add.l   d2,\2
        move.l  4(\1),d3
        muls.l  56(a5),d2:d3
        add.l   d2,\2
        move.l  8(\1),d3
        muls.l  48(a5),d2:d3
        add.l   d2,\2
        move.l  12(\1),d3
        muls.l  40(a5),d2:d3
        add.l   d2,\2
        move.l  16(\1),d3
        muls.l  32(a5),d2:d3
        add.l   d2,\2
        move.l  20(\1),d3
        muls.l  24(a5),d2:d3
        add.l   d2,\2
        move.l  24(\1),d3
        muls.l  16(a5),d2:d3
        add.l   d2,\2
        move.l  28(\1),d3
        muls.l  8(a5),d2:d3
        add.l   d2,\2
        endm

; Accumulate 8 products: sum += src[0]*d[15] + src[1]*d[17] + ... + src[7]*d[29]
TAP8_NEG macro
        move.l  0(\1),d3
        muls.l  60(a5),d2:d3
        add.l   d2,\2
        move.l  4(\1),d3
        muls.l  68(a5),d2:d3
        add.l   d2,\2
        move.l  8(\1),d3
        muls.l  76(a5),d2:d3
        add.l   d2,\2
        move.l  12(\1),d3
        muls.l  84(a5),d2:d3
        add.l   d2,\2
        move.l  16(\1),d3
        muls.l  92(a5),d2:d3
        add.l   d2,\2
        move.l  20(\1),d3
        muls.l  100(a5),d2:d3
        add.l   d2,\2
        move.l  24(\1),d3
        muls.l  108(a5),d2:d3
        add.l   d2,\2
        move.l  28(\1),d3
        muls.l  116(a5),d2:d3
        add.l   d2,\2
        endm

; void synth_slot_080(const mad_fixed_t (*fe)[8], const mad_fixed_t (*fx)[8],
;                     const mad_fixed_t (*fo)[8], const mad_fixed_t (*D)[32],
;                     unsigned int pe, unsigned int po, mad_fixed_t *pcm1);
_synth_slot_080:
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

        ; --- sb = 0 ---
        lea     (a3,d7.l),a5    ; D[0] + po
        moveq   #0,d0
        TAP8_PO a1,d0
        neg.l   d0
        lea     (a3,d6.l),a5    ; D[0] + pe
        TAP8_PO a0,d0
        lsl.l   #4,d0
        move.l  d0,(a4)+        ; pcm1[0]

        lea     120(a4),a6      ; a6 = &pcm1[31] (pcm2)
        moveq   #14,d5          ; sb = 1..15 (15 iterations)

.sb_loop:
        lea     32(a0),a0       ; ++fe
        lea     128(a3),a3      ; ++Dptr

        ; pcm1[sb]
        lea     (a3,d7.l),a5    ; *Dptr + po
        moveq   #0,d0
        TAP8_PO a2,d0
        neg.l   d0
        lea     (a3,d6.l),a5    ; *Dptr + pe
        TAP8_PO a0,d0
        lsl.l   #4,d0
        move.l  d0,(a4)+

        ; pcm1[32 - sb]
        move.l  a3,a5
        sub.l   d6,a5           ; *Dptr - pe
        moveq   #0,d0
        TAP8_NEG a0,d0
        move.l  a3,a5
        sub.l   d7,a5           ; *Dptr - po
        TAP8_NEG a2,d0
        lsl.l   #4,d0
        move.l  d0,(a6)
        subq.l  #4,a6

        lea     32(a2),a2       ; ++fo
        dbf     d5,.sb_loop

        ; --- sb = 16 ---
        lea     128(a3),a3      ; ++Dptr (D[16])
        lea     (a3,d7.l),a5    ; *Dptr + po
        moveq   #0,d0
        TAP8_PO a2,d0
        lsl.l   #4,d0
        neg.l   d0
        move.l  d0,(a4)         ; pcm1[16]

        movem.l (sp)+,d2-d7/a2-a6
        rts
