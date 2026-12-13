        section code,code
        xdef _probe
; a0,a1 cursors, a2/a3 starting pointers, d0 selector then packed deltas
_probe:
        move.l 4(sp),a0
        move.l 8(sp),a1
        move.l 12(sp),d0
        movem.l d2-d7/a2-a6,-(sp)
        move.l a0,a2
        move.l a1,a3
        lea .tab(pc),a4
        move.l (a4,d0.l*4),a5
        jsr (a5)
        suba.l a2,a0
        suba.l a3,a1
        move.l a0,d0
        swap d0
        move.w a1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts
.tab:   dc.l .m8,.m16,.m32,.r8,.r16,.r32
.m8:    dc.w $0ed8,$4419
        rts
.m16:   dc.w $0ed8,$5419
        rts
.m32:   dc.w $0ed8,$6419
        rts
.r8:    dc.w $0ed8,$4440
        dc.w $0ec0,$4519
        rts
.r16:   dc.w $0ed8,$5440
        dc.w $0ec0,$5519
        rts
.r32:   dc.w $0ed8,$6440
        dc.w $0ec0,$6519
        rts
