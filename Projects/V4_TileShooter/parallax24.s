; ============================================================================
; parallax24.s - Direct 2-Layer Seamless Parallax Engine for Apollo A6000
;   Variant 2: ZERO clr, ZERO ring-buffer, direct 16x16 tile redraw!
;   Reads PRX2 binary pack (RAM:parallax1.bin):
;     - Header (64 bytes, big-endian)
;     - Writable uint16 maps (L0 29x160, Ceil 14x120, Floor 13x120, 3x Pillar 29x16)
;     - 32-byte anim descriptors (cluster-aligned 3-phase FrameCount % 3)
;     - Pre-oriented 768B RGB888 tiles: 0=skip, 1..NumOp=opaque, >NumOp=colorkey
; ============================================================================

        xdef    _ParallaxLoad
        xdef    _ParallaxFree
        xdef    _ParallaxUpdateAnims
        xdef    _ParallaxDraw
        xdef    _ParallaxIsSolid
        xdef    HasParallax
        xdef    PrxIsPano
        xref    ScrBack

_LVOAllocVec    equ -684
_LVOFreeVec     equ -690
_LVOOpen        equ -30
_LVOClose       equ -36
_LVORead        equ -42
_LVOSeek        equ -66
MODE_OLDFILE    equ 1005
OFFSET_END      equ 1
OFFSET_BEGIN    equ -1

SCR_W           equ 1280
SCR_H           equ 720
SCR_PITCH       equ 3840                ; 1280 * 3
VIS_Y0          equ 112                 ; ty=7 * 16 (L0 & Pillars top)
FLOOR_Y         equ 476                 ; 8 #FF00FF pad rows -> visible at y=484
HUD_Y           equ 680

L0_COLS         equ 160
L0_ROWS         equ 29
L0_STRIP_W      equ 2560
L0_STRIP_H      equ 464                 ; 29 * 16
L0_STRIP_PITCH  equ 7680                ; 2560 * 3
L0_STRIP_SIZE   equ L0_STRIP_PITCH*L0_STRIP_H+128 ; 3.40 MiB
L0_MAP_BYTES    equ L0_ROWS*L0_COLS*2   ; 9280 bytes
CEIL_COLS       equ 120
CEIL_ROWS       equ 14
FLOOR_COLS      equ 120
FLOOR_ROWS      equ 13
PIL_COLS        equ 16
PIL_ROWS        equ 29

PRX_MAGIC       equ $50525832           ; "PRX2"

        section code,code

; ----------------------------------------------------------------------------
; _ParallaxLoad - Load RAM:parallax1.bin (a6 = DosBase) -> d0 = 1 OK, 0 Fail
; ----------------------------------------------------------------------------
_ParallaxLoad:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  a6,PrxDosBase
        clr.l   HasParallax
        clr.l   PrxRawMem

        ; Prefer RAM:parallax2.bin (Stage 2 panorama) if present, else RAM:parallax1.bin!
        lea     prx2_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        bne.s   .pl_opened
        lea     prx_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq     .pl_fail
.pl_opened:

        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_END,d3
        jsr     _LVOSeek(a6)
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_BEGIN,d3
        jsr     _LVOSeek(a6)
        move.l  d0,d5                   ; file size
        cmp.l   #64,d5
        blt     .pl_close_fail

        move.l  4.w,a6
        move.l  d5,d0
        add.l   #64,d0
        move.l  #$10001,d1              ; MEMF_PUBLIC | MEMF_CLEAR
        jsr     _LVOAllocVec(a6)
        move.l  d0,PrxRawMem
        beq     .pl_close_fail

        ; 64-byte align PrxPtr
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,PrxPtr

        move.l  PrxDosBase(pc),a6
        move.l  d4,d1
        move.l  d0,d2
        move.l  d5,d3
        jsr     _LVORead(a6)
        move.l  d0,d6
        move.l  d4,d1
        jsr     _LVOClose(a6)
        cmp.l   d5,d6
        bne     .pl_free_fail

        ; Parse PRX2 header (big-endian)
        move.l  PrxPtr(pc),a0
        cmp.l   #PRX_MAGIC,(a0)
        bne     .pl_free_fail

        moveq   #0,d0
        move.w  4(a0),d0
        move.l  d0,PrxTotalTiles
        moveq   #0,d0
        move.w  6(a0),d0
        move.l  d0,PrxNumOpaque
        moveq   #0,d0
        move.w  26(a0),d0
        move.l  d0,PrxNumAnims

        ; Dynamic L0 dimensions (Stage 1: 160x29+layers, Stage 2 pano: 284x45, ceil_rows=0)
        moveq   #0,d0
        move.w  8(a0),d0                ; l0_cols
        move.l  d0,PrxL0Cols
        lsl.l   #4,d0
        move.l  d0,PrxL0W
        mulu.l  #3,d0
        move.l  d0,PrxL0Pitch
        moveq   #0,d1
        move.w  10(a0),d1               ; l0_rows
        move.l  d1,PrxL0Rows
        lsl.l   #4,d1
        move.l  d1,PrxL0H
        move.l  PrxL0Cols(pc),d0
        mulu.l  PrxL0Rows(pc),d0
        add.l   d0,d0
        move.l  d0,PrxL0MapBytes
        clr.l   PrxIsPano
        tst.w   14(a0)                  ; ceil_rows == 0 -> full-height panoramic Stage 2!
        bne.s   .pl_not_pano
        move.l  #1,PrxIsPano
