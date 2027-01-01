; Register | role
; A0       | input words, reference bytes at +128, output at +192
; A1-A3    | output, reference, zero scratch at +256
; D0,E0-E15,E23 | kernel temporaries and results
; D2-D7,A2-A6 | saved frame. No FP registers touched.
        section code,code
        xdef _verify_kernel
_verify_kernel:
        move.l  4(sp),a0
        movem.l d2-d7/a2-a6,-(sp)
        ori     #$800,sr
        lea     192(a0),a1
        lea     128(a0),a2
        lea     256(a0),a3
        include "seed.asm"
; @@INCLUDE_SEQ@@
; @@STORE@@
        movem.l (sp)+,d2-d7/a2-a6
        rts
