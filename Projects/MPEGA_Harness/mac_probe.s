        section code,code
        xdef    _test_mac_probe

; uint32_t test_mac_probe(uint32_t *second_read);
_test_mac_probe:
        movem.l d2-d3,-(sp)
        dc.w    $4E7A,$081C     ; movec $81C (ACC0), d0 (clear)
        move.l  #$00010000,d1
        move.l  #$00020000,d2
        dc.w    $4C01,$2020     ; maac d1,d2,acc0
        dc.w    $4C01,$2020     ; maac d1,d2,acc0
        dc.w    $4E7A,$081C     ; movec $81C (ACC0), d0
        dc.w    $4E7A,$381C     ; movec $81C (ACC0), d3
        move.l  12(sp),a0
        move.l  d3,(a0)
        movem.l (sp)+,d2-d3
        rts
