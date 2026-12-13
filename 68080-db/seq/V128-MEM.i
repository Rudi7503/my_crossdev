        ifnd FILL_MAC
FILL_MAC equ 1
RUN_FILL macro
        lea scratch_a,a0
        lea scratch_b,a1
        moveq #31,d1
.loop\@:
        dc.w $0ed0,$5419
        dc.w $0ed0,$5419
        dc.w $0ed0,$5419
        dc.w $0ed0,$5419
        dc.w $0ed0,$5419
        dc.w $0ed0,$5419
        dc.w $0ed0,$5419
        dc.w $0ed0,$5419
        dbra d1,.loop\@
        endm
        endif
        RUN_FILL