.pl_not_pano:

        move.l  28(a0),d0               ; OffMaps
        add.l   a0,d0
        move.l  d0,PrxMaps
        move.l  d0,a1
        move.l  a1,PrxL0Map
        add.l   PrxL0MapBytes(pc),a1
        move.l  a1,PrxCeilMap
        add.l   #CEIL_ROWS*CEIL_COLS*2,a1
        move.l  a1,PrxFloorMap
        add.l   #FLOOR_ROWS*FLOOR_COLS*2,a1
        move.l  a1,PrxPil0Map
        add.l   #PIL_ROWS*PIL_COLS*2,a1
        move.l  a1,PrxPil1Map
        add.l   #PIL_ROWS*PIL_COLS*2,a1
        move.l  a1,PrxPil2Map

        move.l  32(a0),d0               ; OffAnims
        add.l   a0,d0
        move.l  d0,PrxAnims
        move.l  36(a0),d0               ; OffTiles
        add.l   a0,d0
        move.l  d0,PrxTiles

        ; Allocate & bake linear L0Strip (Stage 1: 3.40 MiB, Stage 2 pano: ~9.36 MiB)
        move.l  4.w,a6
        move.l  PrxL0Pitch(pc),d0
        mulu.l  PrxL0H(pc),d0
        add.l   #128,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,L0StripRaw
        beq     .pl_free_fail
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,L0StripPtr
        bsr     bake_l0_strip

        move.l  #1,HasParallax
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

