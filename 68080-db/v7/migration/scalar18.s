; Register | role
; A0       | argument, then x
; A1,A2,A3 | y, z, lookup table
; A4       | second output at table+512
; A5       | base, never touched by selected kernels
; D0-D4    | initial/final scalar state
; E/FP     | unused
; D2-D7,A2-A6 | symmetric save/restore, no FP use
        xdef _@NAME@
_@NAME@:
        move.l 4(sp),a0
        movem.l d2-d7/a2-a6,-(sp)
        move.l a0,a5
        movem.l (a5),d0-d4
        lea 32(a5),a0
        lea 160(a5),a1
        lea 288(a5),a2
        lea 416(a5),a3
        lea 928(a5),a4
@SOURCE@
        movem.l d0-d4,(a5)
        movem.l a0-a2,20(a5)
        movem.l (sp)+,d2-d7/a2-a6
        rts
