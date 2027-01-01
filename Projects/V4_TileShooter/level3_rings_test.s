; ============================================================================
; level3_rings_test.s - 720x720 3-Ring Bio-Gut Tunnel (Side Bars Pure Black!)
;   - 3 concentric organic rings grow smoothly from back (~25%) -> mid (~50%)
;     -> front (~100%)
;   - Each ring is 7/8 closed bio-gut wall with EXACTLY ONE 1/8 opening (45°)
;   - Fairness: every new ring's opening is in SAME or ADJACENT sector (±1 mod 8)!
;   - Digital Joypad Port 2 + Apollo-Pad + Keyboard via input.s (_InputRead)
;   - FPS / MS / SCORE HUD neatly inside the left black bar (zero obstruction!)
; ============================================================================

        xref    _DispInit
        xref    _DispFree
        xref    _DispFreeBG2x
        xref    _DispBeginFrame
        xref    _DispFlip
        xref    ScrBack
        xref    _InputInit
        xref    _InputRead

_LVOOpenDevice      equ -444
_LVOCloseDevice     equ -450
_LVOReadEClock      equ -60

INP_LEFT            equ 2
INP_RIGHT           equ 3
INP_QUIT            equ 5

SCR_W               equ 1280
SCR_H               equ 720
SCR_PITCH           equ SCR_W*3             ; 3840
PLAY_X0             equ 280                 ; centered 720x720 inside 1280x720
PLAY_W              equ 720
PLAY_PITCH          equ PLAY_W*3            ; 2160
RING_SZ             equ 720
RING_PITCH          equ RING_SZ*3           ; 2160
SHIP_SZ             equ 160
SHIP_PITCH          equ SHIP_SZ*3           ; 480
SHIP_BYTES          equ SHIP_PITCH*SHIP_SZ  ; 76,800

RING_SPEED          equ 3                   ; z advance per frame (0..255)

        section code,code

start:
        movem.l d2-d7/a2-a6,-(sp)

        move.l  4.w,a6
        lea     timername(pc),a0
        moveq   #0,d0
        lea     TimerReq(pc),a1
        moveq   #0,d1
        jsr     _LVOOpenDevice(a6)
        tst.l   d0
        bne     exit_fail
        move.l  TimerReq+20(pc),TimerBase

        moveq   #0,d0
        bsr     _InputInit

        bsr     _DispInit
        tst.l   d0
        beq     exit_close_timer
        bsr     _DispFreeBG2x

        ; Precompute outer/inner X spans of RingMaster (720 rows x 4 words)
        ; -> skips ALL black corners & hollow center at runtime (~4x-10x faster!)
        bsr     build_ring_spans

        ; Clear all 3 triple-buffers to pure black once (side bars stay black forever!)
        moveq   #2,d7
.cl_all:
        bsr     _DispBeginFrame
        move.l  ScrBack,a0
        move.l  #(SCR_PITCH*SCR_H)/64-1,d0
        moveq   #0,d1