.pl_close_fail:
        move.l  PrxDosBase(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
        bra.s   .pl_fail
.pl_free_fail:
        bsr     _ParallaxFree
.pl_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; _ParallaxFree - Free PRX2 memory
; ----------------------------------------------------------------------------
_ParallaxFree:
        movem.l d2-d7/a2-a6,-(sp)
        clr.l   HasParallax
        move.l  4.w,a6
        move.l  L0StripRaw(pc),d0
        beq.s   .pf_prx
        clr.l   L0StripRaw
        clr.l   L0StripPtr
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.pf_prx:
        move.l  PrxRawMem(pc),d0
        beq.s   .pf_done
        clr.l   PrxRawMem
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.pf_done:
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; bake_l0_strip - Pre-render all 29x160 Layer 0 tiles into linear 2560x464 L0Strip
; ----------------------------------------------------------------------------
bake_l0_strip:
        movem.l d2-d7/a2-a5,-(sp)
        move.l  PrxL0Map(pc),a2
        move.l  L0StripPtr(pc),a3
        move.l  PrxTiles(pc),a5
        move.l  PrxL0Pitch(pc),d2
        move.l  d2,d3
        sub.l   #48,d3                  ; row stride delta
        move.l  d2,d6
        lsl.l   #4,d6                   ; 16 * pitch
        move.l  PrxL0Rows(pc),d4
        subq.l  #1,d4
.bls_r:
        move.l  a3,a4
        move.l  PrxL0Cols(pc),d5
        subq.l  #1,d5
.bls_c:
        moveq   #0,d0
        move.w  (a2)+,d0
        move.l  d0,d1
        add.l   d1,d1
        add.l   d0,d1
        lsl.l   #8,d1
        move.l  a5,a0
        add.l   d1,a0
        move.l  a4,a1
        moveq   #15,d7
.bls_p:
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        add.l   d3,a1
        dbra    d7,.bls_p
        add.l   #48,a4
        dbra    d5,.bls_c
        add.l   d6,a3
        dbra    d4,.bls_r
        movem.l (sp)+,d2-d7/a2-a5
        rts

; ----------------------------------------------------------------------------
; _ParallaxUpdateAnims - Cluster-aligned 3-phase animation index update
;   d0 = FrameCount (0 pixel blits! Updates uint16 tile IDs in live maps!)
; ----------------------------------------------------------------------------
_ParallaxUpdateAnims:
        movem.l d2-d7/a2-a4,-(sp)
        tst.l   HasParallax(pc)
        beq     .ua_done
        move.l  PrxNumAnims(pc),d7
        beq     .ua_done

        move.l  d0,d6                   ; d6 = FrameCount
        move.l  d0,d2
        moveq   #0,d3
        divu.l  #3,d3:d2                ; d3 = FrameCount % 3 (stagger phase)
        move.l  d3,d5                   ; d5 = cur_phase (0..2)

        move.l  PrxAnims(pc),a0
        move.l  PrxMaps(pc),a1
        lea     PingPong14Tbl(pc),a2
        subq.l  #1,d7
.ua_lp:
        moveq   #0,d0
        move.b  4(a0),d0                ; stagger_phase
        cmp.l   d5,d0
        bne.s   .ua_nxt

        moveq   #0,d4
        move.b  5(a0),d4                ; mode: 0=pingpong14, 1=loop12, 2=spark8
        moveq   #0,d1
        move.b  6(a0),d1                ; cadence
        moveq   #0,d2
        move.b  7(a0),d2                ; phase_off

        tst.l   d4
        beq.s   .ua_pp14
        cmp.l   #1,d4
        beq.s   .ua_lp12
        ; mode 2: spark8 (t = (FrameCount + phase_off) % 110; step = t / cadence)
        move.l  d6,d0
        add.l   d2,d0
        moveq   #0,d3
        divu.l  #110,d3:d0              ; d3 = t (0..109)
        moveq   #0,d4
        divu.l  d1,d4:d3                ; d3 = step
        cmp.l   #7,d3
        blo.s   .ua_sp_on
        moveq   #0,d3
        bra.s   .ua_wr
.ua_sp_on:
        addq.l  #1,d3                   ; f1..f7
        bra.s   .ua_wr

.ua_pp14:
        move.l  d6,d0
        moveq   #0,d3
        divu.l  d1,d3:d0                ; d0 = FrameCount / cadence
        add.l   d2,d0                   ; + phase_off
        moveq   #0,d3
        divu.l  #14,d3:d0               ; d3 = step (0..13)
        moveq   #0,d4
        move.b  (a2,d3.l),d4            ; lookup PingPong14Tbl[step]
        move.l  d4,d3
        bra.s   .ua_wr

.ua_lp12:
        move.l  d6,d0
        moveq   #0,d3
        divu.l  d1,d3:d0                ; d0 = FrameCount / cadence
        add.l   d2,d0                   ; + phase_off
        moveq   #0,d3
        divu.l  #12,d3:d0               ; d3 = f (0..11)

.ua_wr:
        move.l  (a0),d0                 ; map_byte_off
        moveq   #0,d2
        move.w  8(a0,d3.l*2),d2         ; new uint16 tile ID
        cmp.w   (a1,d0.l),d2
        beq.s   .ua_nxt                 ; unchanged -> skip L0Strip update!
        move.w  d2,(a1,d0.l)            ; write new uint16 tile ID!

        ; If Layer 0 animated tile (map_byte_off < PrxL0MapBytes), patch L0Strip directly!
        cmp.l   PrxL0MapBytes(pc),d0
        bhs.s   .ua_nxt
        movem.l d0-d7/a0-a1,-(sp)
        lsr.l   #1,d0                   ; tile index = ty * l0_cols + tx
        moveq   #0,d3
        divu.l  PrxL0Cols(pc),d3:d0     ; d0 = ty, d3 = tx
        move.l  PrxL0Pitch(pc),d4
        move.l  d4,d6
        lsl.l   #4,d6                   ; 16 * pitch
        mulu.l  d6,d0
        mulu.l  #48,d3
        add.l   d3,d0
        move.l  L0StripPtr(pc),a1
        add.l   d0,a1                   ; dst in L0Strip
        sub.l   #48,d4                  ; pitch - 48
        ; src = PrxTiles + new_tid * 768
        move.l  d2,d1
        add.l   d1,d1
        add.l   d2,d1
        lsl.l   #8,d1
        move.l  PrxTiles(pc),a0
        add.l   d1,a0
        moveq   #15,d7
.ua_l0b:
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        add.l   d4,a1
        dbra    d7,.ua_l0b
        movem.l (sp)+,d0-d7/a0-a1
.ua_nxt:
        add.l   #32,a0
        dbra    d7,.ua_lp
.ua_done:
        movem.l (sp)+,d2-d7/a2-a4
        rts

; ----------------------------------------------------------------------------
; _ParallaxDraw - Direct 2-layer parallax render into ScrBack (NO clr!)
;   d0 = CamX (world pixels)
; ----------------------------------------------------------------------------
_ParallaxDraw:
        movem.l d2-d7/a2-a6,-(sp)
        tst.l   HasParallax(pc)
        beq     .pd_done

        move.l  d0,CurPrxCamX
        tst.l   PrxIsPano(pc)
        beq.s   .pd_stage1
        ; === Stage 2 Full-Height Panorama (4544x720, STOPS at fixed Boss Arena!) ===
        move.l  PrxL0W(pc),d1
        sub.l   #SCR_W,d1               ; max_cam = 4544 - 1280 = 3264
        cmp.l   d1,d0
        ble.s   .pano_cx_ok
        move.l  d1,d0
.pano_cx_ok:
        tst.l   d0
        bge.s   .pano_cx_ok2
        moveq   #0,d0
.pano_cx_ok2:
        move.l  L0StripPtr(pc),a0
        mulu.l  #3,d0
        add.l   d0,a0
        move.l  ScrBack,a1
        move.l  PrxL0Pitch(pc),d3
        sub.l   #SCR_PITCH,d3           ; row stride delta
        move.l  #SCR_H-1,d4             ; 720 rows!
.pano_r:
        moveq   #59,d0                  ; 60 x (4 x MOVE16) = 3840 bytes/row
.pano_m:move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        dbra    d0,.pano_m
        add.l   d3,a0
        dbra    d4,.pano_r
        bra     .pd_done

.pd_stage1:
        move.l  PrxTiles(pc),a5
        move.l  PrxNumOpaque(pc),d6

        ; Preload AMMX colorkey constants once for entire frame
        lea     rgb24_q(pc),a2
        load    (a2),e3
        lea     key24_q(pc),a2
        load    (a2),e14
        lea     zero_q(pc),a2
        load    (a2),e15

        ; === 1) Layer 0 Deep Background from linear L0Strip (240 x MOVE16/row!) ===
        move.l  CurPrxCamX(pc),d0
        lsr.l   #1,d0                   ; CamX / 2
        moveq   #0,d2
        divu.l  #L0_STRIP_W,d2:d0       ; d2 = x0 (0..2559)
        move.l  ScrBack,a1
        add.l   #VIS_Y0*SCR_PITCH,a1
        move.l  L0StripPtr(pc),a0
        move.l  #L0_STRIP_H-1,d4

        cmp.l   #1280,d2
        bgt.s   .l0_wrap

        ; Linear non-wrapping fast path: 60 x (4 x MOVE16) = 3840 bytes/row!
        move.l  d2,d0
        mulu.l  #3,d0
        add.l   d0,a0
        move.l  #L0_STRIP_PITCH-SCR_PITCH,d3 ; 3840 bytes stride delta
