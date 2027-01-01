; Register | role
; A0       | argument, then input
; A1,A2    | second buffer and output
; A4       | fixture base, preserved after loading argument
; D0-D4    | initial and final scalar values
; E0-E2    | AMMX temporaries
; D2-D7,A2-A6 | saved frame, no FP use or branches
        section code,code
        xdef _exercise
_exercise:
        move.l 4(sp),a0
        movem.l d2-d7/a2-a6,-(sp)
        ori #$800,sr
        move.l a0,a4
        movem.l (a4),d0-d4
        lea 32(a4),a0
        lea 96(a4),a1
        lea 160(a4),a2
; @@KERNEL@@
        movem.l d0-d4,(a4)
        movem.l a0-a2,20(a4)
        movem.l (sp)+,d2-d7/a2-a6
        rts
