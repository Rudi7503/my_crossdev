; ============================================================================
; blitter24.s - 24-bit RGB888 AMMX Blitter with 1280x720 Clipping
; Calling convention:
;   a0 = src (RGB888 / Premul ARGB8888 for BlitAlpha24)
;   a1 = dst (ScrBack, 1280x720x24, pitch = 3840)
;   d0 = x (signed), d1 = y (signed)
;   d2 = width (pixels, multiple of 8 for Alpha/Key fast path)
;   d3 = height (pixels)
;   d4 = src_pitch (bytes)
; ============================================================================

        xdef    _BlitCopy24
        xdef    _BlitKey24
        xdef    _BlitAlpha24
        xdef    _BlitAdd24

SCR_W       equ 1280
SCR_H       equ 720
SCR_PITCH   equ SCR_W*3                 ; 3840

        section code,code

; ----------------------------------------------------------------------------
; _Clip24 - Clip (d0=x, d1=y, d2=w, d3=h) against 1280x720
;   Returns: Z=1 if invisible, Z=0 if visible (updates a0, a1, d2, d3)
; ----------------------------------------------------------------------------
_Clip24:
        tst.l   d2
        ble     .empty
        tst.l   d3
        ble     .empty
        ; Top clip (y < 0)
        tst.l   d1
        bge.s   .chk_bot
        add.l   d1,d3
        ble     .empty
        neg.l   d1
        mulu.l  d4,d1
        add.l   d1,a0
        moveq   #0,d1
.chk_bot:
        move.l  d1,d5
        add.l   d3,d5
        cmp.l   #SCR_H,d5
        ble.s   .chk_left
        move.l  #SCR_H,d3
        sub.l   d1,d3
        ble     .empty
.chk_left:
        tst.l   d0
        bge.s   .chk_right
        add.l   d0,d2
        ble     .empty
        neg.l   d0
        mulu.l  #3,d0
        add.l   d0,a0                   ; note: for ARGB src, caller handles x*4
        moveq   #0,d0
.chk_right:
        move.l  d0,d5
        add.l   d2,d5
        cmp.l   #SCR_W,d5
        ble.s   .ok
        move.l  #SCR_W,d2
        sub.l   d0,d2
        ble     .empty
.ok:    mulu.l  #SCR_PITCH,d1
        mulu.l  #3,d0
        add.l   d1,d0
        add.l   d0,a1
        moveq   #1,d0
        rts
.empty: moveq   #0,d0
        rts

; ----------------------------------------------------------------------------
; _BlitCopy24 - Fast opaque 24-bit copy using MOVE16 + MOVE16.count
; ----------------------------------------------------------------------------
_BlitCopy24:
        movem.l d2-d7/a2-a3,-(sp)
        bsr     _Clip24
        beq     .exit
        mulu.l  #3,d2                   ; row_bytes
        move.l  d2,d5
        lsr.l   #4,d5                   ; 16-byte blocks
        move.l  d2,d1
        and.l   #15,d1                  ; tail 0..15 bytes
        sub.l   d2,d4                   ; src_mod
        move.l  #SCR_PITCH,d6
        sub.l   d2,d6                   ; dst_mod
        subq.l  #1,d3
.row:   move.l  d5,d0
        beq.s   .tail
        subq.l  #1,d0
.m16:   move16  (a0)+,(a1)+
        dbra    d0,.m16
.tail:  tst.l   d1
        beq.s   .next
        dc.w    $04d0,$1411             ; MOVE16.count d1,(a0),(a1)
        add.l   d1,a0
        add.l   d1,a1
.next:  add.l   d4,a0
        add.l   d6,a1
        dbra    d3,.row
.exit:  movem.l (sp)+,d2-d7/a2-a3
        rts

; ----------------------------------------------------------------------------
; _BlitAlpha24 - Premultiplied ARGB8888 sprite (a0) over 24-bit RGB888 (a1)
;   Width d2 must be multiple of 8 (8 pixels = 24 dst bytes = 32 src bytes)
; ----------------------------------------------------------------------------
_BlitAlpha24:
        movem.l d2-d7/a2-a3,-(sp)
        ; Simplified clip (on-screen sprites or >=0): clip y & right
        tst.l   d2
        ble     .exit
        tst.l   d3
        ble     .exit
        tst.l   d0
        blt     .exit
        tst.l   d1
        blt     .exit
        move.l  d0,d5
        add.l   d2,d5
        cmp.l   #SCR_W,d5
        bgt     .exit
        move.l  d1,d5
        add.l   d3,d5
        cmp.l   #SCR_H,d5
        bgt     .exit

        mulu.l  #SCR_PITCH,d1
        mulu.l  #3,d0
        add.l   d1,d0
        add.l   d0,a1

        lsr.l   #3,d2                   ; 8-pixel blocks
        beq     .exit
        move.l  d2,d5
        mulu.l  #32,d5                  ; src bytes/row
        sub.l   d5,d4                   ; src_mod
        move.l  d2,d5
        mulu.l  #24,d5                  ; dst bytes/row
        move.l  #SCR_PITCH,d6
        sub.l   d5,d6                   ; dst_mod
        lea     zero_q(pc),a2
        load    (a2),e15
        subq.l  #1,d2
        subq.l  #1,d3