.l0_fast_r:
        moveq   #59,d0
.l0_fm: move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        dbra    d0,.l0_fm
        add.l   d3,a0
        dbra    d4,.l0_fast_r
        bra.s   .l0_done

.l0_wrap:
        ; Wrapping row path: part1 = (2560 - x0)*3 bytes, part2 = (x0 - 1280)*3 bytes
        move.l  d2,d0
        mulu.l  #3,d0
        move.l  d0,L0X0Bytes            ; save x0*3 for next-row advance
        add.l   d0,a0                   ; row start in L0Strip
        move.l  #L0_STRIP_W,d0
        sub.l   d2,d0
        mulu.l  #3,d0                   ; p1_bytes
        move.l  d0,L0P1Bytes
        move.l  #SCR_PITCH,d1
        sub.l   d0,d1                   ; p2_bytes
        move.l  d1,L0P2Bytes
        move.l  d0,d2
        lsr.l   #4,d2                   ; p1_blocks16
        and.l   #15,d0                  ; p1_tail
        move.l  d2,L0P1Blk
        move.l  d0,L0P1Tail
        move.l  d1,d2
        lsr.l   #4,d2                   ; p2_blocks16
        and.l   #15,d1                  ; p2_tail
        move.l  d2,L0P2Blk
        move.l  d1,L0P2Tail
        move.l  L0StripPtr(pc),a2       ; base of row 0 in L0Strip

.l0_wr_r:
        ; Part 1 (from x0 to 2560)
        move.l  L0P1Blk(pc),d0
        beq.s   .l0_w1t
        subq.l  #1,d0
.l0_w1m:move16  (a0)+,(a1)+
        dbra    d0,.l0_w1m
.l0_w1t:move.l  L0P1Tail(pc),d1
        beq.s   .l0_w2
        dc.w    $04d0,$1411             ; MOVE16.count d1,(a0),(a1)
        add.l   d1,a0
        add.l   d1,a1
.l0_w2:
        ; Part 2 (from 0 to x0 - 1280) — save a0 in a4 so MOVE16.count uses (a0)
        move.l  a0,a4
        move.l  a2,a0
        move.l  L0P2Blk(pc),d0
        beq.s   .l0_w2t
        subq.l  #1,d0
.l0_w2m:move16  (a0)+,(a1)+
        dbra    d0,.l0_w2m
.l0_w2t:move.l  L0P2Tail(pc),d1
        beq.s   .l0_wnxt
        dc.w    $04d0,$1411             ; MOVE16.count d1,(a0),(a1)
        add.l   d1,a0
        add.l   d1,a1
