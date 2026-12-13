        ifnd MF_MAC
MF_MAC equ 1
RUN_MF macro
        lea scratch_a,a0
        lea scratch_b,a1
        moveq #31,d1
.loop\@:
        dc.w $0ed8,$6419
        dc.w $0ed8,$6419
        dc.w $0ed8,$6419
        dc.w $0ed8,$6419
        dc.w $0ed8,$6419
        dc.w $0ed8,$6419
        dc.w $0ed8,$6419
        dc.w $0ed8,$6419
        dbra d1,.loop\@
        endm
        endif
        RUN_MF
