; v7 cycle window. No pushes inside the loop.
; Register | role
; D7       | 100 windows, preserved by init and all approved kernels
; D5,D6    | CCC timestamps
; A5       | next cycle slot
; D0-D4,A0-A4,E0-E4,E8 | reset before each window
measure_100:
        moveq   #99,d7
.outer:
        bsr     init_scratch
        movec.l CCC,d5
; @@INCLUDE_SEQ@@
        movec.l CCC,d6
        sub.l   d5,d6
        move.l  d6,(a5)+
        dbra    d7,.outer
        rts