.l0_wnxt:
        move.l  a4,a0
        add.l   L0X0Bytes(pc),a0        ; advance (y+1)*7680 -> (y+1)*7680 + x0*3!
        add.l   #L0_STRIP_PITCH,a2
        dbra    d4,.l0_wr_r

.l0_done:

        ; === 2) Layer 1C Pillars (6 slots across 7680px LCM period, y=112..575) ===
        move.l  CurPrxCamX(pc),d0
        moveq   #0,d2
        divu.l  #7680,d2:d0             ; d2 = cam_x % 7680
        move.l  d2,CurCamMod7680

        lea     PillarSlots(pc),a6
        moveq   #5,d4
.pil_lp:
        movem.l d4/a6,-(sp)
        move.l  (a6),d0                 ; world_x
        sub.l   CurCamMod7680(pc),d0    ; sx
        cmp.l   #-300,d0
        bge.s   .pil_hi
        add.l   #7680,d0
        bra.s   .pil_chk
.pil_hi:
        cmp.l   #7380,d0
        ble.s   .pil_chk
        sub.l   #7680,d0
.pil_chk:
        cmp.l   #-256,d0
        ble.s   .pil_skip
        cmp.l   #SCR_W,d0
        bge.s   .pil_skip
        move.l  4(a6),d1                ; pillar index 0..2
        bsr     draw_pillar
.pil_skip:
        movem.l (sp)+,d4/a6
        addq.l  #8,a6
        dbra    d4,.pil_lp

        ; === 3) Layer 1A Ceiling (1.0x speed, 14 rows at y=0..223) ===
        move.l  CurPrxCamX(pc),d0
        moveq   #0,d2
        divu.l  #1920,d2:d0             ; d2 = x1 (0..1919)
        move.l  d2,d3
        lsr.l   #4,d3                   ; tx1 (0..119)
        and.l   #15,d2                  ; sub_x (0..15)
        move.l  d2,L1SubX
        move.l  d3,L1Tx1

        move.l  PrxCeilMap(pc),a2
        move.l  ScrBack,a3
        move.l  #CEIL_ROWS,d0
        move.l  #15,LastRowH            ; row 13 draws 16 scanlines
        bsr     draw_strip_l1

        ; === 4) Layer 1B Floor (1.0x speed, 13 rows at y=476..679, row 12 = 12 lines!) ===
        move.l  PrxFloorMap(pc),a2
        move.l  ScrBack,a3
        add.l   #FLOOR_Y*SCR_PITCH,a3
        move.l  #FLOOR_ROWS,d0
        move.l  #11,LastRowH            ; row 12 draws 12 scanlines (y=668..679) -> HUD safe!
        bsr     draw_strip_l1

.pd_done:
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; draw_strip_l1 - Draw wrapping 120-col strip (Ceil or Floor)
;   a2 = map ptr, a3 = ScrBack row ptr, d0 = num_rows, LastRowH = last row dbra
;   Uses L1Tx1, L1SubX, a5=PrxTiles, d6=PrxNumOpaque
; ----------------------------------------------------------------------------
draw_strip_l1:
        movem.l d2-d5/d7/a2-a4,-(sp)
        move.l  d0,d4
        subq.l  #1,d4                   ; row counter (counts down to 0)
.s1_row:
        moveq   #15,d0
        tst.l   d4
        bne.s   .s1_rh
        move.l  LastRowH(pc),d0
.s1_rh:
        move.l  d0,CurRowH
        movem.l d4/a2-a3,-(sp)
        move.l  L1Tx1(pc),d3
        move.l  a3,a4
        move.l  L1SubX(pc),d2
        tst.l   d2
        beq.s   .s1_aligned

        ; Left partial tile: src_x = sub_x, width = 16 - sub_x
        moveq   #0,d0
        move.w  (a2,d3.l*2),d0
        moveq   #16,d2
        sub.l   L1SubX(pc),d2           ; width
        move.l  d2,d5
        mulu.l  #3,d5
        tst.l   d0
        beq.s   .s1_lp_adv
        bsr     tid_to_a0
        move.l  L1SubX(pc),d1
        mulu.l  #3,d1
        add.l   d1,a0
        move.l  a4,a1
        move.l  CurRowH(pc),d7
        cmp.l   d6,d0
        bhi.s   .s1_lp_k
        bsr     blit_tile_clip_op
        bra.s   .s1_lp_adv
.s1_lp_k:
        bsr     blit_tile_clip_key
.s1_lp_adv:
        add.l   d5,a4
        addq.l  #1,d3
        cmp.l   #CEIL_COLS,d3
        blt.s   .s1_mu
        moveq   #0,d3
.s1_mu: moveq   #79-1,d5
.s1_ml_u:
        moveq   #0,d0
        move.w  (a2,d3.l*2),d0
        beq.s   .s1_mn_u
        bsr     tid_to_a0
        move.l  a4,a1
        move.l  CurRowH(pc),d7
        cmp.l   d6,d0
        bhi.s   .s1_mk_u
        bsr     blit_tile_op16
        bra.s   .s1_mn_u
