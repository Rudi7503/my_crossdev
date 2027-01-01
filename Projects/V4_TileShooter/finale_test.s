; ============================================================================
; finale_test.s - Standalone Stage 2 Finale Live-Zoom Benchmark + FPS Counter
;   Loads RAM:stage2_zoom8.raw (8 x 1280x720x3 = 22,118,400 bytes = 21.09 MiB)
;     0..2 = open_t0/t1/t2  (3-frame ping-pong outer boss tentacles!)
;     3..5 = mouth_t0/t1/t2 (3-frame ping-pong INNER throat/Schlund tentacles!)
;     6    = tunnel, 7 = stomach
;   Builds 640x360x3 half-res set in FastRAM (5,529,600 bytes = 5.27 MiB)
;
;   Controls (CIA-A SDR $BFEC01):
;     '1'   : Mode 1 - Full 1280x720x24 live zoom (21.09 MiB base)
;     '2'   : Mode 2 - 640x360x24 -> 2x2 live zoom (5.27 MiB base)
;     '3'   : Mode 3 - 640x360x24 -> 2x2 + 50/50 crossfade transitions
;     SPACE : Pause / Resume ride
;     ESC   : Quit cleanly to AmigaOS
; ============================================================================

        xref    _DispInit
        xref    _DispFree
        xref    _DispFreeBG2x
        xref    _DispBeginFrame
        xref    _DispFlip
        xref    ScrBack
        xref    DispEFreq

_LVOOpenLibrary     equ -552
_LVOCloseLibrary    equ -414
_LVOAllocVec        equ -684
_LVOFreeVec         equ -690
_LVOOpen            equ -30
_LVOClose           equ -36
_LVORead            equ -42
_LVOWrite           equ -48
_LVOOutput          equ -60
_LVOOpenDevice      equ -444
_LVOCloseDevice     equ -450
_LVOReadEClock      equ -60
MODE_OLDFILE        equ 1005
CIAA_SDR            equ $BFEC01

SCR_W               equ 1280
SCR_H               equ 720
SCR_PITCH           equ SCR_W*3             ; 3840
FRAME_BYTES         equ SCR_PITCH*SCR_H     ; 2,764,800
HALF_W              equ 640
HALF_H              equ 360
HALF_PITCH          equ HALF_W*3            ; 1920
HALF_BYTES          equ HALF_PITCH*HALF_H   ; 691,200
NUM_IMGS            equ 8
TOTAL_FULL          equ FRAME_BYTES*NUM_IMGS ; 22,118,400
TOTAL_HALF          equ HALF_BYTES*NUM_IMGS  ; 5,529,600

; Ride timeline (total 200 frames, loops forever)
RIDE_LEN            equ 200

        section code,code

