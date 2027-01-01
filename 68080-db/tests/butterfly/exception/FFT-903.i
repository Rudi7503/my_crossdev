; Exception only. Do not include in automatic suites.
; Register | role
; E0,E1    | left and right operand
; E2,E3    | sum and difference
; Uses: e0, e1, e2, e3
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        bflyw   e1,e0,e2:e3