.s1_mk_u:
        bsr     blit_tile_key16
.s1_mn_u:
        add.l   #48,a4
        addq.l  #1,d3
        cmp.l   #CEIL_COLS,d3
        blt.s   .s1_mw_u
        moveq   #0,d3
.s1_mw_u:
        dbra    d5,.s1_ml_u
        ; Right partial tile: src_x = 0, width = sub_x
        moveq   #0,d0
        move.w  (a2,d3.l*2),d0
        beq.s   .s1_rnext
        bsr     tid_to_a0
        move.l  L1SubX(pc),d2
        move.l  a4,a1
        move.l  CurRowH(pc),d7
        cmp.l   d6,d0
        bhi.s   .s1_rp_k
        bsr     blit_tile_clip_op
        bra.s   .s1_rnext
.s1_rp_k:
        bsr     blit_tile_clip_key
        bra.s   .s1_rnext

.s1_aligned:
        moveq   #80-1,d5
.s1_ml_a:
        moveq   #0,d0
        move.w  (a2,d3.l*2),d0
        beq.s   .s1_mn_a
        bsr     tid_to_a0
        move.l  a4,a1
        move.l  CurRowH(pc),d7
        cmp.l   d6,d0
        bhi.s   .s1_mk_a
        bsr     blit_tile_op16
        bra.s   .s1_mn_a
.s1_mk_a:
        bsr     blit_tile_key16
.s1_mn_a:
        add.l   #48,a4
        addq.l  #1,d3
        cmp.l   #CEIL_COLS,d3
        blt.s   .s1_mw_a
        moveq   #0,d3
.s1_mw_a:
        dbra    d5,.s1_ml_a

.s1_rnext:
        movem.l (sp)+,d4/a2-a3
        add.l   #CEIL_COLS*2,a2
        add.l   #16*SCR_PITCH,a3
        dbra    d4,.s1_row
        movem.l (sp)+,d2-d5/d7/a2-a4
        rts

; ----------------------------------------------------------------------------
; draw_pillar - Draw 16x29 tile pillar at screen x = d0 (y=112..575), idx = d1
; ----------------------------------------------------------------------------
draw_pillar:
        movem.l d2-d5/d7/a2-a4,-(sp)
        move.l  d0,CurPilX
        cmp.l   #1,d1
        beq.s   .dp_p1
        cmp.l   #2,d1
        beq.s   .dp_p2
        move.l  PrxPil0Map(pc),a2
        bra.s   .dp_go
.dp_p1: move.l  PrxPil1Map(pc),a2
        bra.s   .dp_go
.dp_p2: move.l  PrxPil2Map(pc),a2
.dp_go:
        move.l  ScrBack,a3
        add.l   #VIS_Y0*SCR_PITCH,a3
        moveq   #PIL_ROWS-1,d4
.dp_row:
        movem.l d4/a2-a3,-(sp)
        moveq   #PIL_COLS-1,d5
        move.l  CurPilX(pc),d3          ; dx for this tile
.dp_col:
        moveq   #0,d0
        move.w  (a2)+,d0
        beq.s   .dp_next
        cmp.l   #SCR_W,d3
        bge.s   .dp_next
        move.l  d3,d1
        add.l   #16,d1
        ble.s   .dp_next

        ; Visible! Full or clipped?
        move.l  d0,CurTid
        bsr     tid_to_a0
        tst.l   d3
        blt.s   .dp_cl_l
        cmp.l   #SCR_W-16,d3
        bgt.s   .dp_cl_r

        ; Full 16x16 tile on screen
        move.l  d3,d1
        mulu.l  #3,d1
        move.l  a3,a1
        add.l   d1,a1
        moveq   #15,d7
        cmp.l   d6,d0
        bhi.s   .dp_fk
        bsr     blit_tile_op16
        bra.s   .dp_next
.dp_fk: bsr     blit_tile_key16
        bra.s   .dp_next

.dp_cl_l:
        ; Left clip: src_x = -d3, width = 16 + d3, dst = a3 (x=0)
        move.l  d3,d1
        neg.l   d1
        moveq   #16,d2
        add.l   d3,d2
        mulu.l  #3,d1
        add.l   d1,a0
        move.l  a3,a1
        moveq   #15,d7
        cmp.l   d6,d0
        bhi.s   .dp_clk
        bsr     blit_tile_clip_op
        bra.s   .dp_next
.dp_clk:bsr     blit_tile_clip_key
        bra.s   .dp_next

