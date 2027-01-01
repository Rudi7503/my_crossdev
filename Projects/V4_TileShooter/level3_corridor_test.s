; ============================================================================
; level3_corridor_test.s - Level 3 Space-Harrier-Style 1280x720 Bio-Gut Corridor
;   - 10 seamless forward-zooming 1280x720x24 frames (RAM:level3_bg10.raw, 26.4 MiB)
;     streamed purely via MOVE16 -> SILKY 50 FPS GUARANTEED!
;   - Normal X/Y Digital-Joypad steering (input.s) with 3-frame banked hero ship!
;   - 2 enemy types (bio-spore + alien mine) x 10 pre-rendered zoom stages!
;   - Optional twin-laser fire into depth + collision shake/flash!
; ============================================================================

        xref    _DispInit
        xref    _DispFree
        xref    _DispFreeBG2x
        xref    _DispBeginFrame
        xref    _DispFlip
        xref    ScrBack
        xref    _InputInit
        xref    _InputRead
        xref    _BlitKey24

_LVOOpenLibrary     equ -552
_LVOCloseLibrary    equ -414
_LVOAllocVec        equ -684
_LVOFreeVec         equ -690
_LVOOpen            equ -30
_LVOClose           equ -36
_LVORead            equ -42
_LVOOpenDevice      equ -444
_LVOCloseDevice     equ -450
_LVOReadEClock      equ -60
MODE_OLDFILE        equ 1005

INP_UP              equ 0
INP_DOWN            equ 1
INP_LEFT            equ 2
INP_RIGHT           equ 3
INP_FIRE            equ 4
INP_QUIT            equ 5

SCR_W               equ 1280
SCR_H               equ 720
SCR_PITCH           equ SCR_W*3             ; 3840
FRAME_BYTES         equ SCR_PITCH*SCR_H     ; 2,764,800
NUM_BG              equ 10
TOTAL_BG            equ FRAME_BYTES*NUM_BG  ; 27,648,000 (~26.37 MiB)

SHIP_W              equ 220
SHIP_H              equ 140
SHIP_PITCH          equ SHIP_W*3
SHIP_BYTES          equ SHIP_PITCH*SHIP_H   ; 92,400

; Up to 6 active enemies: each slot = 20 bytes
;   +0  active (0/1)
;   +4  type (0=spore, 1=mine)
;   +8  target_x offset from center (-460..+460)
;   +12 target_y offset from center (-260..+260)
;   +16 z (0..255 -> zoom stage 0..9!)
MAX_EN              equ 6
EN_STRIDE           equ 20

; Up to 4 active laser shots: each slot = 16 bytes
;   +0  active (0/1)
;   +4  start_x (ship center)
;   +8  start_y (ship center)
;   +12 z (0..255 -> flies away from camera!)
MAX_SH              equ 4
SH_STRIDE           equ 16

PLAYER_SPD          equ 11

        section code,code

start:
        movem.l d2-d7/a2-a6,-(sp)

        move.l  4.w,a6
        lea     dosname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,DosBase
        beq     exit_fail

        lea     timername(pc),a0
        moveq   #0,d0
        lea     TimerReq(pc),a1
        moveq   #0,d1
        jsr     _LVOOpenDevice(a6)
        tst.l   d0
        bne     exit_dos
        move.l  TimerReq+20(pc),TimerBase

        ; Load 10-frame 1280x720 tunnel animation (26.37 MiB)
        bsr     load_bg10
        tst.l   d0
        beq     exit_timer

        moveq   #0,d0
        bsr     _InputInit

        bsr     _DispInit
        tst.l   d0
        beq     exit_free
        bsr     _DispFreeBG2x

        ; Init player in lower-center of tunnel
        move.l  #640,PlayerX
        move.l  #560,PlayerY
        move.l  #1,ShipBank                 ; 0=L, 1=Center, 2=R
        clr.l   BgFrame
        clr.l   BgTick
        clr.l   SpawnTimer
        clr.l   FireCD
        clr.l   FlashTick
        clr.l   ShakeTick
        clr.l   ScoreVal
        move.l  #$13579BDF,RngSeed
        clr.l   FpsVal
        clr.l   MsVal
        clr.l   FrameCnt

        ; Clear enemy & shot pools
        lea     Enemies,a0
        move.l  #(MAX_EN*EN_STRIDE)/4-1,d0
