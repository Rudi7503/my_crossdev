        ifnd MF_MAC
MF_MAC equ 1
RUN_MF macro
        lea scratch_a,a0
        lea scratch_b,a1
        moveq #31,d1
        dc.w $0ed0,$6440
.loop\@:
        dc.w $0ec0,$6519
        dc.w $0ec0,$6519
        dc.w $0ec0,$6519
        dc.w $0ec0,$6519
        dc.w $0ec0,$6519
        dc.w $0ec0,$6519
        dc.w $0ec0,$6519
        dc.w $0ec0,$6519
        dbra d1,.loop\@
        endm
        endif
        RUN_MF