.dp_cl_r:
        ; Right clip: src_x = 0, width = SCR_W - d3, dst = a3 + d3*3
        move.l  #SCR_W,d2
        sub.l   d3,d2
        move.l  d3,d1
        mulu.l  #3,d1
        move.l  a3,a1
        add.l   d1,a1
        moveq   #15,d7
        cmp.l   d6,d0
        bhi.s   .dp_crk
        bsr     blit_tile_clip_op
        bra.s   .dp_next
.dp_crk:bsr     blit_tile_clip_key

.dp_next:
        add.l   #16,d3
        dbra    d5,.dp_col
        movem.l (sp)+,d4/a2-a3
        add.l   #PIL_COLS*2,a2
        add.l   #16*SCR_PITCH,a3
        dbra    d4,.dp_row
        movem.l (sp)+,d2-d5/d7/a2-a4
        rts

; ----------------------------------------------------------------------------
; tid_to_a0 - Convert tile ID d0 -> a0 = PrxTiles + d0 * 768 (preserves d0!)
; ----------------------------------------------------------------------------
tid_to_a0:
        move.l  d0,d1
        add.l   d1,d1
        add.l   d0,d1
        lsl.l   #8,d1
        move.l  a5,a0
        add.l   d1,a0
        rts

; ----------------------------------------------------------------------------
; blit_tile_op16 - 16px opaque tile via 3 x MOVE16/row (a0=src, a1=dst, d7=rows-1)
; ----------------------------------------------------------------------------
blit_tile_op16:
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        add.l   #SCR_PITCH-48,a1
        dbra    d7,blit_tile_op16
        rts

; ----------------------------------------------------------------------------
; blit_tile_key16 - 16px colorkey tile via AMMX STOREILM (2x 8-px blocks/row)
;   Uses preloaded e3=$00FFFFFF, e14=$00FF00FF, e15=0
; ----------------------------------------------------------------------------
blit_tile_key16:
.bk_row:
        ; First 8 pixels (24 bytes)
        load    (a0)+,e0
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

        ; Second 8 pixels (24 bytes)
        load    (a0)+,e0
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

        add.l   #SCR_PITCH-48,a1
        dbra    d7,.bk_row
        rts

; ----------------------------------------------------------------------------
; blit_tile_clip_op - Partial opaque tile (a0=src, a1=dst, d2=width_px 1..15, d7=rows-1)
; ----------------------------------------------------------------------------
blit_tile_clip_op:
        movem.l d2-d5,-(sp)
        mulu.l  #3,d2                   ; row_bytes (3..45)
        move.l  d2,d4
        lsr.l   #4,d4                   ; 16-byte blocks (0..2)
        move.l  d2,d1
        and.l   #15,d1                  ; tail 0..15 bytes
        moveq   #48,d3
        sub.l   d2,d3                   ; src_mod
        move.l  #SCR_PITCH,d5
        sub.l   d2,d5                   ; dst_mod
.bco_row:
        move.l  d4,d0
        beq.s   .bco_tail
        subq.l  #1,d0
.bco_m: move16  (a0)+,(a1)+
        dbra    d0,.bco_m
.bco_tail:
        tst.l   d1
        beq.s   .bco_nxt
        dc.w    $04d0,$1411             ; MOVE16.count d1,(a0),(a1)
        add.l   d1,a0
        add.l   d1,a1
.bco_nxt:
        add.l   d3,a0
        add.l   d5,a1
        dbra    d7,.bco_row
        movem.l (sp)+,d2-d5
        rts

; ----------------------------------------------------------------------------
; blit_tile_clip_key - Partial colorkey tile (a0=src, a1=dst, d2=width_px 1..15, d7=rows-1)
; ----------------------------------------------------------------------------
blit_tile_clip_key:
        movem.l d2-d5,-(sp)
        move.l  d2,d4
        mulu.l  #3,d4
        moveq   #48,d3
        sub.l   d4,d3                   ; src_mod
        move.l  #SCR_PITCH,d5
        sub.l   d4,d5                   ; dst_mod
        subq.l  #1,d2
.bck_row:
        move.l  d2,d4
.bck_px:
        cmp.b   #$FF,(a0)
        bne.s   .bck_put
        tst.b   1(a0)
        bne.s   .bck_put
        cmp.b   #$FF,2(a0)
        beq.s   .bck_sk
.bck_put:
        move.b  (a0),(a1)
        move.b  1(a0),1(a1)
        move.b  2(a0),2(a1)
.bck_sk:
        addq.l  #3,a0
        addq.l  #3,a1
        dbra    d4,.bck_px
        add.l   d3,a0
        add.l   d5,a1
        dbra    d7,.bck_row
        movem.l (sp)+,d2-d5
        rts

; ----------------------------------------------------------------------------
; _ParallaxIsSolid - Collision check against Layer 1 Ceil & Floor
;   d0 = world_x, d1 = world_y -> d0 = 1 if solid, 0 if open air
; ----------------------------------------------------------------------------
_ParallaxIsSolid:
        movem.l d2-d5/a0,-(sp)
        tst.l   d1
        blt.s   .pis_free
        cmp.l   #HUD_Y,d1
        bge.s   .pis_free
        tst.l   PrxIsPano(pc)
        bne.s   .pis_free
        tst.l   d0
        bge.s   .pis_xok
        moveq   #0,d0
