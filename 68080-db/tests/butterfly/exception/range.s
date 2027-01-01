; Manual diagnostic only. Requires explicit permission.
        section code,code
; Register | role
; SR       | enable AMMX as in the original probe
        xdef _range_init
_range_init:
        ori #$800,sr
        rts

; Register | role
; A0       | six rows, no stack writes or branches
; E0,E1    | left and right
; E8,E9    | control sum and difference
; E2,E3  | butterfly sum and difference
        xdef _range0
_range0:
        move.l 4(sp),a0
        load (a0),e0
        load 8(a0),e1
        load 16(a0),e8
        load 24(a0),e9
        paddw e1,e0,e8
        psubw e1,e0,e9
        store e8,16(a0)
        store e9,24(a0)
        load 32(a0),e2
        load 40(a0),e3
        bflyw e1,e0,e2:e3
        store e2,32(a0)
        store e3,40(a0)
        rts

; Register | role
; A0       | six rows, no stack writes or branches
; E2,E3    | left and right
; E8,E9    | control sum and difference
; E12,E13  | butterfly sum and difference
        xdef _range1
_range1:
        move.l 4(sp),a0
        load (a0),e2
        load 8(a0),e3
        load 16(a0),e8
        load 24(a0),e9
        paddw e3,e2,e8
        psubw e3,e2,e9
        store e8,16(a0)
        store e9,24(a0)
        load 32(a0),e12
        load 40(a0),e13
        bflyw e3,e2,e12:e13
        store e12,32(a0)
        store e13,40(a0)
        rts

; Register | role
; A0       | six rows, no stack writes or branches
; E0,E5    | left and right
; E8,E9    | control sum and difference
; E12,E13  | butterfly sum and difference
        xdef _range2
_range2:
        move.l 4(sp),a0
        load (a0),e0
        load 8(a0),e5
        load 16(a0),e8
        load 24(a0),e9
        paddw e5,e0,e8
        psubw e5,e0,e9
        store e8,16(a0)
        store e9,24(a0)
        load 32(a0),e12
        load 40(a0),e13
        bflyw e5,e0,e12:e13
        store e12,32(a0)
        store e13,40(a0)
        rts

; Register | role
; A0       | six rows, no stack writes or branches
; E6,E5    | left and right
; E8,E9    | control sum and difference
; E12,E13  | butterfly sum and difference
        xdef _range3
_range3:
        move.l 4(sp),a0
        load (a0),e6
        load 8(a0),e5
        load 16(a0),e8
        load 24(a0),e9
        paddw e5,e6,e8
        psubw e5,e6,e9
        store e8,16(a0)
        store e9,24(a0)
        load 32(a0),e12
        load 40(a0),e13
        bflyw e5,e6,e12:e13
        store e12,32(a0)
        store e13,40(a0)
        rts