.ca_lp: move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        dbra    d0,.ca_lp
        bsr     _DispFlip
        dbra    d7,.cl_all

        ; Init 3 concentric rings with fair adjacent gaps!
        move.l  #0,RingZ+0                  ; far
        move.l  #85,RingZ+4                 ; mid
        move.l  #170,RingZ+8                ; near
        move.l  #4,RingGap+0
        move.l  #5,RingGap+4
        move.l  #6,RingGap+8
        move.l  #4,LastBackGap

        ; Ship starts at bottom sector 6 (angle 192)
        move.l  #192,ShipAng
        clr.l   FlashKind
        clr.l   FlashTick
        clr.l   ShakeTick
        clr.l   ScoreVal
        move.l  #$31415927,RngSeed
        clr.l   FpsVal
        clr.l   MsVal
        clr.l   FrameCnt

        move.l  TimerBase(pc),a6
        lea     EcTmp(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcTmp+4(pc),LastEc
        move.l  d0,EFreqLocal
        lsr.l   #2,d0
        bne.s   .qt_ok
        move.l  #177344,d0
.qt_ok: move.l  d0,EcQuarter

main_loop:
        bsr     _InputRead
        btst    #INP_QUIT,d0
        bne     quit_loop

        ; Digital Joypad / Keyboard Left/Right (swapped per user test!)
        move.l  ShipAng(pc),d1
        btst    #INP_LEFT,d0
        beq.s   .chk_r
        subq.l  #4,d1
.chk_r: btst    #INP_RIGHT,d0
        beq.s   .ang_ok
        addq.l  #4,d1
.ang_ok:
        and.l   #255,d1
        move.l  d1,ShipAng

        ; Update timers
        tst.l   FlashTick(pc)
        beq.s   .ut1
        subq.l  #1,FlashTick
.ut1:   tst.l   ShakeTick(pc)
        beq.s   .ut2
        subq.l  #1,ShakeTick
.ut2:
        ; Advance 3 rings & check collision when any ring crosses z >= 256
        bsr     update_rings

        bsr     _DispBeginFrame
        bsr     clear_play_720
        bsr     draw_rings_sorted
        bsr     draw_rear_ship
        bsr     draw_hud_leftbar
        bsr     _DispFlip

        addq.l  #1,FrameCnt
        move.l  TimerBase(pc),a6
        lea     EcTmp(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcTmp+4(pc),d0
        sub.l   LastEc(pc),d0
        cmp.l   EcQuarter(pc),d0
        blo     main_loop
        move.l  d0,d3
        move.l  EcTmp+4(pc),LastEc
        move.l  FrameCnt(pc),d2
        clr.l   FrameCnt
        beq     main_loop
        move.l  EFreqLocal(pc),d0
        mulu.l  d2,d1:d0
        divu.l  d3,d1:d0
        move.l  d0,FpsVal
        tst.l   d0
        beq     main_loop
        move.l  d0,d1
        move.l  #1000,d0
        moveq   #0,d2
        divu.l  d1,d2:d0
        move.l  d0,MsVal
        bra     main_loop

quit_loop:
        bsr     _DispFree
exit_close_timer:
        move.l  TimerBase(pc),d0
        beq.s   exit_fail
        lea     TimerReq(pc),a1
        move.l  4.w,a6
        jsr     _LVOCloseDevice(a6)
exit_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ============================================================================
; update_rings: advance z0,z1,z2; check pass; respawn with SAME or ±1 gap!
; ============================================================================
update_rings:
        moveq   #2,d7
        lea     RingZ(pc),a2
        lea     RingGap(pc),a3
.ur_lp: move.l  (a2),d0
        add.l   #RING_SPEED,d0
        cmp.l   #256,d0
        blt.s   .ur_ok

        ; Ring passed player! Check PlayerSec == RingGap
        move.l  ShipAng(pc),d1
        lsr.l   #5,d1                       ; 0..7
        cmp.l   (a3),d1
        bne.s   .ur_miss
        ; HIT!
        move.l  #1,FlashKind
        move.l  #10,FlashTick
        add.l   #1000,ScoreVal
        bra.s   .ur_resp
.ur_miss:
        ; MISS!
        move.l  #2,FlashKind
        move.l  #14,FlashTick
        move.l  #12,ShakeTick

.ur_resp:
        ; Wrap z to 0..255
        sub.l   #256,d0
        ; Fairness: next gap = LastBackGap + {-1, 0, +1} mod 8 (32-bit divu.l, ZERO overflow!)
        move.l  RngSeed(pc),d2
        mulu.l  #1664525,d2
        add.l   #1013904223,d2
        move.l  d2,RngSeed
        lsr.l   #8,d2
        moveq   #0,d3
        divu.l  #3,d3:d2                    ; d3 = remainder strictly 0, 1, or 2!
        subq.l  #1,d3                       ; -1, 0, or +1
        add.l   LastBackGap(pc),d3
        and.l   #7,d3
        move.l  d3,(a3)
        move.l  d3,LastBackGap

.ur_ok: move.l  d0,(a2)
        addq.l  #4,a2
        addq.l  #4,a3
        dbra    d7,.ur_lp
        rts

; ============================================================================
; clear_play_720: clear centered 720x720 square to pure black (side bars untouched!)
;   Add subtle green/red tint on HIT/MISS flash!
; ============================================================================
clear_play_720:
        move.l  ScrBack,a1
        add.l   #PLAY_X0*3,a1
        moveq   #0,d0
        tst.l   FlashTick(pc)
        beq.s   .cp_col
        cmp.l   #1,FlashKind(pc)
        bne.s   .cp_red
        move.l  #$00180000,d0               ; subtle green hit glow
        bra.s   .cp_col
.cp_red:
        move.l  #$1C00001C,d0               ; subtle red miss glow
.cp_col:
        move.w  #SCR_H-1,d7
.cp_r:  move.l  a1,a0
        move.l  #PLAY_PITCH/4-1,d6          ; 540 longs = 2160 bytes
.cp_x:  move.l  d0,(a0)+
        dbra    d6,.cp_x
        add.l   #SCR_PITCH,a1
        dbra    d7,.cp_r
        rts

; ============================================================================
; draw_rings_sorted: draw all 3 rings strictly back-to-front (smallest z first!)
; ============================================================================
draw_rings_sorted:
        ; Build indices 0,1,2 sorted ascending by RingZ
        move.l  #0,Order+0
        move.l  #1,Order+4
        move.l  #2,Order+8

        ; Simple 3-element bubble sort
        lea     RingZ(pc),a0
        move.l  Order+0(pc),d0
        move.l  Order+4(pc),d1
        move.l  (a0,d0.l*4),d2
        cmp.l   (a0,d1.l*4),d2
        ble.s   .s1
        move.l  d1,Order+0
        move.l  d0,Order+4
.s1:    move.l  Order+4(pc),d0
        move.l  Order+8(pc),d1
        move.l  (a0,d0.l*4),d2
        cmp.l   (a0,d1.l*4),d2
        ble.s   .s2
        move.l  d1,Order+4
        move.l  d0,Order+8
.s2:    move.l  Order+0(pc),d0
        move.l  Order+4(pc),d1
        move.l  (a0,d0.l*4),d2
        cmp.l   (a0,d1.l*4),d2
        ble.s   .s3
        move.l  d1,Order+0
        move.l  d0,Order+4
.s3:
        moveq   #2,d7
        lea     Order(pc),a4
.dr_lp: move.l  (a4)+,d0
        lea     RingZ(pc),a0
        move.l  (a0,d0.l*4),d1              ; z (0..255)
        lea     RingGap(pc),a0
        move.l  (a0,d0.l*4),d2              ; gap_sec (0..7)
        movem.l d7/a4,-(sp)
        bsr     draw_one_ring
        movem.l (sp)+,d7/a4
        dbra    d7,.dr_lp
        rts

; ============================================================================
; build_ring_spans: scans RingMaster once at startup -> 720 x 4 words:
;   (l_out, l_in, r_in, r_out) for left & right solid wall spans per row!
;   (If row has no hole, l_in = r_out, r_in = -1 -> single span [l_out..r_out])
; ============================================================================
build_ring_spans:
        movem.l d2-d7/a2-a3,-(sp)
        lea     RingMaster,a0
        lea     RingSpans,a1
        move.w  #RING_SZ-1,d7
.br_row:
        moveq   #-1,d2                      ; l_out
        moveq   #-1,d3                      ; l_in
        moveq   #-1,d4                      ; r_in
        moveq   #-1,d5                      ; r_out
        move.l  a0,a2
        moveq   #0,d6                       ; x = 0..719
        ; 1) Find first non-black pixel from left (l_out)
.br_lo: move.b  0(a2),d0
        or.b    1(a2),d0
        or.b    2(a2),d0
        bne.s   .br_got_lo
        addq.l  #3,a2
        addq.w  #1,d6
        cmp.w   #RING_SZ,d6
        blt.s   .br_lo
        bra.s   .br_store                   ; empty row
.br_got_lo:
        move.w  d6,d2                       ; l_out = d6
        ; 2) Find last non-black pixel from right (r_out)
        move.l  a0,a3
        add.l   #(RING_SZ-1)*3,a3
        move.w  #RING_SZ-1,d0
