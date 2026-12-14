; seq/MAT-004.i - 4x4 32-bit Fixed-Point Matrix Multiplication (C = A * B^T) via MAAC.L
; Fully unrolled using dual hardware accumulators ACC0 & ACC1
; Inputs:  a0 = matrix A (4x4, 64 bytes), a1 = matrix B^T (4x4, 64 bytes)
; Output:  a2 = matrix C (4x4, 64 bytes)
; Uses:    d0-d4, a0-a4, ACC0, ACC1
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        dc.w    $4E7A,$081C             ; clear ACC0
        dc.w    $4E7A,$081D             ; clear ACC1

        ; Row 0
        move.l  0(a0),d0
        move.l  4(a0),d1
        move.l  8(a0),d2
        move.l  12(a0),d3
        movea.l a1,a3
        lea     16(a1),a4
        dc.w    $4C1B,$0020             ; maac (a3)+,d0,acc0
        dc.w    $4C1C,$0031             ; maac (a4)+,d0,acc1
        dc.w    $4C1B,$1020             ; maac (a3)+,d1,acc0
        dc.w    $4C1C,$1031             ; maac (a4)+,d1,acc1
        dc.w    $4C1B,$2020             ; maac (a3)+,d2,acc0
        dc.w    $4C1C,$2031             ; maac (a4)+,d2,acc1
        dc.w    $4C1B,$3020             ; maac (a3)+,d3,acc0
        dc.w    $4C1C,$3031             ; maac (a4)+,d3,acc1
        dc.w    $4E7A,$481C             ; d4 = ACC0
        move.l  d4,0(a2)
        dc.w    $4E7A,$481D             ; d4 = ACC1
        move.l  d4,4(a2)
        lea     32(a1),a3
        lea     48(a1),a4
        dc.w    $4C1B,$0020
        dc.w    $4C1C,$0031
        dc.w    $4C1B,$1020
        dc.w    $4C1C,$1031
        dc.w    $4C1B,$2020
        dc.w    $4C1C,$2031
        dc.w    $4C1B,$3020
        dc.w    $4C1C,$3031
        dc.w    $4E7A,$481C
        move.l  d4,8(a2)
        dc.w    $4E7A,$481D
        move.l  d4,12(a2)

        ; Row 1
        move.l  16(a0),d0
        move.l  20(a0),d1
        move.l  24(a0),d2
        move.l  28(a0),d3
        movea.l a1,a3
        lea     16(a1),a4
        dc.w    $4C1B,$0020
        dc.w    $4C1C,$0031
        dc.w    $4C1B,$1020
        dc.w    $4C1C,$1031
        dc.w    $4C1B,$2020
        dc.w    $4C1C,$2031
        dc.w    $4C1B,$3020
        dc.w    $4C1C,$3031
        dc.w    $4E7A,$481C
        move.l  d4,16(a2)
        dc.w    $4E7A,$481D
        move.l  d4,20(a2)
        lea     32(a1),a3
        lea     48(a1),a4
        dc.w    $4C1B,$0020
        dc.w    $4C1C,$0031
        dc.w    $4C1B,$1020
        dc.w    $4C1C,$1031
        dc.w    $4C1B,$2020
        dc.w    $4C1C,$2031
        dc.w    $4C1B,$3020
        dc.w    $4C1C,$3031
        dc.w    $4E7A,$481C
        move.l  d4,24(a2)
        dc.w    $4E7A,$481D
        move.l  d4,28(a2)

        ; Row 2
        move.l  32(a0),d0
        move.l  36(a0),d1
        move.l  40(a0),d2
        move.l  44(a0),d3
        movea.l a1,a3
        lea     16(a1),a4
        dc.w    $4C1B,$0020
        dc.w    $4C1C,$0031
        dc.w    $4C1B,$1020
        dc.w    $4C1C,$1031
        dc.w    $4C1B,$2020
        dc.w    $4C1C,$2031
        dc.w    $4C1B,$3020
        dc.w    $4C1C,$3031
        dc.w    $4E7A,$481C
        move.l  d4,32(a2)
        dc.w    $4E7A,$481D
        move.l  d4,36(a2)
        lea     32(a1),a3
        lea     48(a1),a4
        dc.w    $4C1B,$0020
        dc.w    $4C1C,$0031
        dc.w    $4C1B,$1020
        dc.w    $4C1C,$1031
        dc.w    $4C1B,$2020
        dc.w    $4C1C,$2031
        dc.w    $4C1B,$3020
        dc.w    $4C1C,$3031
        dc.w    $4E7A,$481C
        move.l  d4,40(a2)
        dc.w    $4E7A,$481D
        move.l  d4,44(a2)

        ; Row 3
        move.l  48(a0),d0
        move.l  52(a0),d1
        move.l  56(a0),d2
        move.l  60(a0),d3
        movea.l a1,a3
        lea     16(a1),a4
        dc.w    $4C1B,$0020
        dc.w    $4C1C,$0031
        dc.w    $4C1B,$1020
        dc.w    $4C1C,$1031
        dc.w    $4C1B,$2020
        dc.w    $4C1C,$2031
        dc.w    $4C1B,$3020
        dc.w    $4C1C,$3031
        dc.w    $4E7A,$481C
        move.l  d4,48(a2)
        dc.w    $4E7A,$481D
        move.l  d4,52(a2)
        lea     32(a1),a3
        lea     48(a1),a4
        dc.w    $4C1B,$0020
        dc.w    $4C1C,$0031
        dc.w    $4C1B,$1020
        dc.w    $4C1C,$1031
        dc.w    $4C1B,$2020
        dc.w    $4C1C,$2031
        dc.w    $4C1B,$3020
        dc.w    $4C1C,$3031
        dc.w    $4E7A,$481C
        move.l  d4,56(a2)
        dc.w    $4E7A,$481D
        move.l  d4,60(a2)
