        section code,code
        xdef _snapshot
; a0 = eight output longs, d0 = scratch. No stack changes.
_snapshot:
        move.l  4(sp),a0
        movec.l CCC,d0
        move.l  d0,(a0)+
        movec.l IEP1,d0
        move.l  d0,(a0)+
        movec.l IEP2,d0
        move.l  d0,(a0)+
        dc.w    $4e7a,$000c
        move.l  d0,(a0)+
        movec.l DCH,d0
        move.l  d0,(a0)+
        movec.l DCM,d0
        move.l  d0,(a0)+
        movec.l BPC,d0
        move.l  d0,(a0)+
        movec.l BPW,d0
        move.l  d0,(a0)+
        rts
