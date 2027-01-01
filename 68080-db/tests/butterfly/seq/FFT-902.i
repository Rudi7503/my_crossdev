; Inputs: e8 = left, e2 = right or a0 = scratch_a
; Outputs: e0 = sum, e1 = difference
; Uses: e0, e1, e2, e8, a0
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        load    (a0),e2
        paddw   e2,e8,e0
        psubw   e2,e8,e1