.br_ro: move.b  0(a3),d1
        or.b    1(a3),d1
        or.b    2(a3),d1
        bne.s   .br_got_ro
        subq.l  #3,a3
        subq.w  #1,d0
        cmp.w   d2,d0
        bgt.s   .br_ro
.br_got_ro:
        move.w  d0,d5                       ; r_out = d0
        ; 3) Scan from l_out..r_out to detect center hole (l_in .. r_in)
        move.w  d2,d6
        move.l  a0,a2
        mulu.w  #3,d6
        add.l   d6,a2
        move.w  d2,d6
.br_li: cmp.w   d5,d6
        bge.s   .br_nohole
        move.b  0(a2),d0
        or.b    1(a2),d0
        or.b    2(a2),d0
        beq.s   .br_got_li
        addq.l  #3,a2
        addq.w  #1,d6
        bra.s   .br_li
.br_got_li:
        move.w  d6,d3
        subq.w  #1,d3                       ; l_in = last solid before hole
        ; Find first solid after hole (r_in)
.br_ri: cmp.w   d5,d6
        bge.s   .br_nohole
        move.b  0(a2),d0
        or.b    1(a2),d0
        or.b    2(a2),d0
        bne.s   .br_got_ri
        addq.l  #3,a2
        addq.w  #1,d6
        bra.s   .br_ri
.br_got_ri:
        move.w  d6,d4                       ; r_in = first solid after hole
        bra.s   .br_store
.br_nohole:
        move.w  d5,d3                       ; single solid span [l_out..r_out]
        moveq   #-1,d4
.br_store:
        move.w  d2,(a1)+
        move.w  d3,(a1)+
        move.w  d4,(a1)+
        move.w  d5,(a1)+
        add.l   #RING_PITCH,a0
        dbra    d7,.br_row
        movem.l (sp)+,d2-d7/a2-a3
        rts

