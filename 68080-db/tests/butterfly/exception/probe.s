; One-off Core 11350 diagnostic only. Requires explicit permission.
; Register | role
; A0       | six contiguous 8-byte rows, argument 1
; E0,E1    | left and right input words
; E4,E5    | separate sum and difference
; E2,E3    | butterfly sum and difference
; No stack writes, no preserved integer/address or FP registers touched.
        section code,code
        xdef _pair_control
        xdef _pair_probe
_pair_control:
        move.l  4(sp),a0
        ori     #$800,sr
        load    (a0),e0
        load    8(a0),e1
        paddw   e1,e0,e4
        psubw   e1,e0,e5
        store   e4,16(a0)
        store   e5,24(a0)
        rts
_pair_probe:
        move.l  4(sp),a0
        load    (a0),e0
        load    8(a0),e1
        peor    e2,e2,e2
        peor    e3,e3,e3
        bflyw   e1,e0,e2:e3
        store   e2,32(a0)
        store   e3,40(a0)
        rts
