        ifnd MF_MAC
MF_MAC equ 1
RUN_MF macro
        lea scratch_a,a0
        lea scratch_b,a1
        moveq #63,d1
        dc.w $0ed0,$4440
.loop\@:
        dc.w $0ec0,$4519
        dc.w $0ec0,$4519
        dc.w $0ec0,$4519
        dc.w $0ec0,$4519
        dc.w $0ec0,$4519
        dc.w $0ec0,$4519
        dc.w $0ec0,$4519
        dc.w $0ec0,$4519
        dbra d1,.loop\@
        endm
        endif
        RUN_MF