start:
        movem.l d2-d7/a2-a6,-(sp)

        move.l  4.w,a6
        lea     dosname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,DosBase
        beq     exit_no_dos

        ; Open timer.device for high-precision EClock FPS timing
        lea     timername(pc),a0
        moveq   #0,d0
        lea     TimerReq(pc),a1
        moveq   #0,d1
        jsr     _LVOOpenDevice(a6)
        tst.l   d0
        bne     exit_no_timer
        move.l  TimerReq+20(pc),TimerBase

        ; Load 4 full base images (10.55 MiB)
        bsr     load_zoom4
        tst.l   d0
        beq     exit_load_fail

        ; Build 640x360 half-res copies (2.64 MiB) for Mode 2 & 3
        bsr     build_half_imgs
        tst.l   d0
        beq     exit_mem_fail

        ; Init SAGA 1280x720x24 display
        bsr     _DispInit
        tst.l   d0
        beq     exit_disp_fail
        bsr     _DispFreeBG2x

        ; Init state
        move.l  #2,CurMode                  ; Start in fast Mode 2 (640x360->2x2)
        clr.l   RideIdx
        clr.l   Paused
        clr.l   FpsVal
        clr.l   MsVal
        clr.l   FrameCnt
        clr.l   LastKey

        ; Seed EClock baseline
        move.l  TimerBase(pc),a6
        lea     EcStart(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcStart+4(pc),LastEc
        move.l  d0,EFreqLocal

        ; Precompute half-res quarter-second threshold
        moveq   #0,d1
        lsr.l   #2,d0                       ; 0.25s in EClock ticks
        bne.s   .qt_ok
        move.l  #177344,d0
.qt_ok: move.l  d0,EcQuarter

; ============================================================================
; MAIN BENCHMARK LOOP (uncapped -> shows TRUE max FPS on 68080!)
; ============================================================================
main_loop:
        bsr     poll_keys
        tst.l   d0
        bne     quit_loop                   ; ESC pressed

        ; Begin frame (select backbuffer, Forbid)
        bsr     _DispBeginFrame

        ; Compute current ride segment: (imgA, imgB, blend50, scale16, cx_frac, cy_frac)
        bsr     compute_ride_params

        ; Render according to CurMode
        move.l  CurMode(pc),d0
        cmp.l   #1,d0
        beq.s   .do_m1
        cmp.l   #2,d0
        beq.s   .do_m2
        bsr     render_half_2x_blend50
        bra.s   .draw_hud
.do_m1:
        bsr     render_full_1x
        bra.s   .draw_hud
.do_m2:
        bsr     render_half_2x_fast

.draw_hud:
        bsr     draw_fps_hud
        bsr     _DispFlip

        ; Advance ride index if not paused
        tst.l   Paused(pc)
        bne.s   .fps_tick
        move.l  RideIdx(pc),d0
        addq.l  #1,d0
        cmp.l   #RIDE_LEN,d0
        blt.s   .ri_ok
        moveq   #0,d0
.ri_ok: move.l  d0,RideIdx

.fps_tick:
        addq.l  #1,FrameCnt
        move.l  TimerBase(pc),a6
        lea     EcNow(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcNow+4(pc),d0
        sub.l   LastEc(pc),d0               ; elapsed ticks (32-bit safe)
        cmp.l   EcQuarter(pc),d0
        blo     main_loop

        ; Update FPS = FrameCnt * EFreqLocal / elapsed
        move.l  d0,d3                       ; d3 = elapsed ticks
        move.l  EcNow+4(pc),LastEc
        move.l  FrameCnt(pc),d2
        clr.l   FrameCnt
        beq     main_loop

        ; fps = (d2 * EFreqLocal) / d3
        move.l  EFreqLocal(pc),d0
        mulu.l  d2,d1:d0                    ; 64-bit product in d1:d0
        divu.l  d3,d1:d0
        move.l  d0,FpsVal

        ; ms/frame = (d3 * 1000) / (d2 * EFreqLocal) -> approx 1000 / fps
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
exit_disp_fail:
        bsr     free_mem
exit_mem_fail:
exit_load_fail:
        move.l  TimerBase(pc),d0
        beq.s   .ct_done
        lea     TimerReq(pc),a1
        move.l  4.w,a6
        jsr     _LVOCloseDevice(a6)
        clr.l   TimerBase
.ct_done:
        move.l  DosBase(pc),d0
        beq.s   exit_no_timer
        move.l  d0,a1
        move.l  4.w,a6
        jsr     _LVOCloseLibrary(a6)
exit_no_timer:
exit_no_dos:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ============================================================================
; poll_keys -> d0 = 1 if ESC pressed, else 0
; ============================================================================
poll_keys:
        move.b  CIAA_SDR,d1
        not.b   d1
        lsr.b   #1,d1                       ; d1 = rawkey, C=1 if key UP
        bcs.s   .pk_up
        cmp.b   #$45,d1                     ; ESC
        bne.s   .pk_1
        moveq   #1,d0
        rts
.pk_1:  cmp.l   LastKey(pc),d1
        beq.s   .pk_none
        move.l  d1,LastKey
        cmp.b   #$01,d1                     ; '1'
        bne.s   .pk_2
        move.l  #1,CurMode
        bra.s   .pk_none
.pk_2:  cmp.b   #$02,d1                     ; '2'
        bne.s   .pk_3
        move.l  #2,CurMode
        bra.s   .pk_none
.pk_3:  cmp.b   #$03,d1                     ; '3'
        bne.s   .pk_sp
        move.l  #3,CurMode
        bra.s   .pk_none
.pk_sp: cmp.b   #$40,d1                     ; SPACE
        bne.s   .pk_none
        eor.l   #1,Paused
        bra.s   .pk_none
.pk_up: clr.l   LastKey
.pk_none:
        moveq   #0,d0
        rts

; ============================================================================
; compute_ride_params: maps RideIdx (0..199) to:
;   ImgA (0..3), ImgB (0..3), BlendOn (0/1), ZoomFP16 (1.00 = 65536),
;   CxPct (0..100), CyPct (0..100), SegNamePtr
; ============================================================================
compute_ride_params:
        move.l  RideIdx(pc),d0
        clr.l   BlendOn

        ; 0..49 : opened push-in (1.00 -> 1.24), center (69%, 45%)
        ;         with 3-frame PING-PONG tentacle animation: 0 -> 1 -> 2 -> 1
        cmp.l   #50,d0
        bge.s   .s1
        move.l  d0,d1
        lsr.l   #2,d1                       ; step every 4 frames
        and.l   #3,d1                       ; 0, 1, 2, 3
        cmp.l   #3,d1
        bne.s   .pp_ok
        moveq   #1,d1                       ; ping-pong: 3 -> 1!
.pp_ok: move.l  d1,ImgA
        move.l  d1,ImgB
        lea     seg_open(pc),a0
        move.l  a0,SegNamePtr
        move.l  #69,CxPct
        move.l  #45,CyPct
        mulu.l  #314,d0                     ; 0..15386 (~0.24)
        add.l   #65536,d0
        move.l  d0,ZoomFP16
        rts

        ; 50..99 : mouth zoom (1.08 -> 2.15), center (50%, 50%)
        ;          with 3-frame PING-PONG INNER throat tentacles: 3 -> 4 -> 5 -> 4
.s1:    cmp.l   #100,d0
        bge.s   .s2
        sub.l   #50,d0
        move.l  d0,d1
        lsr.l   #2,d1                       ; step every 4 frames
        and.l   #3,d1                       ; 0, 1, 2, 3
        cmp.l   #3,d1
        bne.s   .mp_ok
        moveq   #1,d1                       ; ping-pong: 3 -> 1!
.mp_ok: addq.l  #3,d1                       ; 3, 4, 5, 4
        move.l  d1,ImgA
        move.l  #6,ImgB                     ; tunnel for blend
        move.l  #50,CxPct
        move.l  #50,CyPct
        cmp.l   #34,d0
        blt.s   .s1_nb
        move.l  #1,BlendOn
        lea     seg_b12(pc),a0
        bra.s   .s1_nm
.s1_nb: lea     seg_mouth(pc),a0
.s1_nm: move.l  a0,SegNamePtr
        mulu.l  #1400,d0                    ; 0..68600 (~1.05)
        add.l   #70778,d0                   ; 1.08 * 65536
        move.l  d0,ZoomFP16
        rts

        ; 100..149 : tunnel zoom (1.16 -> 2.34), center (50%, 50%)
.s2:    cmp.l   #150,d0
        bge.s   .s3
        sub.l   #100,d0
        move.l  #6,ImgA
        move.l  #7,ImgB
        move.l  #50,CxPct
        move.l  #50,CyPct
        cmp.l   #34,d0
        blt.s   .s2_nb
        move.l  #1,BlendOn
        lea     seg_b23(pc),a0
        bra.s   .s2_nm
.s2_nb: lea     seg_tunnel(pc),a0
.s2_nm: move.l  a0,SegNamePtr
        mulu.l  #1546,d0                    ; 0..75754 (~1.16)
        add.l   #76022,d0                   ; 1.16 * 65536
        move.l  d0,ZoomFP16
        rts

        ; 150..199 : stomach zoom (1.14 -> 1.54), center (50%, 50%)
.s3:    sub.l   #150,d0
        move.l  #7,ImgA
        move.l  #7,ImgB
        lea     seg_stomach(pc),a0
        move.l  a0,SegNamePtr
        move.l  #50,CxPct
        move.l  #50,CyPct
        mulu.l  #524,d0                     ; 0..25676 (~0.39)
        add.l   #74711,d0                   ; 1.14 * 65536
        move.l  d0,ZoomFP16
        rts

; ============================================================================
; MODE 1: Full 1280x720x24 Nearest-Neighbor Live Zoom (10.55 MiB base)
; ============================================================================
render_full_1x:
        movem.l d2-d7/a2-a6,-(sp)

        ; Compute step = 2^32 / ZoomFP16 (16.16 fixed point src px / dst px)
        move.l  ZoomFP16(pc),d2
        moveq   #1,d1                       ; d1:d0 = 0x00000001_00000000 = 2^32
        clr.l   d0
        divu.l  d2,d1:d0                    ; d0 = inv_scale (16.16)
        move.l  d0,d6                       ; d6 = step (16.16)

        ; cw = (1280 * inv_scale) >> 16, ch = (720 * inv_scale) >> 16
        move.l  d6,d0
        mulu.l  #SCR_W,d0
        swap    d0
        and.l   #$FFFF,d0                   ; cw
        move.l  #SCR_W,d1
        sub.l   d0,d1                       ; max x0
        move.l  CxPct(pc),d2
        move.l  #SCR_W,d3
        mulu.l  d2,d3
        divu.l  #100,d3                     ; cx
        lsr.l   #1,d0
        sub.l   d0,d3                       ; x0 = cx - cw/2
        bge.s   .fx_ge
        moveq   #0,d3
.fx_ge: cmp.l   d1,d3
        ble.s   .fx_ok
        move.l  d1,d3
.fx_ok: move.l  d3,d4                       ; d4 = x0

        move.l  d6,d0
        mulu.l  #SCR_H,d0
        swap    d0
        and.l   #$FFFF,d0                   ; ch
        move.l  #SCR_H,d1
        sub.l   d0,d1                       ; max y0
        move.l  CyPct(pc),d2
        move.l  #SCR_H,d3
        mulu.l  d2,d3
        divu.l  #100,d3                     ; cy
        lsr.l   #1,d0
        sub.l   d0,d3                       ; y0 = cy - ch/2
        bge.s   .fy_ge
        moveq   #0,d3
.fy_ge: cmp.l   d1,d3
        ble.s   .fy_ok
        move.l  d1,d3
.fy_ok: move.l  d3,d5                       ; d5 = y0

        ; Build 1280-entry byte-offset table XOffTbl (sx * 3)
        lea     XOffTbl(pc),a2
        move.l  d4,d0
        swap    d0
        clr.w   d0                          ; acc = x0 << 16
        move.l  #SCR_W-1,d7
.bx1:   move.l  d0,d1
        swap    d1
        and.l   #$FFFF,d1
        mulu.l  #3,d1
        move.l  d1,(a2)+
        add.l   d6,d0
        dbra    d7,.bx1

        ; Source image base pointer
        move.l  ImgA(pc),d0
        mulu.l  #FRAME_BYTES,d0
        move.l  FullPtr(pc),a3
        add.l   d0,a3
        move.l  ScrBack,a1

        ; Row loop: 720 rows
        move.l  d5,d4
        swap    d4
        clr.w   d4                          ; y_acc = y0 << 16
        move.l  #SCR_H-1,d7
.row1:  move.l  d4,d0
        swap    d0
        and.l   #$FFFF,d0
        mulu.l  #SCR_PITCH,d0
        move.l  a3,a0
        add.l   d0,a0                       ; src row ptr
        lea     XOffTbl(pc),a2

        ; 1279 pixels via overlapping 32-bit move.l (1 read + 1 write per pixel!)
        move.l  #318,d3                     ; 319 * 4 = 1276 px
.px1:   move.l  (a2)+,d2
        move.l  (a0,d2.l),(a1)
        addq.l  #3,a1
        move.l  (a2)+,d2
        move.l  (a0,d2.l),(a1)
        addq.l  #3,a1
        move.l  (a2)+,d2
        move.l  (a0,d2.l),(a1)
        addq.l  #3,a1
        move.l  (a2)+,d2
        move.l  (a0,d2.l),(a1)
        addq.l  #3,a1
        dbra    d3,.px1

        ; Last 4 pixels cleanly (3+1 safe at row end)
        moveq   #2,d3
.px1t:  move.l  (a2)+,d2
        move.l  (a0,d2.l),(a1)
        addq.l  #3,a1
        dbra    d3,.px1t
        move.l  (a2)+,d2
        move.b  0(a0,d2.l),(a1)+
        move.b  1(a0,d2.l),(a1)+
        move.b  2(a0,d2.l),(a1)+

        add.l   d6,d4
        dbra    d7,.row1

        movem.l (sp)+,d2-d7/a2-a6
        rts

; ============================================================================
; MODE 2: 640x360x24 -> 1280x720x24 (2x2 doubled!) Live Zoom (2.64 MiB base)
;   Only 360 rows x 640 reads, then MOVE16 row duplicate -> BLAZING FAST!
; ============================================================================
render_half_2x_fast:
        movem.l d2-d7/a2-a6,-(sp)

        bsr     setup_half_tables           ; sets a3=srcA, d4=y_acc, d6=step, XOffTbl[0..639]
        move.l  ScrBack,a1

        move.l  #HALF_H-1,d7
.row2:  move.l  d4,d0
        swap    d0
        and.l   #$FFFF,d0
        mulu.l  #HALF_PITCH,d0
        move.l  a3,a0
        add.l   d0,a0                       ; src row ptr
        move.l  a1,a4                       ; remember start of even row for MOVE16 copy
        lea     XOffTbl(pc),a2

        ; 640 source pixels -> 1280 dst pixels (3840 bytes)
        move.l  #159,d3                     ; 160 * 4 = 640 px
.px2:   move.l  (a2)+,d2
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
        dbra    d3,.px2

        ; Duplicate even row (a4) -> odd row (a1) via 60 x (4x MOVE16) = 3840 bytes!
        moveq   #59,d3
.dup2:  move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        dbra    d3,.dup2

        add.l   d6,d4
        dbra    d7,.row2

        movem.l (sp)+,d2-d7/a2-a6
        rts

; ============================================================================
; MODE 3: 640x360x24 -> 2x2 Live Zoom + 50/50 Blend on Transitions
; ============================================================================
render_half_2x_blend50:
        tst.l   BlendOn(pc)
        beq     render_half_2x_fast

        movem.l d2-d7/a2-a6,-(sp)
        bsr     setup_half_tables           ; a3=srcA, d4=y_acc, d6=step
        move.l  ImgB(pc),d0
        mulu.l  #HALF_BYTES,d0
        move.l  HalfPtr(pc),a5
        add.l   d0,a5                       ; a5=srcB
        move.l  ScrBack,a1

        move.l  #HALF_H-1,d7
.row3:  move.l  d4,d0
        swap    d0
        and.l   #$FFFF,d0
        mulu.l  #HALF_PITCH,d0
        move.l  a3,a0
        add.l   d0,a0                       ; srcA row
        move.l  a5,a6
        add.l   d0,a6                       ; srcB row
        move.l  a1,a4
        lea     XOffTbl(pc),a2

        move.l  #HALF_W-1,d3
.px3:   move.l  (a2)+,d2
        move.l  (a0,d2.l),d0                ; A[R,G,B,x]
        move.l  (a6,d2.l),d1                ; B[R,G,B,x]
        and.l   #$FEFEFE00,d0
        and.l   #$FEFEFE00,d1
        lsr.l   #1,d0
        lsr.l   #1,d1
        add.l   d1,d0                       ; 50/50 averaged [R,G,B,0]!
        swap    d0                          ; [B,0,R,G]
        rol.l   #8,d0                       ; [0,R,G,B]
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
        dbra    d3,.px3

        moveq   #59,d3
.dup3:  move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        dbra    d3,.dup3

        add.l   d6,d4
        dbra    d7,.row3

        movem.l (sp)+,d2-d7/a2-a6
        rts

; ============================================================================
; setup_half_tables -> a3=srcA, d4=y_acc (16.16), d6=step (16.16), XOffTbl[0..639]
; ============================================================================
setup_half_tables:
        move.l  ZoomFP16(pc),d2
        moveq   #1,d1                       ; d1:d0 = 0x00000001_00000000 = 2^32
        clr.l   d0
        divu.l  d2,d1:d0
        move.l  d0,d6                       ; step (16.16)

        move.l  d6,d0
        mulu.l  #HALF_W,d0
        swap    d0
        and.l   #$FFFF,d0                   ; cw
        move.l  #HALF_W,d1
        sub.l   d0,d1
        move.l  CxPct(pc),d2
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
        move.l  CyPct(pc),d2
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

        lea     XOffTbl(pc),a2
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

        move.l  ImgA(pc),d0
        mulu.l  #HALF_BYTES,d0
        move.l  HalfPtr(pc),a3
        add.l   d0,a3

        move.l  d5,d4
        swap    d4
        clr.w   d4
        rts

; ============================================================================
; Asset loader & 2x2 downsampler
; ============================================================================
load_zoom4:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  DosBase(pc),a6
        lea     zoom_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq.s   .lz_fail

        move.l  4.w,a6
        move.l  #TOTAL_FULL+64,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,FullMem
        beq.s   .lz_cl
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,FullPtr

        move.l  DosBase(pc),a6
        move.l  d4,d1
        move.l  FullPtr(pc),d2
        move.l  #TOTAL_FULL,d3
        jsr     _LVORead(a6)
        move.l  d0,d5
        move.l  d4,d1
        jsr     _LVOClose(a6)
        cmp.l   #TOTAL_FULL,d5
        bne.s   .lz_fail
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts
.lz_cl: move.l  DosBase(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
.lz_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

build_half_imgs:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  4.w,a6
        move.l  #TOTAL_HALF+64,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,HalfMem
        beq.s   .bh_fail
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,HalfPtr

        move.l  FullPtr(pc),a0
        move.l  HalfPtr(pc),a1
        moveq   #NUM_IMGS-1,d6
.bi:    move.l  #HALF_H-1,d5
.by:    move.l  a0,a2
        move.l  #HALF_W-1,d4
.bx:    move.b  0(a2),(a1)+
        move.b  1(a2),(a1)+
        move.b  2(a2),(a1)+
        addq.l  #6,a2                       ; skip 2 pixels
        dbra    d4,.bx
        add.l   #SCR_PITCH*2,a0             ; skip 2 rows
        dbra    d5,.by
        dbra    d6,.bi

        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts
.bh_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

free_mem:
        movem.l a6,-(sp)
        move.l  4.w,a6
        move.l  FullMem(pc),d0
        beq.s   .fm1
        clr.l   FullMem
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.fm1:   move.l  HalfMem(pc),d0
        beq.s   .fm2
        clr.l   HalfMem
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.fm2:   movem.l (sp)+,a6
        rts

; ============================================================================
; Crisp 2x-scaled HUD Box + Live FPS / MS / Mode / Segment
; ============================================================================
draw_fps_hud:
        movem.l d2-d7/a2-a5,-(sp)

        ; Draw solid dark box at (16,16) size 640x64
        move.l  ScrBack,a1
        add.l   #16*SCR_PITCH+16*3,a1
        moveq   #63,d7
.hb:    move.l  a1,a2
        move.l  #(640*3)/4-1,d6
.hx:    move.l  #$08100C08,(a2)+
        dbra    d6,.hx
        add.l   #SCR_PITCH,a1
        dbra    d7,.hb

        ; Format line 1: "FPS: XX  MS: XX  MODE: X"
        lea     HudBuf(pc),a0
        move.l  #'FPS:',(a0)+
        move.b  #' ',(a0)+
        move.l  FpsVal(pc),d0
        bsr     fmt_2d
        move.b  #' ',(a0)+
        move.b  #' ',(a0)+
        move.l  #'MS: ',(a0)+
        move.l  MsVal(pc),d0
        bsr     fmt_2d
        move.b  #' ',(a0)+
        move.b  #' ',(a0)+
        move.b  #'M',(a0)+
        move.b  #'O',(a0)+
        move.b  #'D',(a0)+
        move.b  #'E',(a0)+
        move.b  #':',(a0)+
        move.b  #'0',d0
        add.l   CurMode(pc),d0
        move.b  d0,(a0)+
        move.b  #' ',(a0)+
        move.l  CurMode(pc),d0
        cmp.l   #1,d0
        bne.s   .hm2
        lea     lbl_m1(pc),a2
        bra.s   .hcp
.hm2:   cmp.l   #2,d0
        bne.s   .hm3
        lea     lbl_m2(pc),a2
        bra.s   .hcp
.hm3:   lea     lbl_m3(pc),a2
.hcp:   move.b  (a2)+,d0
        beq.s   .hce
        move.b  d0,(a0)+
        bra.s   .hcp
.hce:   clr.b   (a0)

        ; Draw line 1 at (28, 22) in bright green ($20FF60)
        lea     HudBuf(pc),a0
        moveq   #28,d0
        moveq   #22,d1
        move.l  #$0020FF60,d5
        bsr     draw_str_2x

        ; Format line 2: segment + frame + controls hint
        lea     HudBuf(pc),a0
        move.l  SegNamePtr(pc),a2
.s2cp:  move.b  (a2)+,d0
        beq.s   .s2ce
        move.b  d0,(a0)+
        bra.s   .s2cp
.s2ce:  lea     lbl_keys(pc),a2
.kcp:   move.b  (a2)+,d0
        beq.s   .kce
        move.b  d0,(a0)+
        bra.s   .kcp
.kce:   clr.b   (a0)

        lea     HudBuf(pc),a0
        moveq   #28,d0
        moveq   #50,d1
        move.l  #$00FFD040,d5
        bsr     draw_str_2x

        movem.l (sp)+,d2-d7/a2-a5
        rts

; fmt_2d: writes 2-3 decimal digits of d0 to (a0)+
fmt_2d:
        cmp.l   #99,d0
        ble.s   .f2_ok
        moveq   #99,d0
.f2_ok: moveq   #0,d1
        divu.w  #10,d0
        move.b  d0,d1
        add.b   #'0',d1
        move.b  d1,(a0)+
        swap    d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        rts

; draw_str_2x: a0=str, d0=x, d1=y, d5=0x00RRGGBB (5x7 minimal font scaled 2x -> 12px pitch)
draw_str_2x:
        movem.l d2-d7/a2-a5,-(sp)
        move.l  d5,d6
        swap    d6                          ; R in d6.b
        move.l  d5,d7
        lsr.l   #8,d7                       ; G in d7.b
        move.l  a0,a3
        move.l  d0,d2                       ; cur_x
        move.l  d1,d3                       ; y

.dc_ch: moveq   #0,d0
        move.b  (a3)+,d0
        beq     .dc_done
        bsr     lookup_glyph                ; a4 = 7 bytes of 5-bit rows
        move.l  ScrBack,a1
        move.l  d3,d1
        mulu.l  #SCR_PITCH,d1
        add.l   d1,a1
        move.l  d2,d1
        mulu.l  #3,d1
        add.l   d1,a1                       ; top-left of char

        moveq   #6,d4                       ; 7 rows
.dc_r:  moveq   #0,d0
        move.b  (a4)+,d0
        move.l  a1,a2
        move.l  a1,a5
        add.l   #SCR_PITCH,a5
        moveq   #4,d1                       ; 5 cols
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

; lookup_glyph: d0=ASCII -> a4=ptr to 7-byte 5x7 glyph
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
        bne.s   .lg_dash
        lea     glyph_colon(pc),a4
        rts
.lg_dash:
        cmp.b   #'-',d0
        bne.s   .lg_sl
        lea     glyph_dash(pc),a4
        rts
.lg_sl: cmp.b   #'/',d0
        bne.s   .lg_dot
        lea     glyph_slash(pc),a4
        rts
.lg_dot:
        cmp.b   #'.',d0
        bne.s   .lg_spc
        lea     glyph_dot(pc),a4
        rts
.lg_spc:
        lea     glyph_space(pc),a4
        rts

        section code,code
zoom_name:      dc.b "RAM:stage2_zoom8.raw",0
dosname:        dc.b "dos.library",0
timername:      dc.b "timer.device",0
lbl_m1:         dc.b "1280X720 21.1M",0
lbl_m2:         dc.b "640X360 5.3M",0
lbl_m3:         dc.b "640X360 50/50",0
lbl_keys:       dc.b "  1/2/3:MODE  SPC:PAUSE  ESC:QUIT",0
seg_open:       dc.b "OPEN-P",0
seg_mouth:      dc.b "MTH-P ",0
seg_b12:        dc.b "BLD1-2",0
seg_tunnel:     dc.b "TUNNEL",0
seg_b23:        dc.b "BLD2-3",0
seg_stomach:    dc.b "STOM  ",0
        even

; Compact 5x7 bitmap font (0..9, A..Z, symbols)
font_digits:
        dc.b $0E,$11,$13,$15,$19,$11,$0E ; 0
        dc.b $04,$0C,$04,$04,$04,$04,$0E ; 1
        dc.b $0E,$11,$01,$06,$08,$10,$1F ; 2
        dc.b $1F,$02,$04,$02,$01,$11,$0E ; 3
        dc.b $02,$06,$0A,$12,$1F,$02,$02 ; 4
        dc.b $1F,$10,$1E,$01,$01,$11,$0E ; 5
        dc.b $06,$08,$10,$1E,$11,$11,$0E ; 6
        dc.b $1F,$01,$02,$04,$08,$08,$08 ; 7
        dc.b $0E,$11,$11,$0E,$11,$11,$0E ; 8
        dc.b $0E,$11,$11,$0F,$01,$02,$0C ; 9
font_alpha:
        dc.b $0E,$11,$11,$1F,$11,$11,$11 ; A
        dc.b $1E,$11,$11,$1E,$11,$11,$1E ; B
        dc.b $0E,$11,$10,$10,$10,$11,$0E ; C
        dc.b $1C,$12,$11,$11,$11,$12,$1C ; D
        dc.b $1F,$10,$10,$1E,$10,$10,$1F ; E
        dc.b $1F,$10,$10,$1E,$10,$10,$10 ; F
        dc.b $0E,$11,$10,$17,$11,$11,$0F ; G
        dc.b $11,$11,$11,$1F,$11,$11,$11 ; H
        dc.b $0E,$04,$04,$04,$04,$04,$0E ; I
        dc.b $07,$02,$02,$02,$12,$12,$0C ; J
        dc.b $11,$12,$14,$18,$14,$12,$11 ; K
        dc.b $10,$10,$10,$10,$10,$10,$1F ; L
        dc.b $11,$1B,$15,$15,$11,$11,$11 ; M
        dc.b $11,$11,$19,$15,$13,$11,$11 ; N
        dc.b $0E,$11,$11,$11,$11,$11,$0E ; O
        dc.b $1E,$11,$11,$1E,$10,$10,$10 ; P
        dc.b $0E,$11,$11,$11,$15,$12,$0D ; Q
        dc.b $1E,$11,$11,$1E,$14,$12,$11 ; R
        dc.b $0F,$10,$10,$0E,$01,$01,$1E ; S
        dc.b $1F,$04,$04,$04,$04,$04,$04 ; T
        dc.b $11,$11,$11,$11,$11,$11,$0E ; U
        dc.b $11,$11,$11,$11,$11,$0A,$04 ; V
        dc.b $11,$11,$11,$15,$15,$1B,$11 ; W
        dc.b $11,$11,$0A,$04,$0A,$11,$11 ; X
        dc.b $11,$11,$0A,$04,$04,$04,$04 ; Y
        dc.b $1F,$01,$02,$04,$08,$10,$1F ; Z
glyph_colon: dc.b $00,$04,$04,$00,$04,$04,$00
glyph_dash:  dc.b $00,$00,$00,$1F,$00,$00,$00
glyph_slash: dc.b $01,$01,$02,$04,$08,$10,$10
glyph_dot:   dc.b $00,$00,$00,$00,$00,$0C,$0C
glyph_space: dc.b $00,$00,$00,$00,$00,$00,$00
        even

DosBase:    dc.l 0
TimerBase:  dc.l 0
FullMem:    dc.l 0
FullPtr:    dc.l 0
HalfMem:    dc.l 0
HalfPtr:    dc.l 0
CurMode:    dc.l 2
RideIdx:    dc.l 0
Paused:     dc.l 0
BlendOn:    dc.l 0
ImgA:       dc.l 0
ImgB:       dc.l 0
ZoomFP16:   dc.l 65536
CxPct:      dc.l 50
CyPct:      dc.l 50
SegNamePtr: dc.l seg_open
FpsVal:     dc.l 0
MsVal:      dc.l 0
FrameCnt:   dc.l 0
EFreqLocal: dc.l 709379
EcQuarter:  dc.l 177344
LastEc:     dc.l 0
LastKey:    dc.l 0
EcStart:    ds.l 2
EcNow:      ds.l 2
TimerReq:   ds.b 48
HudBuf:     ds.b 64
        even
XOffTbl:    ds.l 1280
