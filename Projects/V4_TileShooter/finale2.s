; ============================================================================
; finale2.s - Stage 2 End-Boss Compact Live-Zoom Finale + Ping-Pong Tentacles
;   Loads RAM:stage2_zoom8.raw (8 x 1280x720x3 = 22,118,400 bytes = 21.09 MiB)
;     (4.4x smaller than old 92.29 MiB stage2_finale.raw!)
;     0..2 = open_t0/t1/t2  (3-frame ping-pong outer boss tentacles!)
;     3..5 = mouth_t0/t1/t2 (3-frame ping-pong INNER throat/Schlund tentacles!)
;     6    = tunnel, 7 = stomach
;   Builds fast 640x360x3 set in FastRAM (5.27 MiB) for silky 2x2 MOVE16 zoom!
;   Zero monitor mode switch: renders directly into the 1280x720x24 framebuffer.
; ============================================================================

        xdef    _Finale2Load
        xdef    _Finale2Free
        xdef    _Finale2Reset
        xdef    _Finale2Trigger
        xdef    _Finale2UpdateAndDraw
        xdef    _Finale2DrawLastFrame
        xdef    _Finale2ClearBlack
        xdef    _Finale2DrawPilot
        xdef    Finale2Active

        xref    ScrBack
        xref    _AudioPlaySFX
        xref    _BlitKey24
        xref    _BlitAdd24
        xref    PlayerX
        xref    PlayerY
        xref    ShipMidSpr
        xref    ThrusterSpr
        xref    ExplSpr

_LVOAllocVec    equ -684
_LVOFreeVec     equ -690
_LVOOpen        equ -30
_LVOClose       equ -36
_LVORead        equ -42
MODE_OLDFILE    equ 1005

SCR_W           equ 1280
SCR_H           equ 720
SCR_PITCH       equ SCR_W*3                 ; 3840
FRAME_BYTES     equ SCR_PITCH*SCR_H         ; 2,764,800
HALF_W          equ 640
HALF_H          equ 360
HALF_PITCH      equ HALF_W*3                ; 1920
HALF_BYTES      equ HALF_PITCH*HALF_H       ; 691,200
NUM_IMGS        equ 8
TOTAL_FULL      equ FRAME_BYTES*NUM_IMGS    ; 22,118,400 bytes (~21.1 MiB)
TOTAL_HALF      equ HALF_BYTES*NUM_IMGS     ; 5,529,600 bytes  (~5.27 MiB)
SFX_BURP        equ 11

MOUTH_TX        equ 680                     ; ship nose (680+128=808) stops right inside jaws!
MOUTH_TY        equ 325                     ; centered vertically in open boss maw
STOMACH_END_Z   equ 98304                   ; 1.50 * 65536 (held behind "BAD DAY")

        section code,code

_Finale2Load:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  a6,FinDosBase
        clr.l   FinFullMem
        clr.l   FinFullPtr
        clr.l   FinHalfMem
        clr.l   FinHalfPtr
        clr.l   FinLoaded
        bsr     _Finale2Reset

        lea     fin_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq     .fl_fail

        ; Temporary read buffer for 1280x720x24 pack (freed right after downsampling!)
        move.l  4.w,a6
        move.l  #TOTAL_FULL+64,d0
        move.l  #$10001,d1                  ; MEMF_PUBLIC | MEMF_CLEAR
        jsr     _LVOAllocVec(a6)
        move.l  d0,FinFullMem
        beq.s   .fl_close_fail
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,FinFullPtr

        move.l  FinDosBase(pc),a6
        move.l  d4,d1
        move.l  FinFullPtr(pc),d2
        move.l  #TOTAL_FULL,d3
        jsr     _LVORead(a6)
        move.l  d0,d5
        move.l  d4,d1
        jsr     _LVOClose(a6)
        cmp.l   #TOTAL_FULL,d5
        bne.s   .fl_free_fail

        ; Allocate compact 640x360x24 runtime buffer (5.27 MiB!)
        move.l  4.w,a6
        move.l  #TOTAL_HALF+64,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,FinHalfMem
        beq.s   .fl_free_fail
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,FinHalfPtr

        ; 2x2 downsample 8 frames into FinHalfPtr
        move.l  FinFullPtr(pc),a0
        move.l  FinHalfPtr(pc),a1
        moveq   #NUM_IMGS-1,d6