.row:   move.l  d2,d0
.blk:   load    (a0)+,e6
        load    (a0)+,e7
        load    (a0)+,e8
        load    (a0)+,e9
        load    (a1),e3
        load    8(a1),e4
        load    16(a1),e5
        vperm   #$80128345,e3,e15,e10
        vperm   #$067809AB,e3,e4,e11
        vperm   #$04560789,e4,e5,e12
        vperm   #$82348567,e5,e15,e13
        pmula   e6,e10,e10
        pmula   e7,e11,e11
        pmula   e8,e12,e12
        pmula   e9,e13,e13
        vperm   #$1235679A,e10,e11,e3
        vperm   #$35679ABD,e11,e12,e4
        vperm   #$679ABDEF,e12,e13,e5
        store   e3,(a1)+
        store   e4,(a1)+
        store   e5,(a1)+
        dbra    d0,.blk
        add.l   d4,a0
        add.l   d6,a1
        dbra    d3,.row
.exit:  movem.l (sp)+,d2-d7/a2-a3
        rts

; ----------------------------------------------------------------------------
; _BlitAdd24 - 24-bit RGB888 Saturating Additive Blit (8-pixel block)
; ----------------------------------------------------------------------------
_BlitAdd24:
        movem.l d2-d7/a2-a3,-(sp)
        bsr     _Clip24
        beq     .exit
        lsr.l   #3,d2
        beq     .exit
        move.l  d2,d5
        mulu.l  #24,d5
        sub.l   d5,d4
        move.l  #SCR_PITCH,d6
        sub.l   d5,d6
        lea     zero_q(pc),a2
        load    (a2),e15
        subq.l  #1,d2
        subq.l  #1,d3
.row:   move.l  d2,d0
.blk:   load    (a0)+,e0
        load    (a0)+,e1
        load    (a0)+,e2
        load    (a1),e3
        load    8(a1),e4
        load    16(a1),e5
        vperm   #$80128345,e0,e15,e6
        vperm   #$067809AB,e0,e1,e7
        vperm   #$04560789,e1,e2,e8
        vperm   #$82348567,e2,e15,e9
        vperm   #$80128345,e3,e15,e10
        vperm   #$067809AB,e3,e4,e11
        vperm   #$04560789,e4,e5,e12
        vperm   #$82348567,e5,e15,e13
        paddusb e6,e10,e10
        paddusb e7,e11,e11
        paddusb e8,e12,e12
        paddusb e9,e13,e13
        vperm   #$1235679A,e10,e11,e3
        vperm   #$35679ABD,e11,e12,e4
        vperm   #$679ABDEF,e12,e13,e5
        store   e3,(a1)+
        store   e4,(a1)+
        store   e5,(a1)+
        dbra    d0,.blk
        add.l   d4,a0
        add.l   d6,a1
        dbra    d3,.row
.exit:  movem.l (sp)+,d2-d7/a2-a3
        rts

        cnop    0,8
zero_q: dc.l    0,0
key24_q:dc.l    $00FF00FF,$00FF00FF
rgb24_q:dc.l    $00FFFFFF,$00FFFFFF

; ----------------------------------------------------------------------------
; _BlitKey24 - Exact 24-bit RGB888 Color-Key ($FF00FF) Sprite Blit (8-px block)
;   Uses VPERM -> PCMPEQW + PAND -> VPERM mask pack -> STOREILM (zero dst read!)
; ----------------------------------------------------------------------------
_BlitKey24:
        movem.l d2-d7/a2-a3,-(sp)
        bsr     _Clip24
        beq     .exit
        lsr.l   #3,d2                   ; 8-pixel blocks
        beq     .exit
        move.l  d2,d5
        mulu.l  #24,d5
        sub.l   d5,d4                   ; src_mod
        move.l  #SCR_PITCH,d6
        sub.l   d5,d6                   ; dst_mod
        lea     rgb24_q(pc),a2
        load    (a2),e3
        lea     key24_q(pc),a2
        load    (a2),e14
        lea     zero_q(pc),a2
        load    (a2),e15
        subq.l  #1,d2
        subq.l  #1,d3
.row:   move.l  d2,d0
.blk:   load    (a0)+,e0
        load    (a0)+,e1
        load    (a0)+,e2
        vperm   #$80128345,e0,e15,e6
        vperm   #$067809AB,e0,e1,e7
        vperm   #$04560789,e1,e2,e8
        vperm   #$82348567,e2,e15,e9
        pand    e3,e7,e7
        pand    e3,e8,e8
        pcmpeqw e14,e6,e10
        pcmpeqw e14,e7,e11
        pcmpeqw e14,e8,e12
        pcmpeqw e14,e9,e13
        vperm   #$23016745,e10,e10,e6
        vperm   #$23016745,e11,e11,e7
        vperm   #$23016745,e12,e12,e8
        vperm   #$23016745,e13,e13,e9
        pand    e6,e10,e10
        pand    e7,e11,e11
        pand    e8,e12,e12
        pand    e9,e13,e13
        vperm   #$1235679A,e10,e11,e6
        vperm   #$35679ABD,e11,e12,e7
        vperm   #$679ABDEF,e12,e13,e8
        storeilm e0,e6,(a1)+
        storeilm e1,e7,(a1)+
        storeilm e2,e8,(a1)+
        dbra    d0,.blk
        add.l   d4,a0
        add.l   d6,a1
        dbra    d3,.row
.exit:  movem.l (sp)+,d2-d7/a2-a3
        rts
