; seq-v6/MAT-FPU0.i - 4x4 Float Matrix Multiplication FPU Baseline (loop i,j, unrolled k)
; Inputs:  a0 = A, a1 = B, a2 = C
; Uses:    d0-d4, a0-a4, fp0-fp1
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        ifnd    MATFPU0_MAC
MATFPU0_MAC equ 1
MATFPU0_BODY macro
        movem.l a0-a2,-(sp)
        moveq   #3,d3                   ; row i = 0..3
.row\@:
        move.l  a1,a3                   ; B col ptr
        moveq   #3,d2                   ; col j = 0..3
.col\@:
        fmove.s (a0),fp0
        fmul.s  (a3),fp0
        fmove.s 4(a0),fp1
        fmul.s  16(a3),fp1
        fadd.x  fp1,fp0
        fmove.s 8(a0),fp1
        fmul.s  32(a3),fp1
        fadd.x  fp1,fp0
        fmove.s 12(a0),fp1
        fmul.s  48(a3),fp1
        fadd.x  fp1,fp0
        fmove.s fp0,(a2)+
        addq.l  #4,a3
        dbra    d2,.col\@
        lea     16(a0),a0
        dbra    d3,.row\@
        movem.l (sp)+,a0-a2
        endm
        endif
        MATFPU0_BODY