.bi:    move.l  #HALF_H-1,d5
.by:    move.l  a0,a2
        move.l  #HALF_W-1,d4
.bx:    move.b  0(a2),(a1)+
        move.b  1(a2),(a1)+
        move.b  2(a2),(a1)+
        addq.l  #6,a2
        dbra    d4,.bx
        add.l   #SCR_PITCH*2,a0
        dbra    d5,.by
        dbra    d6,.bi

        ; Free temporary 21.1 MiB full buffer immediately! (Only 5.27 MiB stays in RAM!)
        move.l  FinFullMem(pc),d0
        clr.l   FinFullMem
        clr.l   FinFullPtr
        move.l  d0,a1
        move.l  4.w,a6
        jsr     _LVOFreeVec(a6)

        move.l  #1,FinLoaded
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

.fl_free_fail:
        bsr     _Finale2Free
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts
.fl_close_fail:
        move.l  FinDosBase(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
.fl_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

_Finale2Free:
        movem.l d2-d7/a2-a6,-(sp)
        clr.l   FinLoaded
        bsr     _Finale2Reset
        move.l  4.w,a6
        move.l  FinFullMem(pc),d0
        beq.s   .ff_h
        clr.l   FinFullMem
        clr.l   FinFullPtr
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.ff_h:  move.l  FinHalfMem(pc),d0
        beq.s   .ff_done
        clr.l   FinHalfMem
        clr.l   FinHalfPtr
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.ff_done:
        movem.l (sp)+,d2-d7/a2-a6
        rts

_Finale2Reset:
        clr.l   Finale2Active
        clr.l   FinState
        clr.l   FinTick
        rts

_Finale2Trigger:
        tst.l   Finale2Active(pc)
        bne.s   .ft_done
        move.l  #1,Finale2Active
        move.l  #1,FinState
        clr.l   FinTick
        move.l  PlayerX,FinStartX
        move.l  PlayerY,FinStartY
.ft_done:
        rts

; ----------------------------------------------------------------------------
; _Finale2UpdateAndDraw -> d0 = 0 inactive, 1 rendered frame, 2 finished!
; ----------------------------------------------------------------------------
_Finale2UpdateAndDraw:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  FinState(pc),d0
        beq     .fu_inactive

        tst.l   FinLoaded(pc)
        bne.s   .fu_go
        moveq   #SFX_BURP,d0
        move.l  #255,d1
        bsr     _AudioPlaySFX
        clr.l   FinState
        clr.l   Finale2Active
        moveq   #2,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

.fu_go:
        addq.l  #1,FinTick
        move.l  FinState(pc),d0
        cmp.l   #1,d0
        beq.s   .st_open
        cmp.l   #2,d0
        beq     .st_pull
        cmp.l   #3,d0
        beq     .st_grab
        cmp.l   #4,d0
        beq     .st_dive
        clr.l   FinState
        clr.l   Finale2Active
        moveq   #2,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

.st_open:
        ; State 1 (32 frames = 0.64s): Boss opens maw, outer tentacles ping-pong (0->1->2->1)
        move.l  FinTick(pc),d0
        bsr     get_pingpong_012
        move.l  d0,FinImgA
        move.l  #69,FinCxPct
        move.l  #45,FinCyPct
        move.l  FinTick(pc),d0
        mulu.l  #164,d0                     ; 1.00 -> 1.08
        add.l   #65536,d0
        move.l  d0,FinZoom
        clr.l   FinBlend
        bsr     render_zoom_2x
        bsr     draw_pull_ship
        cmp.l   #32,FinTick(pc)
        blt     .fu_active
        move.l  #2,FinState
        clr.l   FinTick
        move.l  PlayerX,FinStartX
        move.l  PlayerY,FinStartY
        bra     .fu_active

.st_pull:
        ; State 2 (75 frames = 1.5s): Real ship pulled into maw while tentacles keep writhing!
        move.l  FinTick(pc),d0
        bsr     get_pingpong_012
        move.l  d0,FinImgA
        move.l  #69,FinCxPct
        move.l  #45,FinCyPct
        move.l  #70778,FinZoom              ; 1.08
        clr.l   FinBlend
        bsr     render_zoom_2x

        ; Lerp PlayerX/PlayerY -> (MOUTH_TX, MOUTH_TY) over 75 frames
        move.l  FinTick(pc),d2
        cmp.l   #75,d2
        ble.s   .sp_t
        move.l  #75,d2
.sp_t:  move.l  #MOUTH_TX,d0
        sub.l   FinStartX(pc),d0
        muls.l  d2,d0
        divs.l  #75,d0
        add.l   FinStartX(pc),d0
        move.l  d0,PlayerX

        move.l  #MOUTH_TY,d0
        sub.l   FinStartY(pc),d0
        muls.l  d2,d0
        divs.l  #75,d0
        add.l   FinStartY(pc),d0
        move.l  d0,PlayerY

        bsr     draw_pull_ship

        ; Periodic electric sparks as tentacles grab the ship!
        move.l  FinTick(pc),d0
        btst    #1,d0
        beq.s   .sp_nospk
        lea     ExplSpr,a0
        move.l  ScrBack,a1
        move.l  PlayerX,d0
        add.l   #72,d0
        move.l  PlayerY,d1
        addq.l  #8,d1
        moveq   #48,d2
        moveq   #48,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
.sp_nospk:
        cmp.l   #75,FinTick(pc)
        blt     .fu_active
        move.l  #3,FinState
        clr.l   FinTick
        bra     .fu_active

.st_grab:
        ; State 3 (10 frames = 0.20s): Fast swallow push-in -> SFX_BURP!
        move.l  #2,FinImgA
        move.l  #69,FinCxPct
        move.l  #45,FinCyPct
        move.l  FinTick(pc),d0
        mulu.l  #1050,d0                    ; 1.08 -> 1.24
        add.l   #70778,d0
        move.l  d0,FinZoom
        clr.l   FinBlend
        bsr     render_zoom_2x
        cmp.l   #10,FinTick(pc)
        blt     .fu_active
        move.l  #4,FinState
        clr.l   FinTick
        moveq   #SFX_BURP,d0
        move.l  #255,d1
        bsr     _AudioPlaySFX
        bra     .fu_active

.st_dive:
        ; State 4 (135 frames): Throat dive with INNER ping-pong tentacles & 50/50 transitions!
        move.l  FinTick(pc),d0
        subq.l  #1,d0
        clr.l   FinBlend
        move.l  #50,FinCxPct
        move.l  #50,FinCyPct

        ; 0..49: mouth zoom (1.08 -> 2.15) with 3-frame ping-pong INNER tentacles (3->4->5->4)
        cmp.l   #50,d0
        bge.s   .sd_tun
        move.l  d0,d1
        bsr     get_pingpong_012
        addq.l  #3,d0                       ; 3, 4, 5, 4
        move.l  d0,FinImgA
        move.l  #6,FinImgB                  ; tunnel for 50/50 blend
        cmp.l   #38,d1
        blt.s   .sd_mnb
        move.l  #1,FinBlend
.sd_mnb:
        move.l  d1,d0
        mulu.l  #1400,d0
        add.l   #70778,d0
        move.l  d0,FinZoom
        bra.s   .sd_draw

        ; 50..99: tunnel zoom (1.16 -> 2.34)
.sd_tun:
        cmp.l   #100,d0
        bge.s   .sd_sto
        sub.l   #50,d0
        move.l  #6,FinImgA
        move.l  #7,FinImgB
        cmp.l   #38,d0
        blt.s   .sd_tnb
        move.l  #1,FinBlend
.sd_tnb:
        mulu.l  #1546,d0
        add.l   #76022,d0
        move.l  d0,FinZoom
        bra.s   .sd_draw

        ; 100..134: stomach zoom (1.14 -> 1.50)
.sd_sto:
        sub.l   #100,d0
        cmp.l   #34,d0
        ble.s   .sd_sc
        moveq   #34,d0
.sd_sc: move.l  #7,FinImgA
        move.l  #7,FinImgB
        mulu.l  #694,d0
        add.l   #74711,d0
        move.l  d0,FinZoom

.sd_draw:
        bsr     render_zoom_2x
        cmp.l   #135,FinTick(pc)
        blt.s   .fu_active
        move.l  #5,FinState                 ; next call finishes cleanly -> BAD DAY!

.fu_active:
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts
.fu_inactive:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; _Finale2DrawLastFrame -> d0 = fade alpha (0..32, 32=full, 0=pure black)
;   Returns d0 = 1 if stomach frame drawn (with fade), 0 if not loaded
; ----------------------------------------------------------------------------
_Finale2DrawLastFrame:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  d0,d7                       ; save alpha (0..32)
        tst.l   FinLoaded(pc)
        beq.s   .dl_none
        tst.l   d7
        ble.s   .dl_black
        move.l  #7,FinImgA
        move.l  #7,FinImgB
        clr.l   FinBlend
        move.l  #50,FinCxPct
        move.l  #50,FinCyPct
        move.l  #STOMACH_END_Z,FinZoom
        bsr     render_zoom_2x
        cmp.l   #32,d7
        bge.s   .dl_ok
        ; Fast integer fade toward pure black: (byte * alpha) >> 5, 4 bytes at a time
        move.l  ScrBack,a0
        move.l  #FRAME_BYTES/4,d6           ; 691,200 longs (32-bit counter!)
.fd_lp: move.l  (a0),d2
        moveq   #0,d3
        ; Byte 3 (LSB)
        moveq   #0,d1
        move.b  d2,d1
        mulu.w  d7,d1
        lsr.w   #5,d1
        move.b  d1,d3
        ; Byte 2
        lsr.l   #8,d2
        moveq   #0,d1
        move.b  d2,d1
        mulu.w  d7,d1
        lsr.w   #5,d1
        lsl.w   #8,d1
        or.w    d1,d3
        ; Byte 1
        lsr.l   #8,d2
        moveq   #0,d1
        move.b  d2,d1
        mulu.w  d7,d1
        lsr.w   #5,d1
        swap    d3
        move.b  d1,d3
        ; Byte 0 (MSB)
        lsr.l   #8,d2
        moveq   #0,d1
        move.b  d2,d1
        mulu.w  d7,d1
        lsr.w   #5,d1
        lsl.w   #8,d1
        or.w    d1,d3
        swap    d3
        move.l  d3,(a0)+
        subq.l  #1,d6
        bne.s   .fd_lp
.dl_ok: moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts
.dl_black:
        bsr     _Finale2ClearBlack
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts
.dl_none:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; _Finale2DrawPilot - d0 = tick -> draws subtly animated 3-frame ping-pong
;   pilot cockpit (640x360x24 -> 1280x720x24 via 2x2 + MOVE16!)
; ----------------------------------------------------------------------------
_Finale2DrawPilot:
        movem.l d2-d7/a2-a4,-(sp)
        lsr.l   #3,d0                       ; step every 8 frames (~6 Hz gentle pulse)
        and.l   #3,d0                       ; 0, 1, 2, 3
        cmp.l   #3,d0
        bne.s   .dp_ok
        moveq   #1,d0                       ; ping-pong: 3 -> 1!
.dp_ok: mulu.l  #HALF_BYTES,d0
        lea     PilotFrames,a0
        add.l   d0,a0
        move.l  ScrBack,a1

        move.l  #HALF_H-1,d7
.dp_r:  move.l  a1,a4
        move.l  #159,d3                     ; 160 x 4 = 640 source px -> 1280 dst px
.dp_x:  move.b  0(a0),(a1)+
        move.b  1(a0),(a1)+
        move.b  2(a0),(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  0(a0),(a1)+
        move.b  1(a0),(a1)+
        move.b  2(a0),(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  0(a0),(a1)+
        move.b  1(a0),(a1)+
        move.b  2(a0),(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  0(a0),(a1)+
        move.b  1(a0),(a1)+
        move.b  2(a0),(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        dbra    d3,.dp_x

        moveq   #59,d3                      ; duplicate row via 60 x (4 x MOVE16) = 3840B
.dp_m:  move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        dbra    d3,.dp_m
        dbra    d7,.dp_r

        movem.l (sp)+,d2-d7/a2-a4
        rts

; ----------------------------------------------------------------------------
; _Finale2ClearBlack - Fill ScrBack with pure black via MOVE16 (< 0.5 ms!)
; ----------------------------------------------------------------------------
_Finale2ClearBlack:
        movem.l d0-d1/a0-a1,-(sp)
        move.l  ScrBack,a0
        move.l  #(FRAME_BYTES/64)-1,d1      ; 43,200 x 64B
        moveq   #0,d0
.cb_lp: move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        move.l  d0,(a0)+
        dbra    d1,.cb_lp
        movem.l (sp)+,d0-d1/a0-a1
        rts

; get_pingpong_012: d0=tick -> d0 in {0, 1, 2, 1} stepping every 4 frames
get_pingpong_012:
        lsr.l   #2,d0
        and.l   #3,d0
        cmp.l   #3,d0
        bne.s   .gp_ok
        moveq   #1,d0
.gp_ok: rts

; Draw real ship + double thruster flare during automatic pull-in!
draw_pull_ship:
        lea     ThrusterSpr,a0
        move.l  ScrBack,a1
        move.l  PlayerX,d0
        sub.l   #28,d0
        move.l  PlayerY,d1
        add.l   #24,d1
        moveq   #32,d2
        moveq   #16,d3
        move.l  #32*3,d4
        bsr     _BlitAdd24
        lea     ShipMidSpr,a0
        move.l  ScrBack,a1
        move.l  PlayerX,d0
        move.l  PlayerY,d1
        move.l  #128,d2
        moveq   #64,d3
        move.l  #128*3,d4
        bsr     _BlitKey24
        rts

; ----------------------------------------------------------------------------
; render_zoom_2x: renders FinImgA (optional 50/50 blend with FinImgB) from
;   640x360x24 -> 1280x720x24 with MOVE16 row duplication!
; ----------------------------------------------------------------------------
render_zoom_2x:
        move.l  FinZoom(pc),d2
        moveq   #1,d1                       ; d1:d0 = 2^32
        clr.l   d0
        divu.l  d2,d1:d0
        move.l  d0,d6                       ; step (16.16)

        move.l  d6,d0
        mulu.l  #HALF_W,d0
        swap    d0
        and.l   #$FFFF,d0                   ; cw
        move.l  #HALF_W,d1
        sub.l   d0,d1
        move.l  FinCxPct(pc),d2
        move.l  #HALF_W,d3
        mulu.l  d2,d3
        divu.l  #100,d3
        lsr.l   #1,d0
        sub.l   d0,d3
        bge.s   .hx_ge
        moveq   #0,d3
.hx_ge: cmp.l   d1,d3
        ble.s   .hx_ok
        move.l  d1,d3
.hx_ok: move.l  d3,d4                       ; x0

        move.l  d6,d0
        mulu.l  #HALF_H,d0
        swap    d0
        and.l   #$FFFF,d0                   ; ch
        move.l  #HALF_H,d1
        sub.l   d0,d1
        move.l  FinCyPct(pc),d2
        move.l  #HALF_H,d3
        mulu.l  d2,d3
        divu.l  #100,d3
        lsr.l   #1,d0
        sub.l   d0,d3
        bge.s   .hy_ge
        moveq   #0,d3
.hy_ge: cmp.l   d1,d3
        ble.s   .hy_ok
        move.l  d1,d3
.hy_ok: move.l  d3,d5                       ; y0

        lea     FinXOffTbl(pc),a2
        move.l  d4,d0
        swap    d0
        clr.w   d0
        move.l  #HALF_W-1,d7
.bx2:   move.l  d0,d1
        swap    d1
        and.l   #$FFFF,d1
        mulu.l  #3,d1
        move.l  d1,(a2)+
        add.l   d6,d0
        dbra    d7,.bx2

        move.l  FinImgA(pc),d0
        mulu.l  #HALF_BYTES,d0
        move.l  FinHalfPtr(pc),a3
        add.l   d0,a3

        move.l  d5,d4
        swap    d4
        clr.w   d4
        move.l  ScrBack,a1

        tst.l   FinBlend(pc)
        bne     .do_blend

        move.l  #HALF_H-1,d7
.rowf:  move.l  d4,d0
        swap    d0
        and.l   #$FFFF,d0
        mulu.l  #HALF_PITCH,d0
        move.l  a3,a0
        add.l   d0,a0
        move.l  a1,a4
        lea     FinXOffTbl(pc),a2

        move.l  #159,d3
.pxf:   move.l  (a2)+,d2
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+
        move.l  (a2)+,d2
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+
        move.l  (a2)+,d2
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+
        move.l  (a2)+,d2
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+
        dbra    d3,.pxf

        moveq   #59,d3
.dupf:  move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        dbra    d3,.dupf
        add.l   d6,d4
        dbra    d7,.rowf
        rts

.do_blend:
        move.l  FinImgB(pc),d0
        mulu.l  #HALF_BYTES,d0
        move.l  FinHalfPtr(pc),a5
        add.l   d0,a5

        move.l  #HALF_H-1,d7
.rowb:  move.l  d4,d0
        swap    d0
        and.l   #$FFFF,d0
        mulu.l  #HALF_PITCH,d0
        move.l  a3,a0
        add.l   d0,a0
        move.l  a5,a6
        add.l   d0,a6
        move.l  a1,a4
        lea     FinXOffTbl(pc),a2

        move.l  #HALF_W-1,d3
.pxb:   move.l  (a2)+,d2
        move.l  (a0,d2.l),d0
        move.l  (a6,d2.l),d1
        and.l   #$FEFEFE00,d0
        and.l   #$FEFEFE00,d1
        lsr.l   #1,d0
        lsr.l   #1,d1
        add.l   d1,d0
        swap    d0
        rol.l   #8,d0
        move.l  d0,d1
        lsr.l   #8,d1
        move.b  d1,1(a1)
        move.b  d0,2(a1)
        move.b  d1,4(a1)
        move.b  d0,5(a1)
        lsr.l   #8,d1
        move.b  d1,0(a1)
        move.b  d1,3(a1)
        addq.l  #6,a1
        dbra    d3,.pxb

        moveq   #59,d3
.dupb:  move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        dbra    d3,.dupb
        add.l   d6,d4
        dbra    d7,.rowb
        rts

        section code,code
fin_name:       dc.b "RAM:stage2_zoom8.raw",0
        even
FinDosBase:     dc.l 0
FinFullMem:     dc.l 0
FinFullPtr:     dc.l 0
FinHalfMem:     dc.l 0
FinHalfPtr:     dc.l 0
FinLoaded:      dc.l 0
Finale2Active:  dc.l 0
FinState:       dc.l 0
FinTick:        dc.l 0
FinStartX:      dc.l 200
FinStartY:      dc.l 340
FinImgA:        dc.l 0
FinImgB:        dc.l 0
FinBlend:       dc.l 0
FinZoom:        dc.l 65536
FinCxPct:       dc.l 50
FinCyPct:       dc.l 50
        even
FinXOffTbl:     ds.l HALF_W

        section data,data
        cnop    0,8
PilotFrames:    incbin "assets/pilot_cockpit.raw"
