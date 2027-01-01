; Register | role
; A0,A2    | scratch_a, scratch_c (BSS, read-only inputs)
; E0-E3    | independent accumulators or FFT right operand in E2
; E4,E8    | increment and FFT left operand
; DCT fully defines its own AMMX temporaries before reading them.
        load    (a0),e0
        load    (a0),e1
        load    (a0),e2
        load    (a0),e3
        load    (a2),e4
        load    (a2),e8
