    section code,code

    xdef _output_pcm_stereo_080
    xdef _output_pcm_monomix_080

; void output_pcm_stereo_080(const int32_t *left, const int32_t *right,
;                            int16_t *out_l, int16_t *out_r, uint32_t count);
; Uses 68080 PRM p.109 conditional single-instruction skip (bcc.s) for clamping
_output_pcm_stereo_080:
    movem.l d2-d5/a2-a3,-(sp)
    move.l 28(sp),a0        ; left
    move.l 32(sp),a1        ; right
    move.l 36(sp),a2        ; out_l
    move.l 40(sp),a3        ; out_r
    move.l 44(sp),d0        ; count
    beq.s .s_done
    subq.l #1,d0
    move.l #$0FFFFFFF,d3
    move.l #$F0000000,d4
    move.l #$00001000,d5
.s_loop:
    move.l (a0)+,d1
    move.l (a1)+,d2
    add.l d5,d1
    add.l d5,d2
    cmp.l d3,d1
    ble.s .s_l1
    move.l d3,d1
.s_l1:
    cmp.l d4,d1
    bge.s .s_l2
    move.l d4,d1
.s_l2:
    cmp.l d3,d2
    ble.s .s_r1
    move.l d3,d2
.s_r1:
    cmp.l d4,d2
    bge.s .s_r2
    move.l d4,d2
.s_r2:
    asr.l #8,d1
    asr.l #5,d1
    asr.l #8,d2
    asr.l #5,d2
    move.w d1,(a2)+
    move.w d2,(a3)+
    dbf d0,.s_loop
.s_done:
    movem.l (sp)+,d2-d5/a2-a3
    rts

; void output_pcm_monomix_080(const int32_t *left, const int32_t *right,
;                             int16_t *out_l, uint32_t count);
_output_pcm_monomix_080:
    movem.l d2-d5/a2,-(sp)
    move.l 24(sp),a0        ; left
    move.l 28(sp),a1        ; right
    move.l 32(sp),a2        ; out_l
    move.l 36(sp),d0        ; count
    beq.s .m_done
    subq.l #1,d0
    move.l #$0FFFFFFF,d3
    move.l #$F0000000,d4
    move.l #$00001000,d5
.m_loop:
    move.l (a0)+,d1
    move.l (a1)+,d2
    asr.l #1,d1
    asr.l #1,d2
    add.l d2,d1
    add.l d5,d1
    cmp.l d3,d1
    ble.s .m_ok1
    move.l d3,d1
.m_ok1:
    cmp.l d4,d1
    bge.s .m_ok2
    move.l d4,d1
.m_ok2:
    asr.l #8,d1
    asr.l #5,d1
    move.w d1,(a2)+
    dbf d0,.m_loop
.m_done:
    movem.l (sp)+,d2-d5/a2
    rts
