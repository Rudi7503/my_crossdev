; Register | role
; A0       | argument, then x
; A1,A2,A3 | y, z, lookup table
; A4       | base, never touched by selected kernels
; D0-D4    | initial/final scalar state
; E0-E15   | temporary, E0 seeded for fill
; D2-D7,A2-A6 | symmetric save/restore, no FP use
        xdef _@NAME@
_@NAME@:
        move.l 4(sp),a0
        movem.l d2-d7/a2-a6,-(sp)
        move.l a0,a4
        ori #$800,sr
        movem.l (a4),d0-d4
        lea 32(a4),a0
        lea 160(a4),a1
        lea 288(a4),a2
        lea 416(a4),a3
        load (a0),e0
@SOURCE@
        movem.l d0-d4,(a4)
        movem.l a0-a2,20(a4)
        movem.l (sp)+,d2-d7/a2-a6
        rts