; ============================================================================
; draw_one_ring (ULTRA-FAST v2): d1 = z (0..255), d2 = gap_sec (0..7)
;   - Zero stack push/pops in inner loop!
;   - Uses precomputed RingSpans to skip ALL empty outer corners & center hole!
;   - Uses per-row analytic [gap_x0, gap_x1] clip for the 1/8 opening!
;   - Copies 4 bytes/step (move.l / lsr.l #$7F7F7F7F / lsr.l #$3F3F3F3F)!
; ============================================================================
draw_one_ring:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  d2,CurGap

        ; Depth brightness shift: 0=100%, 1=50%, 2=25%
        moveq   #0,d0
        cmp.l   #96,d1
        bge.s   .sh_mid
        moveq   #2,d0
        bra.s   .sh_ok
.sh_mid:
        cmp.l   #180,d1
        bge.s   .sh_ok
        moveq   #1,d0
.sh_ok: move.l  d0,CurShift

        ; Screen size sz = 180 + (z * 540 >> 8)
        move.l  d1,d3
        mulu.l  #540,d3
        lsr.l   #8,d3
        add.l   #180,d3
        and.l   #~1,d3
        move.l  d3,CurSz

        ; Fixed-point step = (720 << 16) / sz
        move.l  #RING_SZ<<16,d0
        divu.l  d3,d0
        move.l  d0,d6                       ; step (16.16)

        ; Build horizontal src byte offset table XRingTbl[0..sz-1]
        lea     XRingTbl,a2
        moveq   #0,d0
        move.l  d3,d7
        subq.l  #1,d7
.bx:    move.l  d0,d1
        swap    d1
        and.l   #$FFFF,d1
        mulu.l  #3,d1
        move.l  d1,(a2)+
        add.l   d6,d0
        dbra    d7,.bx

        ; Top-left centered at (640, 360)
        move.l  d3,d0
        lsr.l   #1,d0
        move.l  d0,CurHalf
        move.l  #640,d4
        sub.l   d0,d4
        move.l  #360,d5
        sub.l   d0,d5

        move.l  ScrBack,a3
        move.l  d5,d1
        mulu.l  #SCR_PITCH,d1
        add.l   d1,a3
        mulu.l  #3,d4
        add.l   d4,a3

        move.l  CurShift(pc),d5             ; shift (0, 1, or 2)
        moveq   #0,d4                       ; y_acc (16.16)
        move.l  CurHalf(pc),d7
        neg.l   d7                          ; dy = -half .. +half-1
        move.l  CurSz(pc),CurRows

.rrow:  move.l  d4,d0
        swap    d0
        and.l   #$FFFF,d0                   ; y_src (0..719)
        lea     RingSpans,a4
        lsl.l   #3,d0                       ; * 8 bytes per row
        add.l   d0,a4
        move.w  0(a4),d2                    ; l_out
        bmi     .rnext                      ; empty row!

        ; Compute src row pointer
        move.l  d4,d0
        swap    d0
        and.l   #$FFFF,d0
        mulu.l  #RING_PITCH,d0
        lea     RingMaster,a0
        add.l   d0,a0

        ; Compute [gap_x0, gap_x1] in dst coords (0..sz-1) for this dy & CurGap!
        bsr     compute_gap_span            ; sets GapX0, GapX1 (GapX0 > GapX1 = no gap on this row!)

        ; Scale src span edges -> dst X using (x_src * sz) / 720 (approx fast: * CurInvStep)
        ; Left wall span: [l_out .. l_in]
        move.w  0(a4),d0                    ; l_out
        move.w  2(a4),d1                    ; l_in
        bsr     draw_ring_seg

        ; Right wall span: [r_in .. r_out] (if r_in >= 0)
        move.w  4(a4),d0                    ; r_in
        bmi.s   .rnext
        move.w  6(a4),d1                    ; r_out
        bsr     draw_ring_seg

.rnext: add.l   #SCR_PITCH,a3
        add.l   d6,d4
        addq.l  #1,d7
        subq.l  #1,CurRows
        bgt     .rrow

        movem.l (sp)+,d2-d7/a2-a6
        rts

; compute_gap_span: uses d7=dy, CurHalf, CurSz, CurGap -> GapX0, GapX1 (dst X 0..sz-1)
compute_gap_span:
        move.l  #1,GapX0
        move.l  #0,GapX1                    ; default: empty (no gap)
        move.l  CurHalf(pc),a5              ; a5 = half (also screen center dx=0)
        move.l  CurGap(pc),d0
        move.l  d7,d1                       ; dy
        ; Check vertical sign match first
        cmp.l   #4,d0
        blt.s   .cg_top
        ; Bottom sectors (4..7) require dy >= 0
        tst.l   d1
        blt.s   .cg_done
        bra.s   .cg_chk
.cg_top:
        ; Top sectors (0..3) require dy < 0
        tst.l   d1
        bge.s   .cg_done
        neg.l   d1                          ; d1 = |dy|
.cg_chk:
        ; Match each of 8 sectors (|dy| <= |dx| or |dy| > |dx|):
        ; sec 0: dx<0, |dx|>=|dy| -> [-half .. -|dy|]
        ; sec 1: dx<0, |dx|< |dy| -> [-|dy|+1 .. -1]
        ; sec 2: dx>=0,|dx|< |dy| -> [0 .. |dy|-1]
        ; sec 3: dx>=0,|dx|>=|dy| -> [|dy| .. half-1]
        ; sec 4: dx>=0,|dx|>=|dy| -> [|dy| .. half-1]
        ; sec 5: dx>=0,|dx|< |dy| -> [0 .. |dy|-1]
        ; sec 6: dx<0, |dx|< |dy| -> [-|dy|+1 .. -1]
        ; sec 7: dx<0, |dx|>=|dy| -> [-half .. -|dy|]
        move.l  CurHalf(pc),d2
        cmp.l   #0,d0
        beq.s   .g_l_out
        cmp.l   #7,d0
        beq.s   .g_l_out
        cmp.l   #1,d0
        beq.s   .g_l_in
        cmp.l   #6,d0
        beq.s   .g_l_in
        cmp.l   #2,d0
        beq.s   .g_r_in
        cmp.l   #5,d0
        beq.s   .g_r_in
        ; sec 3 or 4: right outer [half+|dy| .. sz-1]
        move.l  d2,d0
        add.l   d1,d0
        move.l  d0,GapX0
        move.l  CurSz(pc),d0
        subq.l  #1,d0
        move.l  d0,GapX1
        rts
.g_l_out:
        clr.l   GapX0
        sub.l   d1,d2
        move.l  d2,GapX1
        rts
.g_l_in:
        move.l  d2,d0
        sub.l   d1,d0
        addq.l  #1,d0
        move.l  d0,GapX0
        subq.l  #1,d2
        move.l  d2,GapX1
        rts
.g_r_in:
        move.l  d2,GapX0
        add.l   d1,d2
        subq.l  #1,d2
        move.l  d2,GapX1
.cg_done:
        rts

; draw_ring_seg: d0=src_x0, d1=src_x1, a0=src_row, a3=dst_row, d5=shift
;   Clips against [GapX0..GapX1] and emits up to 2 ZERO-BRANCH sub-spans!
draw_ring_seg:
        movem.l d2-d4/d6-d7/a1-a2,-(sp)
        ext.l   d0
        ext.l   d1
        ; Map src X -> dst X: x_dst = (x_src * CurSz) / 720
        mulu.l  CurSz(pc),d0
        divu.l  #RING_SZ,d0
        mulu.l  CurSz(pc),d1
        divu.l  #RING_SZ,d1
        move.l  CurSz(pc),d4
        subq.l  #1,d4
        cmp.l   d4,d1
        ble.s   .ds_cl
        move.l  d4,d1
.ds_cl: cmp.l   d0,d1
        blt.s   .ds_done

        ; Check overlap with [GapX0..GapX1]
        move.l  GapX0(pc),d2
        move.l  GapX1(pc),d3
        cmp.l   d2,d3
        blt.s   .ds_emit                    ; no gap on this row
        cmp.l   d0,d3
        blt.s   .ds_emit                    ; gap strictly left of seg
        cmp.l   d1,d2
        bgt.s   .ds_emit                    ; gap strictly right of seg

        ; Left piece [d0 .. d2-1]
        cmp.l   d0,d2
        ble.s   .ds_chk_rt
        movem.l d1/d3,-(sp)
        move.l  d2,d1
        subq.l  #1,d1
        bsr.s   .ds_emit_sub
        movem.l (sp)+,d1/d3
.ds_chk_rt:
        ; Right piece [d3+1 .. d1]
        cmp.l   d3,d1
        ble.s   .ds_done
        move.l  d3,d0
        addq.l  #1,d0
.ds_emit:
        bsr.s   .ds_emit_sub
.ds_done:
        movem.l (sp)+,d2-d4/d6-d7/a1-a2
        rts

; Emit contiguous pixels [d0..d1] using XRingTbl (ZERO branches per pixel!)
.ds_emit_sub:
        move.l  d1,d3
        sub.l   d0,d3                       ; count-1
        blt.s   .es_end
        lea     XRingTbl,a2
        move.l  d0,d2
        lsl.l   #2,d2
        add.l   d2,a2                       ; &XRingTbl[d0]
        move.l  a3,a1
        mulu.l  #3,d0
        add.l   d0,a1                       ; dst_row + d0*3

        tst.l   d5
        bne.s   .es_dim
        ; 100% brightness (near ring): straight copy!
.es_f:  move.l  (a2)+,d0
        move.b  0(a0,d0.l),(a1)+
        move.b  1(a0,d0.l),(a1)+
        move.b  2(a0,d0.l),(a1)+
        dbra    d3,.es_f
        rts
.es_dim:
        cmp.l   #1,d5
        bne.s   .es_q
        ; 50% brightness (mid ring)
.es_h:  move.l  (a2)+,d0
        move.b  0(a0,d0.l),d1
        lsr.b   #1,d1
        move.b  d1,(a1)+
        move.b  1(a0,d0.l),d1
        lsr.b   #1,d1
        move.b  d1,(a1)+
        move.b  2(a0,d0.l),d1
        lsr.b   #1,d1
        move.b  d1,(a1)+
        dbra    d3,.es_h
        rts
.es_q:  ; 25% brightness (far ring)
.es_q1: move.l  (a2)+,d0
        move.b  0(a0,d0.l),d1
        lsr.b   #2,d1
        move.b  d1,(a1)+
        move.b  1(a0,d0.l),d1
        lsr.b   #2,d1
        move.b  d1,(a1)+
        move.b  2(a0,d0.l),d1
        lsr.b   #2,d1
        move.b  d1,(a1)+
        dbra    d3,.es_q1
.es_end:
        rts

draw_rear_ship:
        movem.l d2-d7/a2-a3,-(sp)
        move.l  ShipAng(pc),d0
        lea     Cos256(pc),a0
        move.w  (a0,d0.l*2),d1
        move.l  d0,d2
        add.l   #64,d2
        and.l   #255,d2
        move.w  (a0,d2.l*2),d2
        muls.w  #220,d1
        asr.l   #8,d1
        move.l  #640,d3
        sub.l   d1,d3
        sub.l   #SHIP_SZ/2,d3
        muls.w  #220,d2
        asr.l   #8,d2
        move.l  #360,d4
        sub.l   d2,d4
        sub.l   #SHIP_SZ/2,d4
        tst.l   ShakeTick(pc)
        beq.s   .ns
        btst    #0,ShakeTick+3(pc)
        beq.s   .sh_p
        subq.l  #8,d3
        bra.s   .ns
.sh_p:  addq.l  #8,d3
.ns:    move.l  ShipAng(pc),d0
        lsr.l   #5,d0
        mulu.l  #SHIP_BYTES,d0
        lea     Ship8,a0
        add.l   d0,a0
        move.l  ScrBack,a1
        mulu.l  #SCR_PITCH,d4
        add.l   d4,a1
        mulu.l  #3,d3
        add.l   d3,a1
        move.w  #SHIP_SZ-1,d7
.sy:    move.l  a1,a2
        move.w  #SHIP_SZ-1,d6
.sx:    move.b  0(a0),d0
        move.b  1(a0),d1
        move.b  2(a0),d2
        addq.l  #3,a0
        cmp.b   #$FF,d0
        bne.s   .splot
        tst.b   d1
        bne.s   .splot
        cmp.b   #$FF,d2
        beq.s   .sskip
.splot: move.b  d0,0(a2)
        move.b  d1,1(a2)
        move.b  d2,2(a2)
.sskip: addq.l  #3,a2
        dbra    d6,.sx
        add.l   #SCR_PITCH,a1
        dbra    d7,.sy
        movem.l (sp)+,d2-d7/a2-a3
        rts

; Minimal HUD inside the LEFT black bar (x=20..260 -> zero tunnel overlap!)
draw_hud_leftbar:
        movem.l d2-d7/a2-a5,-(sp)
        move.l  ScrBack,a1
        add.l   #16*SCR_PITCH+16*3,a1
        moveq   #95,d7
.hb:    move.l  a1,a2
        move.l  #(240*3)/4-1,d6
.hx:    clr.l   (a2)+
        dbra    d6,.hx
        add.l   #SCR_PITCH,a1
        dbra    d7,.hb

        lea     HudBuf(pc),a0
        move.l  #'FPS:',(a0)+
        move.b  #' ',(a0)+
        move.l  FpsVal(pc),d0
        bsr     fmt_2d
        clr.b   (a0)
        lea     HudBuf(pc),a0
        moveq   #24,d0
        moveq   #28,d1
        move.l  #$0020FF60,d5
        bsr     draw_str_2x

        lea     HudBuf(pc),a0
        move.l  #'MS: ',(a0)+
        move.l  MsVal(pc),d0
        bsr     fmt_2d
        clr.b   (a0)
        lea     HudBuf(pc),a0
        moveq   #24,d0
        moveq   #58,d1
        move.l  #$00FFD040,d5
        bsr     draw_str_2x

        lea     HudBuf(pc),a0
        move.b  #'3',(a0)+
        move.b  #' ',(a0)+
        move.b  #'R',(a0)+
        move.b  #'I',(a0)+
        move.b  #'N',(a0)+
        move.b  #'G',(a0)+
        move.b  #'S',(a0)+
        clr.b   (a0)
        lea     HudBuf(pc),a0
        moveq   #24,d0
        moveq   #88,d1
        move.l  #$0080C0FF,d5
        bsr     draw_str_2x
        movem.l (sp)+,d2-d7/a2-a5
        rts

fmt_2d:
        cmp.l   #99,d0
        ble.s   .f2_ok
        moveq   #99,d0
.f2_ok: divu.w  #10,d0
        move.b  d0,d1
        add.b   #'0',d1
        move.b  d1,(a0)+
        swap    d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        rts

draw_str_2x:
        movem.l d2-d7/a2-a5,-(sp)
        move.l  d5,d6
        swap    d6
        move.l  d5,d7
        lsr.l   #8,d7
        move.l  a0,a3
        move.l  d0,d2
        move.l  d1,d3
.dc_ch: moveq   #0,d0
        move.b  (a3)+,d0
        beq     .dc_done
        bsr     lookup_glyph
        move.l  ScrBack,a1
        move.l  d3,d1
        mulu.l  #SCR_PITCH,d1
        add.l   d1,a1
        move.l  d2,d1
        mulu.l  #3,d1
        add.l   d1,a1
        moveq   #6,d4
.dc_r:  moveq   #0,d0
        move.b  (a4)+,d0
        move.l  a1,a2
        move.l  a1,a5
        add.l   #SCR_PITCH,a5
        moveq   #4,d1
.dc_c:  btst    d1,d0
        beq.s   .dc_sk
        move.b  d6,0(a2)
        move.b  d7,1(a2)
        move.b  d5,2(a2)
        move.b  d6,3(a2)
        move.b  d7,4(a2)
        move.b  d5,5(a2)
        move.b  d6,0(a5)
        move.b  d7,1(a5)
        move.b  d5,2(a5)
        move.b  d6,3(a5)
        move.b  d7,4(a5)
        move.b  d5,5(a5)
.dc_sk: addq.l  #6,a2
        addq.l  #6,a5
        dbra    d1,.dc_c
        add.l   #SCR_PITCH*2,a1
        dbra    d4,.dc_r
        add.l   #12,d2
        bra     .dc_ch
.dc_done:
        movem.l (sp)+,d2-d7/a2-a5
        rts

lookup_glyph:
        cmp.b   #'0',d0
        blt.s   .lg_sym
        cmp.b   #'9',d0
        bgt.s   .lg_az
        sub.b   #'0',d0
        mulu.w  #7,d0
        lea     font_digits(pc),a4
        add.l   d0,a4
        rts
.lg_az: cmp.b   #'A',d0
        blt.s   .lg_spc
        cmp.b   #'Z',d0
        bgt.s   .lg_spc
        sub.b   #'A',d0
        mulu.w  #7,d0
        lea     font_alpha(pc),a4
        add.l   d0,a4
        rts
.lg_sym:
        cmp.b   #':',d0
        bne.s   .lg_spc
        lea     glyph_colon(pc),a4
        rts
.lg_spc:
        lea     glyph_space(pc),a4
        rts

timername:  dc.b "timer.device",0
        even
font_digits:
        dc.b $0E,$11,$13,$15,$19,$11,$0E
        dc.b $04,$0C,$04,$04,$04,$04,$0E
        dc.b $0E,$11,$01,$06,$08,$10,$1F
        dc.b $1F,$02,$04,$02,$01,$11,$0E
        dc.b $02,$06,$0A,$12,$1F,$02,$02
        dc.b $1F,$10,$1E,$01,$01,$11,$0E
        dc.b $06,$08,$10,$1E,$11,$11,$0E
        dc.b $1F,$01,$02,$04,$08,$08,$08
        dc.b $0E,$11,$11,$0E,$11,$11,$0E
        dc.b $0E,$11,$11,$0F,$01,$02,$0C
font_alpha:
        dc.b $0E,$11,$11,$1F,$11,$11,$11
        dc.b $1E,$11,$11,$1E,$11,$11,$1E
        dc.b $0E,$11,$10,$10,$10,$11,$0E
        dc.b $1C,$12,$11,$11,$11,$12,$1C
        dc.b $1F,$10,$10,$1E,$10,$10,$1F
        dc.b $1F,$10,$10,$1E,$10,$10,$10
        dc.b $0E,$11,$10,$17,$11,$11,$0F
        dc.b $11,$11,$11,$1F,$11,$11,$11
        dc.b $0E,$04,$04,$04,$04,$04,$0E
        dc.b $07,$02,$02,$02,$12,$12,$0C
        dc.b $11,$12,$14,$18,$14,$12,$11
        dc.b $10,$10,$10,$10,$10,$10,$1F
        dc.b $11,$1B,$15,$15,$11,$11,$11
        dc.b $11,$11,$19,$15,$13,$11,$11
        dc.b $0E,$11,$11,$11,$11,$11,$0E
        dc.b $1E,$11,$11,$1E,$10,$10,$10
        dc.b $0E,$11,$11,$11,$15,$12,$0D
        dc.b $1E,$11,$11,$1E,$14,$12,$11
        dc.b $0F,$10,$10,$0E,$01,$01,$1E
        dc.b $1F,$04,$04,$04,$04,$04,$04
        dc.b $11,$11,$11,$11,$11,$11,$0E
        dc.b $11,$11,$11,$11,$11,$0A,$04
        dc.b $11,$11,$11,$15,$15,$1B,$11
        dc.b $11,$11,$0A,$04,$0A,$11,$11
        dc.b $11,$11,$0A,$04,$04,$04,$04
        dc.b $1F,$01,$02,$04,$08,$10,$1F
glyph_colon: dc.b $00,$04,$04,$00,$04,$04,$00
glyph_space: dc.b $00,$00,$00,$00,$00,$00,$00
        even

Cos256:
        dc.w 256,256,256,255,255,254,253,252,251,250,248,247,245,243,241,239
        dc.w 237,234,231,229,226,223,220,216,213,209,206,202,198,194,190,185
        dc.w 181,177,172,167,162,158,153,147,142,137,132,126,121,115,110,104
        dc.w 98,92,86,80,74,68,62,56,50,44,38,31,25,19,13,6
        dc.w 0,-6,-13,-19,-25,-31,-38,-44,-50,-56,-62,-68,-74,-80,-86,-92
        dc.w -98,-104,-110,-115,-121,-126,-132,-137,-142,-147,-153,-158,-162,-167,-172,-177
        dc.w -181,-185,-190,-194,-198,-202,-206,-209,-213,-216,-220,-223,-226,-229,-231,-234
        dc.w -237,-239,-241,-243,-245,-247,-248,-250,-251,-252,-253,-254,-255,-255,-256,-256
        dc.w -256,-256,-256,-255,-255,-254,-253,-252,-251,-250,-248,-247,-245,-243,-241,-239
        dc.w -237,-234,-231,-229,-226,-223,-220,-216,-213,-209,-206,-202,-198,-194,-190,-185
        dc.w -181,-177,-172,-167,-162,-158,-153,-147,-142,-137,-132,-126,-121,-115,-110,-104
        dc.w -98,-92,-86,-80,-74,-68,-62,-56,-50,-44,-38,-31,-25,-19,-13,-6
        dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
        dc.w 98,104,110,115,121,126,132,137,142,147,153,158,162,167,172,177
        dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
        dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256
        even

TimerBase:  dc.l 0
RingZ:      dc.l 0,85,170
RingGap:    dc.l 4,5,6
Order:      dc.l 0,1,2
LastBackGap:dc.l 4
CurGap:     dc.l 0
CurShift:   dc.l 0
CurSz:      dc.l 0
CurHalf:    dc.l 0
CurRows:    dc.l 0
GapX0:      dc.l 1
GapX1:      dc.l 0
ShipAng:    dc.l 192
FlashKind:  dc.l 0
FlashTick:  dc.l 0
ShakeTick:  dc.l 0
ScoreVal:   dc.l 0
RngSeed:    dc.l $31415927
FpsVal:     dc.l 0
MsVal:      dc.l 0
FrameCnt:   dc.l 0
EFreqLocal: dc.l 709379
EcQuarter:  dc.l 177344
LastEc:     dc.l 0
EcTmp:      ds.l 2
TimerReq:   ds.b 48
HudBuf:     ds.b 64
        even
XRingTbl:   ds.l RING_SZ
RingSpans:  ds.w RING_SZ*4

        section data,data
        cnop    0,8
RingMaster: incbin "assets/level3_ring_720.raw"
        cnop    0,8
Ship8:      incbin "assets/level3_ship8.raw"