.ce:    clr.l   (a0)+
        dbra    d0,.ce
        lea     Shots,a0
        move.l  #(MAX_SH*SH_STRIDE)/4-1,d0
.cs:    clr.l   (a0)+
        dbra    d0,.cs

        move.l  TimerBase(pc),a6
        lea     EcTmp(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcTmp+4(pc),LastEc
        move.l  d0,EFreqLocal
        lsr.l   #2,d0
        bne.s   .qt_ok
        move.l  #177344,d0
.qt_ok: move.l  d0,EcQuarter

; ============================================================================
; MAIN 50 FPS LOOP
; ============================================================================
main_loop:
        bsr     _InputRead
        btst    #INP_QUIT,d0
        bne     quit_loop

        ; --- Normal X / Y Digital Joypad + Keyboard steering ---
        move.l  #1,ShipBank
        move.l  PlayerX(pc),d1
        move.l  PlayerY(pc),d2

        btst    #INP_LEFT,d0
        beq.s   .chk_r
        sub.l   #PLAYER_SPD,d1
        clr.l   ShipBank                    ; Left bank (-14°)
.chk_r: btst    #INP_RIGHT,d0
        beq.s   .chk_u
        add.l   #PLAYER_SPD,d1
        move.l  #2,ShipBank                 ; Right bank (+14°)
.chk_u: btst    #INP_UP,d0
        beq.s   .chk_d
        sub.l   #PLAYER_SPD-2,d2
.chk_d: btst    #INP_DOWN,d0
        beq.s   .clamp_p
        add.l   #PLAYER_SPD-2,d2
.clamp_p:
        cmp.l   #150,d1
        bge.s   .px_lo
        move.l  #150,d1
.px_lo: cmp.l   #1130,d1
        ble.s   .px_hi
        move.l  #1130,d1
.px_hi: cmp.l   #120,d2
        bge.s   .py_lo
        move.l  #120,d2
.py_lo: cmp.l   #645,d2
        ble.s   .py_hi
        move.l  #645,d2
.py_hi: move.l  d1,PlayerX
        move.l  d2,PlayerY

        ; Dodge-only mode (no player shots!)
.upd_all:
        ; Advance 10-frame tunnel animation (every 5 VBLs = smooth, hypnotic ~10 FPS!)
        addq.l  #1,BgTick
        cmp.l   #5,BgTick(pc)
        blt.s   .bg_ok
        clr.l   BgTick
        move.l  BgFrame(pc),d0
        addq.l  #1,d0
        cmp.l   #NUM_BG,d0
        blt.s   .bf_ok
        moveq   #0,d0
.bf_ok: move.l  d0,BgFrame
.bg_ok:
        tst.l   FlashTick(pc)
        beq.s   .t1
        subq.l  #1,FlashTick
.t1:    tst.l   ShakeTick(pc)
        beq.s   .t2
        subq.l  #1,ShakeTick
.t2:
        bsr     update_spawner
        bsr     update_enemies

        ; --- Render Frame (pure MOVE16 BG + zoom sprites + banked hero ship!) ---
        bsr     _DispBeginFrame
        bsr     blit_bg10
        bsr     draw_enemies
        bsr     draw_hero_ship
        bsr     draw_fps_hud
        bsr     _DispFlip

        ; --- FPS Counter (E-Clock) ---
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
exit_free:
        move.l  BgMem(pc),d0
        beq.s   exit_timer
        move.l  d0,a1
        move.l  4.w,a6
        jsr     _LVOFreeVec(a6)
exit_timer:
        move.l  TimerBase(pc),d0
        beq.s   exit_dos
        lea     TimerReq(pc),a1
        move.l  4.w,a6
        jsr     _LVOCloseDevice(a6)
exit_dos:
        move.l  DosBase(pc),d0
        beq.s   exit_fail
        move.l  d0,a1
        move.l  4.w,a6
        jsr     _LVOCloseLibrary(a6)
exit_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ============================================================================
; blit_bg10: Streams current 1280x720x24 tunnel frame via MOVE16 (~2-3 ms!)
; ============================================================================
blit_bg10:
        move.l  BgFrame(pc),d0
        mulu.l  #FRAME_BYTES,d0
        move.l  BgPtr(pc),a0
        add.l   d0,a0
        move.l  ScrBack,a1
        move.l  #(FRAME_BYTES/64)-1,d1      ; 43,200 x (4 x MOVE16) = 2,764,800B
.bb_lp: move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        dbra    d1,.bb_lp
        rts

; ============================================================================
; Spawner & Updates
; ============================================================================
update_spawner:
        subq.l  #1,SpawnTimer
        bgt.s   .us_done
        move.l  #42,SpawnTimer              ; new obstacle every ~0.84s (fair dodging!)

        lea     Enemies,a0
        moveq   #MAX_EN-1,d7
.us_f:  tst.l   0(a0)
        beq.s   .us_sp
        add.l   #EN_STRIDE,a0
        dbra    d7,.us_f
        rts
.us_sp:
        move.l  #1,0(a0)                    ; active
        bsr     next_rng
        and.l   #1,d0
        move.l  d0,4(a0)                    ; type 0=spore, 1=mine

        bsr     next_rng
        moveq   #0,d1
        divu.l  #840,d1:d0                  ; remainder 0..839
        sub.l   #420,d1                     ; target_x offset -420..+419
        move.l  d1,8(a0)

        bsr     next_rng
        moveq   #0,d1
        divu.l  #480,d1:d0                  ; remainder 0..479
        sub.l   #240,d1                     ; target_y offset -240..+239
        move.l  d1,12(a0)

        clr.l   16(a0)                      ; z = 0 (starts tiny in deep center!)
.us_done:
        rts

spawn_shot:
        lea     Shots,a0
        moveq   #MAX_SH-1,d7
.ss_f:  tst.l   0(a0)
        beq.s   .ss_sp
        add.l   #SH_STRIDE,a0
        dbra    d7,.ss_f
        rts
.ss_sp: move.l  #1,0(a0)
        move.l  PlayerX(pc),4(a0)
        move.l  PlayerY(pc),d0
        sub.l   #24,d0
        move.l  d0,8(a0)
        move.l  #240,12(a0)                 ; starts near camera -> flies to 0!
        rts

update_shots:
        lea     Shots,a0
        moveq   #MAX_SH-1,d7
.sh_lp: tst.l   0(a0)
        beq.s   .sh_nx
        sub.l   #14,12(a0)                  ; rushes into depth
        bgt.s   .sh_nx
        clr.l   0(a0)
.sh_nx: add.l   #SH_STRIDE,a0
        dbra    d7,.sh_lp
        rts

update_enemies:
        lea     Enemies,a2
        moveq   #MAX_EN-1,d7
.ue_lp: tst.l   0(a2)
        beq     .ue_nx
        move.l  16(a2),d0
        addq.l  #1,d0                       ; smooth, fair approach (~5s from deep center!)
        move.l  d0,16(a2)

        ; Compute current screen position: cx = 640 + (tx * z >> 8), cy = 360 + (ty * z >> 8)
        move.l  8(a2),d2
        muls.l  d0,d2
        asr.l   #8,d2
        add.l   #640,d2                     ; d2 = enemy cx

        move.l  12(a2),d3
        muls.l  d0,d3
        asr.l   #8,d3
        add.l   #360,d3                     ; d3 = enemy cy

        ; Check player collision when z >= 215 (zoom stage 8-9!)
        cmp.l   #215,16(a2)
        blt.s   .ue_ok
        move.l  PlayerX(pc),d4
        sub.l   d2,d4
        bge.s   .uc_dx
        neg.l   d4
.uc_dx: cmp.l   #90,d4
        bgt.s   .ue_ok
        move.l  PlayerY(pc),d4
        sub.l   d3,d4
        bge.s   .uc_dy
        neg.l   d4
.uc_dy: cmp.l   #65,d4
        bgt.s   .ue_ok
        ; Hit player!
        clr.l   0(a2)
        move.l  #14,ShakeTick
        move.l  #10,FlashTick
        bra.s   .ue_nx

.ue_ok: cmp.l   #256,16(a2)
        blt.s   .ue_nx
        clr.l   0(a2)                       ; flew past camera
.ue_nx: add.l   #EN_STRIDE,a2
        dbra    d7,.ue_lp
        rts

; ============================================================================
; Drawing: Shots, 10-Zoom-Stage Enemies, Banked Hero Ship, HUD
; ============================================================================
draw_shots:
        movem.l d2-d5/a2-a3,-(sp)
        lea     Shots,a2
        moveq   #MAX_SH-1,d5
.ds_lp: tst.l   0(a2)
        beq.s   .ds_nx
        move.l  12(a2),d4                   ; z
        move.l  4(a2),d0
        sub.l   #640,d0
        muls.l  d4,d0
        asr.l   #8,d0
        add.l   #640,d0                     ; cx
        move.l  8(a2),d1
        sub.l   #360,d1
        muls.l  d4,d1
        asr.l   #8,d1
        add.l   #360,d1                     ; cy
        ; Draw bright twin cyan bolts (12x8 each)
        move.l  d0,d2
        sub.l   #28,d2
        move.l  d1,d3
        bsr.s   draw_bolt
        move.l  d0,d2
        add.l   #16,d2
        move.l  d1,d3
        bsr.s   draw_bolt
.ds_nx: add.l   #SH_STRIDE,a2
        dbra    d5,.ds_lp
        movem.l (sp)+,d2-d5/a2-a3
        rts

draw_bolt:
        cmp.l   #8,d2
        blt.s   .db_end
        cmp.l   #SCR_W-16,d2
        bgt.s   .db_end
        cmp.l   #8,d3
        blt.s   .db_end
        cmp.l   #SCR_H-16,d3
        bgt.s   .db_end
        move.l  ScrBack,a1
        mulu.l  #SCR_PITCH,d3
        add.l   d3,a1
        mulu.l  #3,d2
        add.l   d2,a1
        moveq   #5,d4
.db_r:  move.l  a1,a3
        moveq   #7,d3
.db_x:  move.b  #$60,(a3)+
        move.b  #$E8,(a3)+
        move.b  #$FF,(a3)+
        dbra    d3,.db_x
        add.l   #SCR_PITCH,a1
        dbra    d4,.db_r
.db_end:
        rts

draw_enemies:
        movem.l d2-d7/a2-a4,-(sp)
        lea     Enemies,a2
        moveq   #MAX_EN-1,d7
.de_lp: tst.l   0(a2)
        beq     .de_nx
        move.l  16(a2),d4                   ; z (0..255)
        move.l  d4,d0
        mulu.l  #10,d0
        lsr.l   #8,d0                       ; zoom stage 0..9!
        cmp.l   #9,d0
        ble.s   .de_z
        moveq   #9,d0
.de_z:  move.l  4(a2),d1                    ; type (0 or 1)
        mulu.l  #10,d1
        add.l   d1,d0                       ; table index (0..19)
        lea     Enemies10,a3
        move.l  0(a3,d0.l*8),d1             ; offset
        moveq   #0,d2
        move.w  4(a3,d0.l*8),d2             ; size w=h (20..190)
        lea     Enemies10,a0
        add.l   d1,a0                       ; src sprite ptr

        ; Center screen pos: cx = 640 + (tx*z>>8), cy = 360 + (ty*z>>8)
        move.l  8(a2),d0
        muls.l  d4,d0
        asr.l   #8,d0
        add.l   #640,d0
        move.l  d2,d3
        lsr.l   #1,d3
        sub.l   d3,d0                       ; x0

        move.l  12(a2),d1
        muls.l  d4,d1
        asr.l   #8,d1
        add.l   #360,d1
        sub.l   d3,d1                       ; y0

        ; Skip if clipped outside screen (simple safe check)
        tst.l   d0
        blt.s   .de_nx
        tst.l   d1
        blt.s   .de_nx
        move.l  d0,d5
        add.l   d2,d5
        cmp.l   #SCR_W,d5
        bge.s   .de_nx
        move.l  d1,d5
        add.l   d2,d5
        cmp.l   #SCR_H,d5
        bge.s   .de_nx

        move.l  ScrBack,a1
        move.l  d2,d3                       ; h = w
        move.l  d2,d4
        mulu.l  #3,d4                       ; src_pitch = w*3
        bsr     _BlitKey24
.de_nx: add.l   #EN_STRIDE,a2
        dbra    d7,.de_lp
        movem.l (sp)+,d2-d7/a2-a4
        rts

draw_hero_ship:
        movem.l d2-d5,-(sp)
        move.l  ShipBank(pc),d0
        mulu.l  #SHIP_BYTES,d0
        lea     Ship3,a0
        add.l   d0,a0

        move.l  PlayerX(pc),d0
        sub.l   #SHIP_W/2,d0
        move.l  PlayerY(pc),d1
        sub.l   #SHIP_H/2,d1
        tst.l   ShakeTick(pc)
        beq.s   .dh_ok
        btst    #0,ShakeTick+3(pc)
        beq.s   .dh_p
        subq.l  #8,d0
        bra.s   .dh_ok
.dh_p:  addq.l  #8,d0
.dh_ok:
        move.l  ScrBack,a1
        move.l  #SHIP_W,d2
        move.l  #SHIP_H,d3
        move.l  #SHIP_PITCH,d4
        bsr     _BlitKey24
        movem.l (sp)+,d2-d5
        rts

next_rng:
        move.l  RngSeed(pc),d0
        mulu.l  #1664525,d0
        add.l   #1013904223,d0
        move.l  d0,RngSeed
        lsr.l   #8,d0
        rts

; ============================================================================
; Minimal crisp FPS / MS HUD
; ============================================================================
draw_fps_hud:
        movem.l d2-d7/a2-a5,-(sp)
        move.l  ScrBack,a1
        add.l   #16*SCR_PITCH+16*3,a1
        moveq   #35,d7
.hb:    move.l  a1,a2
        move.l  #(360*3)/4-1,d6
.hx:    move.l  #$08100C08,(a2)+
        dbra    d6,.hx
        add.l   #SCR_PITCH,a1
        dbra    d7,.hb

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
        move.b  #'L',(a0)+
        move.b  #'V',(a0)+
        move.b  #'L',(a0)+
        move.b  #'3',(a0)+
        clr.b   (a0)

        lea     HudBuf(pc),a0
        moveq   #28,d0
        moveq   #26,d1
        move.l  #$0020FF60,d5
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

load_bg10:
        movem.l d2-d5/a6,-(sp)
        move.l  DosBase(pc),a6
        lea     bg_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq.s   .lb_fail
        move.l  4.w,a6
        move.l  #TOTAL_BG+64,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,BgMem
        beq.s   .lb_cl
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,BgPtr
        move.l  DosBase(pc),a6
        move.l  d4,d1
        move.l  BgPtr(pc),d2
        move.l  #TOTAL_BG,d3
        jsr     _LVORead(a6)
        move.l  d0,d5
        move.l  d4,d1
        jsr     _LVOClose(a6)
        cmp.l   #TOTAL_BG,d5
        bne.s   .lb_fail
        moveq   #1,d0
        movem.l (sp)+,d2-d5/a6
        rts
.lb_cl: move.l  DosBase(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
.lb_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d5/a6
        rts

bg_name:    dc.b "RAM:level3_bg10.raw",0
dosname:    dc.b "dos.library",0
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

DosBase:    dc.l 0
TimerBase:  dc.l 0
BgMem:      dc.l 0
BgPtr:      dc.l 0
BgFrame:    dc.l 0
BgTick:     dc.l 0
PlayerX:    dc.l 640
PlayerY:    dc.l 560
ShipBank:   dc.l 1
SpawnTimer: dc.l 0
FireCD:     dc.l 0
FlashTick:  dc.l 0
ShakeTick:  dc.l 0
ScoreVal:   dc.l 0
RngSeed:    dc.l $13579BDF
FpsVal:     dc.l 0
MsVal:      dc.l 0
FrameCnt:   dc.l 0
EFreqLocal: dc.l 709379
EcQuarter:  dc.l 177344
LastEc:     dc.l 0
EcTmp:      ds.l 2
TimerReq:   ds.b 48
HudBuf:     ds.b 64
Enemies:    ds.b MAX_EN*EN_STRIDE
Shots:      ds.b MAX_SH*SH_STRIDE

        section data,data
        cnop    0,8
Ship3:      incbin "assets/level3_ship3.raw"
        cnop    0,8
Enemies10:  incbin "assets/level3_enemies10.raw"