.pis_xok:
        ; Wrap world_x mod 1920
        moveq   #0,d2
        divu.l  #1920,d2:d0             ; d2 = lx (0..1919)
        move.l  d2,d3
        lsr.l   #4,d3                   ; tx (0..119)
        and.l   #15,d2                  ; px (0..15)

        cmp.l   #CEIL_ROWS*16,d1
        blt.s   .pis_ceil
        cmp.l   #FLOOR_Y,d1
        blt.s   .pis_free
        ; Floor check
        sub.l   #FLOOR_Y,d1
        move.l  PrxFloorMap(pc),a0
        bra.s   .pis_lk
.pis_ceil:
        move.l  PrxCeilMap(pc),a0
.pis_lk:
        move.l  d1,d4
        lsr.l   #4,d4                   ; ty
        and.l   #15,d1                  ; py (0..15)
        mulu.l  #CEIL_COLS,d4
        add.l   d3,d4
        moveq   #0,d0
        move.w  (a0,d4.l*2),d0
        beq.s   .pis_free
        cmp.l   PrxNumOpaque(pc),d0
        bls.s   .pis_solid
        ; Colorkey tile -> check exact pixel (px=d2, py=d1)
        move.l  d0,d5
        add.l   d5,d5
        add.l   d0,d5
        lsl.l   #8,d5
        move.l  PrxTiles(pc),a0
        add.l   d5,a0
        lsl.l   #4,d1                   ; py * 16
        add.l   d2,d1                   ; + px
        move.l  d1,d5
        add.l   d5,d5
        add.l   d1,d5                   ; * 3
        add.l   d5,a0
        cmp.b   #$FF,(a0)
        bne.s   .pis_solid
        tst.b   1(a0)
        bne.s   .pis_solid
        cmp.b   #$FF,2(a0)
        beq.s   .pis_free
.pis_solid:
        moveq   #1,d0
        movem.l (sp)+,d2-d5/a0
        rts
.pis_free:
        moveq   #0,d0
        movem.l (sp)+,d2-d5/a0
        rts

; ============================================================================
; Data & Constants
; ============================================================================
prx_name:       dc.b "RAM:parallax1.bin",0
prx2_name:      dc.b "RAM:parallax2.bin",0
PingPong14Tbl:  dc.b 0,1,2,3,4,5,6,7,6,5,4,3,2,1
        even
PrxL0Cols:      dc.l L0_COLS
PrxL0Rows:      dc.l L0_ROWS
PrxL0W:         dc.l L0_STRIP_W
PrxL0H:         dc.l L0_STRIP_H
PrxL0Pitch:     dc.l L0_STRIP_PITCH
PrxL0MapBytes:  dc.l L0_MAP_BYTES
PrxIsPano:      dc.l 0
        cnop    0,8
zero_q:         dc.l 0,0
key24_q:        dc.l $00FF00FF,$00FF00FF
rgb24_q:        dc.l $00FFFFFF,$00FFFFFF

PillarSlots:
        dc.l 380,0
        dc.l 1490,1
        dc.l 2610,2
        dc.l 3890,0
        dc.l 5140,1
        dc.l 6480,2

HasParallax:    dc.l 0
PrxDosBase:     dc.l 0
PrxRawMem:      dc.l 0
PrxPtr:         dc.l 0
PrxTotalTiles:  dc.l 0
PrxNumOpaque:   dc.l 0
PrxNumAnims:    dc.l 0
PrxMaps:        dc.l 0
PrxAnims:       dc.l 0
PrxTiles:       dc.l 0
PrxL0Map:       dc.l 0
PrxCeilMap:     dc.l 0
PrxFloorMap:    dc.l 0
PrxPil0Map:     dc.l 0
PrxPil1Map:     dc.l 0
PrxPil2Map:     dc.l 0

CurPrxCamX:     dc.l 0
CurCamMod7680:  dc.l 0
L0StripRaw:     dc.l 0
L0StripPtr:     dc.l 0
L0P1Bytes:      dc.l 0
L0P2Bytes:      dc.l 0
L0X0Bytes:      dc.l 0
L0P1Blk:        dc.l 0
L0P1Tail:       dc.l 0
L0P2Blk:        dc.l 0
L0P2Tail:       dc.l 0
L0Tx0:          dc.l 0
L0SubX:         dc.l 0
L1Tx1:          dc.l 0
L1SubX:         dc.l 0
CurRowH:        dc.l 0
LastRowH:       dc.l 0
CurPilX:        dc.l 0
CurTid:         dc.l 0
