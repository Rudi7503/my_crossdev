; ============================================================================
; main.s - V4_TileShooter: 1280x720x24 ($0A04, 50Hz), 16x16 2x2 Tilemap,
;          Controllable Spaceship + Additive Laser Shots + Optional Joy Sim
;
; Usage:
;   V4_TileShooter      -> Interactive mode (Joystick/WASD/Arrows + Space,
;                          'J' toggles Joystick Simulator, ESC quits)
;   V4_TileShooter SIM  -> Automated 250-frame Joystick Simulator test run
; ============================================================================

        xref    _DispInit
        xref    _DispFree
        xref    _DispBeginFrame
        xref    _DispFlip
        xref    _DispWaitVBL
        xref    _DispCopyBG24
        xref    _DispFreeBG2x
        xref    _ParallaxLoad
        xref    _ParallaxFree
        xref    _ParallaxUpdateAnims
        xref    _ParallaxDraw
        xref    HasParallax
        xref    PrxIsPano
        xref    _Finale2Load
        xref    _Finale2Free
        xref    _Finale2UpdateAndDraw
        xref    _Finale2DrawLastFrame
        xref    _Finale2DrawPilot
        xref    TrainerMode
        xref    ScrBack
        xref    DispEFreq
        xref    _TileInit24
        xref    _TileLoadLevel1
        xref    LvlLoadErr
        xref    _TileStreamLevel1
        xref    _TileLoadAnim1
        xref    _TileAnimateLevel1
        xref    _TileLoadBackdrop
        xref    _TileScroll24
        xref    _TileIsSolid
        xref    _TileDamage
        xref    TilesBroken
        xref    _BlitCopy24
        xref    _BlitKey24
        xref    _BlitAlpha24
        xref    _BlitAdd24
        xref    _InputInit
        xref    _InputRead
        xref    _EnemiesInit
        xref    _EnemiesFree
        xref    _EnemiesUpdate
        xref    _EnemiesDraw
        xref    _EnemiesDrawBossBar
        xref    _EnemiesSpawnExpl
        xref    _AudioInit
        xref    _AudioLoadBGM
        xref    _AudioStopAll
        xref    _AudioPlaySFX
        xref    HitsCount
        xref    KillsCount
        xref    TileCrashCount
        xref    Score
        xref    Lives
        xref    InvulTimer
        xref    BatDraining
        xref    BossDefeated
        xref    PlayerDeathTimer
        xref    WeaponType
        xdef    PlayerX
        xdef    PlayerY
        xdef    ShipMidSpr
        xdef    ThrusterSpr

_LVOOpenLibrary     equ -552
_LVOCloseLibrary    equ -414
_LVOSetSignal       equ -306
_LVOAllocVec        equ -684
_LVOFreeVec         equ -690
_LVOOpenDevice      equ -444
_LVOCloseDevice     equ -450
_LVOOpen            equ -30
_LVOClose           equ -36
_LVOLock            equ -84
_LVOUnLock          equ -90
_LVOOutput          equ -60
_LVOWrite           equ -48
MODE_NEWFILE        equ 1006
MODE_OLDFILE        equ 1005
_LVORead            equ -42
_LVOReadArgs        equ -798
_LVOFreeArgs        equ -858
_LVOReadEClock      equ -60

INP_UP              equ 0
INP_DOWN            equ 1
INP_LEFT            equ 2
INP_RIGHT           equ 3
INP_FIRE            equ 4
INP_QUIT            equ 5
INP_FORCE           equ 6
INP_PAUSE           equ 7
INP_TRAINER         equ 8

STATE_TITLE         equ 0
STATE_PLAY          equ 1
STATE_PAUSE         equ 2
STATE_GAMEOVER      equ 3
STATE_CLEAR         equ 4

SIM_FRAMES          equ 1000
MAP_W               equ 256
MAP_H               equ 128
NUM_TILES           equ 64
MAX_BULLETS         equ 32
BULLET_SPEED        equ 18
FIRE_COOLDOWN       equ 4
PLAYER_SPEED        equ 6

        section code,code
start:
        movem.l d2-d7/a2-a6,-(sp)
        clr.l   AutoSimExit
        ; Scan raw CLI args (a0, d0) for "SIM" (case-insensitive)
        cmp.l   #3,d0
        blt.s   .args_done
        subq.l  #3,d0
.scan_sim:
        move.b  (a0),d1
        and.b   #$DF,d1
        cmp.b   #'S',d1
        bne.s   .scan_next
        move.b  1(a0),d1
        and.b   #$DF,d1
        cmp.b   #'I',d1
        bne.s   .scan_next
        move.b  2(a0),d1
        and.b   #$DF,d1
        cmp.b   #'M',d1
        bne.s   .scan_next
        move.l  #1,AutoSimExit
        bra.s   .args_done
.scan_next:
        addq.l  #1,a0
        dbra    d0,.scan_sim
.args_done:

        move.l  4.w,a6
        lea     dosname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,DosBase
        beq     .exit
        move.l  d0,a6
        jsr     _LVOOutput(a6)
        move.l  d0,StdOut
        lea     logname(pc),a0
        move.l  a0,d1
        move.l  #MODE_NEWFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,LogFH

        ; Also check if RAM:SIM trigger file exists (for automated SIM runs)
        tst.l   AutoSimExit(pc)
        bne.s   .sim_checked
        lea     simfile(pc),a0
        move.l  a0,d1
        moveq   #-2,d2                  ; ACCESS_READ
        move.l  DosBase(pc),a6
        jsr     _LVOLock(a6)
        move.l  d0,d1
        beq.s   .sim_checked
        jsr     _LVOUnLock(a6)
        move.l  #1,AutoSimExit
.sim_checked:

        lea     timername(pc),a0
        moveq   #0,d0
        lea     TimerReq(pc),a1
        moveq   #0,d1
        move.l  4.w,a6
        jsr     _LVOOpenDevice(a6)
        tst.l   d0
        bne     .close_dos
        move.l  TimerReq+20(pc),TimerBase

        bsr     _DispInit
        tst.l   d0
        beq     .close_timer

        ; Always run 250 frames if SIM passed, or check ReadArgs
        tst.l   AutoSimExit(pc)
        bne.s   .sim_ok
        lea     msg_nosim(pc),a0
        bsr     print_str
        bra.s   .sim_cont
.sim_ok:
        lea     msg_simok(pc),a0
        bsr     print_str
.sim_cont:
        move.l  AutoSimExit(pc),d0
        bsr     _InputInit

        bsr     _EnemiesInit
        tst.l   d0
        beq     .close_timer

        bsr     _AudioInit
        move.l  DosBase(pc),a6
        bsr     _AudioLoadBGM

        ; Allocate MapMem
        move.l  4.w,a6
        move.l  #MAP_W*MAP_H,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,MapMem
        beq     .cleanup

        bsr     build_map
        bsr     clear_bullets

        lea     TileSetBin,a0
        move.l  MapMem(pc),a1
        move.l  #MAP_W,d0
        move.l  #MAP_H,d1
        bsr     _TileInit24

        ; Prefer direct 2-layer PRX2 parallax (Variant 2: ZERO clr, ZERO 8.29 MB ring buffer!)
        move.l  DosBase(pc),a6
        bsr     _ParallaxLoad
        tst.l   d0
        beq.s   .load_legacy_lvl
        bsr     _DispFreeBG2x
        tst.l   PrxIsPano
        beq.s   .bg_ok
        move.l  DosBase(pc),a6
        bsr     _Finale2Load
        bra.s   .bg_ok
.load_legacy_lvl:
        ; Load modular Level 1 Multi-Size Tilemap (write LVLERR to RAM:lvlerr.txt - no StdOut!)
        move.l  DosBase(pc),a6
        bsr     _TileLoadLevel1
        bsr     write_lvlerr_file
        cmp.l   #9,LvlLoadErr
        beq.s   .bg_ok_an
        move.l  DosBase(pc),a6
        bsr     _TileLoadBackdrop
.bg_ok_an:
        move.l  DosBase(pc),a6
        bsr     _TileLoadAnim1
.bg_ok:
        bsr     load_title_art

        ; Initial player & camera state (start with bare ship ONLY!)
        move.l  #200,PlayerX
        move.l  #340,PlayerY
        clr.l   CamX
        clr.l   CamY
        clr.l   FireCD
        clr.l   ForceFireCD
        bsr     _PlayerResetGear
        clr.l   ShotsFired
        clr.l   FrameCount
        clr.l   RenderTicksSum
        clr.l   HighScore
        clr.l   ClearDelay
        clr.l   GameState
        tst.l   AutoSimExit(pc)
        beq.s   .st_ready
        ; In SIM mode: save 1 snapshot of the Title Screen right away, then jump into PLAY!
        bsr     draw_title_screen
        lea     snap_title_name(pc),a0
        bsr     save_ppm_frame
        move.l  #STATE_PLAY,GameState
.st_ready:

        move.l  TimerBase(pc),a6
        lea     EcNow(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcNow+4(pc),EcStart

; ============================================================================
; Main 50Hz Game Loop
; ============================================================================
.game_loop:
        ; Measure net CPU/AMMX work time per frame (before _DispWaitVBL)
        move.l  TimerBase(pc),a6
        lea     EcNow(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcNow+4(pc),FrameEcStart

        ; Check Ctrl-C signal (SIGBREAKF_CTRL_C = $1000)
        move.l  4.w,a6
        moveq   #0,d0
        move.l  #$1000,d1
        jsr     _LVOSetSignal(a6)
        btst    #12,d0
        bne     .loop_done

        bsr     _InputRead              ; d0 = input bitmask
        btst    #INP_QUIT,d0
        bne     .loop_done
        btst    #INP_TRAINER,d0
        beq.s   .no_trn_tog
        eor.l   #1,TrainerMode
.no_trn_tog:
        move.l  d0,CurInput

        ; --- Arcade State Machine ---
        move.l  GameState(pc),d7
        beq.s   .st_title
        cmp.l   #STATE_PAUSE,d7
        beq.s   .st_pause
        cmp.l   #STATE_GAMEOVER,d7
        beq     .st_gameover
        cmp.l   #STATE_CLEAR,d7
        beq     .st_clear
        ; STATE_PLAY: check Pause toggle ('P')
        btst    #INP_PAUSE,d0
        beq.s   .play_cont
        move.l  #STATE_PAUSE,GameState
        bra     .frame_tail
.play_cont:
        ; Check Stage 2 End-Boss Finale (swallow -> burp -> 25 throat-dive frames!)
        bsr     _DispBeginFrame
        bsr     _Finale2UpdateAndDraw
        tst.l   d0
        beq.s   .fin_not_on
        cmp.l   #2,d0
        beq.s   .fin_done
        bsr     _DispFlip
        bra     .frame_tail
.fin_done:
        add.l   #10000,Score
        bsr     update_highscore
        clr.l   ClearFadeTick           ; start smooth fade-to-black behind "BAD DAY"
        clr.l   PilotFired
        clr.l   PilotWait
        move.l  #STATE_CLEAR,GameState
        bra     .frame_tail
.fin_not_on:
        move.l  CurInput(pc),d0         ; restore input mask clobbered by _Finale2UpdateAndDraw!
        ; Check Game Over (Lives == 0 & death explosion finished!)
        tst.l   Lives
        bne.s   .chk_clear
        tst.l   PlayerDeathTimer
        bne.s   .chk_clear
        ; In SIM mode keep running for full 2550-frame benchmark; real player sees GAME OVER!
        tst.l   AutoSimExit(pc)
        beq.s   .go_gameover
        move.l  #3,Lives
        bra.s   .chk_clear
.go_gameover:
        bsr     update_highscore
        move.l  #STATE_GAMEOVER,GameState
        bra     .frame_tail
.chk_clear:
        ; Check Stage 1 Clear (200 frames after Boss defeated!)
        tst.l   BossDefeated
        beq     .play_go
        addq.l  #1,ClearDelay
        cmp.l   #200,ClearDelay
        blt     .play_go
        tst.l   AutoSimExit(pc)
        bne     .play_go
        add.l   #10000,Score
        bsr     update_highscore
        moveq   #10,d0                  ; SFX_CLEAR
        move.l  #230,d1
        bsr     _AudioPlaySFX
        move.l  #STATE_CLEAR,GameState
        bra     .frame_tail
.st_title:
        bsr     draw_title_screen
        btst    #INP_FIRE,CurInput+3
        beq     .frame_tail
        bsr     restart_game
        bra     .frame_tail
.st_pause:
        btst    #INP_PAUSE,d0
        beq.s   .sp_draw
        move.l  #STATE_PLAY,GameState
        bra     .frame_tail
.sp_draw:
        bsr     _DispBeginFrame
        tst.l   HasParallax
        beq.s   .sp_old_bg
        move.l  CamX(pc),d0
        bsr     _ParallaxDraw
        bra.s   .sp_ov
.sp_old_bg:
        move.l  CamX(pc),d0
        moveq   #0,d2
        divu.l  #1600,d2:d0
        move.l  d2,d0
        move.l  CamY(pc),d1
        bsr     _DispCopyBG24
.sp_ov:
        lea     OvPauseSpr,a0
        move.l  ScrBack,a1
        move.l  #500,d0
        move.l  #324,d1
        move.l  #280,d2
        moveq   #72,d3
        move.l  #280*3,d4
        bsr     _BlitKey24
        bsr     _DispFlip
        bra     .frame_tail
.st_gameover:
        bsr     _DispBeginFrame
        tst.l   HasParallax
        beq.s   .go_old_bg
        move.l  CamX(pc),d0
        bsr     _ParallaxDraw
        bra.s   .go_ov
.go_old_bg:
        move.l  CamX(pc),d0
        moveq   #0,d2
        divu.l  #1600,d2:d0
        move.l  d2,d0
        move.l  CamY(pc),d1
        bsr     _DispCopyBG24
.go_ov:
        lea     OvGameOverSpr,a0
        move.l  ScrBack,a1
        move.l  #430,d0
        move.l  #305,d1
        move.l  #420,d2
        moveq   #110,d3
        move.l  #420*3,d4
        bsr     _BlitKey24
        bsr     draw_score_hud
        bsr     _DispFlip
        btst    #INP_FIRE,CurInput+3
        beq     .frame_tail
        bsr     restart_game
        bra     .frame_tail
.st_clear:
        bsr     _DispBeginFrame
        tst.l   PrxIsPano
        beq.s   .cl_bg_normal

        ; Stage 2 ending timeline (50 Hz):
        ;   Frames   1..20  : Full last stomach frame + "BAD DAY"
        ;   Frames  21..84  : Smooth fade to pure black + "BAD DAY"
        ;   Frames  85..250 : Pure black + "BAD DAY" (total 5.0 seconds!)
        ;   Frames  251+    : Animated Pilot Cockpit! FIRE -> "LET'S FIGHT!" -> Level 3!
        addq.l  #1,ClearFadeTick
        move.l  ClearFadeTick,d0
        cmp.l   #250,d0
        bgt.s   .cl_pilot

        cmp.l   #20,d0
        ble.s   .cl_full
        sub.l   #20,d0
        lsr.l   #1,d0                   ; 0..32 (advances every 2 frames)
        moveq   #32,d1
        sub.l   d0,d1
        bge.s   .cl_alpha_ok
        moveq   #0,d1
.cl_alpha_ok:
        move.l  d1,d0
        bra.s   .cl_draw_last
.cl_full:
        moveq   #32,d0
.cl_draw_last:
        bsr     _Finale2DrawLastFrame   ; Keep last stomach frame (fading to black!)
        tst.l   d0
        bne.s   .cl_ov
        bra.s   .cl_bg_normal

.cl_pilot:
        move.l  d0,d1
        sub.l   #250,d1
        move.l  d1,d0
        bsr     _Finale2DrawPilot       ; Subtle 3-frame ping-pong cockpit animation!
        bsr     _DispFlip

        tst.l   PilotFired
        bne.s   .cl_p_wait
        btst    #INP_FIRE,CurInput+3
        beq     .frame_tail
        move.l  #1,PilotFired
        move.l  #48,PilotWait           ; ~0.96s for "LET'S FIGHT!" shout!
        moveq   #12,d0                  ; SFX_LETSFIGHT
        move.l  #255,d1
        bsr     _AudioPlaySFX
        bra     .frame_tail
.cl_p_wait:
        subq.l  #1,PilotWait
        bgt     .frame_tail
        move.l  #3,CurStage             ; Continue into Level 3!
        clr.l   ClearFadeTick
        clr.l   PilotFired
        clr.l   PilotWait
        bsr     restart_game
        bra     .frame_tail

.cl_bg_normal:
        tst.l   HasParallax
        beq.s   .cl_old_bg
        move.l  CamX(pc),d0
        bsr     _ParallaxDraw
        bra.s   .cl_ov
.cl_old_bg:
        move.l  CamX(pc),d0
        moveq   #0,d2
        divu.l  #1600,d2:d0
        move.l  d2,d0
        move.l  CamY(pc),d1
        bsr     _DispCopyBG24
.cl_ov:
        lea     OvClearSpr,a0
        tst.l   PrxIsPano
        beq.s   .cl_spr_ok
        lea     OvBadDaySpr,a0          ; Stage 2 ending shows "BAD DAY"!
.cl_spr_ok:
        move.l  ScrBack,a1
        move.l  #400,d0
        move.l  #305,d1
        move.l  #480,d2
        moveq   #110,d3
        move.l  #480*3,d4
        bsr     _BlitKey24
        bsr     draw_score_hud
        bsr     _DispFlip
        btst    #INP_FIRE,CurInput+3
        beq     .frame_tail
        bsr     restart_game
        bra     .frame_tail
.play_go:

        ; --- Update Player Position ---
        move.l  PlayerX(pc),d1
        move.l  PlayerY(pc),d2
        btst    #INP_LEFT,d0
        beq.s   .chk_r
        sub.l   #PLAYER_SPEED,d1
        cmp.l   #16,d1
        bge.s   .chk_r
        move.l  #16,d1
.chk_r: btst    #INP_RIGHT,d0
        beq.s   .chk_u
        add.l   #PLAYER_SPEED,d1
        cmp.l   #1200,d1
        ble.s   .chk_u
        move.l  #1200,d1
.chk_u: btst    #INP_UP,d0
        beq.s   .chk_d
        sub.l   #PLAYER_SPEED,d2
        cmp.l   #110,d2
        bge.s   .chk_d
        move.l  #110,d2
.chk_d: btst    #INP_DOWN,d0
        beq.s   .sv_pl
        add.l   #PLAYER_SPEED,d2
        cmp.l   #520,d2
        ble.s   .sv_pl
        move.l  #520,d2
.sv_pl: move.l  d1,PlayerX
        tst.l   HasParallax
        beq.s   .sv_py
        cmp.l   #145,d2
        bge.s   .sv_p1
        move.l  #145,d2
.sv_p1: cmp.l   #465,d2
        ble.s   .sv_py
        move.l  #465,d2
.sv_py: move.l  d2,PlayerY

        ; --- Handle R-Type Force Pod (only if PowerStage >= 1!) ---
        tst.l   PowerStage(pc)
        beq     .handle_fire

        btst    #INP_FORCE,d0
        beq.s   .upd_force
        ; Toggle: Attached (0 or 2) -> Launch forward (1); Detached (1) -> Recall (3)
        move.l  ForceState(pc),d3
        cmp.l   #1,d3
        beq.s   .f_go_recall
        cmp.l   #3,d3
        beq.s   .upd_force
        move.l  #1,ForceState           ; launch forward!
        bra.s   .upd_force
.f_go_recall:
        move.l  #3,ForceState           ; recall toward ship!
.upd_force:
        move.l  ForceState(pc),d3
        beq.s   .f_att_front
        cmp.l   #2,d3
        beq.s   .f_att_rear
        cmp.l   #3,d3
        beq.s   .f_recall
        ; State 1: Detached & hovering forward (x <= min(1140, PlayerX+460))
        move.l  PlayerX(pc),d1
        add.l   #460,d1
        cmp.l   #1140,d1
        ble.s   .f_tx_ok
        move.l  #1140,d1
.f_tx_ok:
        cmp.l   ForceX(pc),d1
        ble.s   .f_det_shoot
        addq.l  #8,ForceX
.f_det_shoot:
        ; Autonomous Force Pod fire by level (Lv1: 1-way, Lv2: V, Lv3: K-spread!)
        subq.l  #1,ForceFireCD
        bgt     .handle_fire
        move.l  #26,ForceFireCD
        move.l  ForceX(pc),d1
        add.l   #52,d1
        move.l  ForceY(pc),d2
        add.l   #20,d2
        moveq   #1,d5                   ; normal dmg = 1
        move.l  PowerStage(pc),d3
        cmp.l   #4,d3
        bge.s   .f_k_shot
        cmp.l   #3,d3
        bge.s   .f_v_shot
        moveq   #0,d4
        bsr     spawn_bullet_at
        bra.s   .handle_fire
.f_v_shot:
        moveq   #-2,d4
        bsr     spawn_bullet_at
        moveq   #2,d4
        bsr     spawn_bullet_at
        bra.s   .handle_fire
.f_k_shot:
        moveq   #-3,d4
        bsr     spawn_bullet_at
        moveq   #0,d4
        bsr     spawn_bullet_at
        moveq   #3,d4
        bsr     spawn_bullet_at
        bra.s   .handle_fire
.f_att_front:
        move.l  PlayerX(pc),d1
        add.l   #132,d1
        move.l  d1,ForceX
        move.l  PlayerY(pc),d1
        addq.l  #4,d1
        move.l  d1,ForceY
        bra.s   .handle_fire
.f_att_rear:
        move.l  PlayerX(pc),d1
        sub.l   #58,d1
        move.l  d1,ForceX
        move.l  PlayerY(pc),d1
        addq.l  #4,d1
        move.l  d1,ForceY
        bra.s   .handle_fire
.f_recall:
        ; Fly smoothly toward ship; dock front (0) if coming from right, rear (2) if from left!
        move.l  PlayerX(pc),d1
        add.l   #40,d1
        move.l  ForceX(pc),d2
        sub.l   d2,d1                   ; dx
        bge.s   .fr_pos
        ; coming from right -> move left toward front
        subq.l  #7,ForceX
        cmp.l   #-95,d1
        bge.s   .fr_dock_f
        bra.s   .fr_y
.fr_pos:
        addq.l  #7,ForceX
        cmp.l   #95,d1
        ble.s   .fr_dock_r
        bra.s   .fr_y
.fr_dock_f:
        clr.l   ForceState              ; dock front!
        bra.s   .f_att_front
.fr_dock_r:
        move.l  #2,ForceState           ; dock rear!
        bra.s   .f_att_rear
.fr_y:
        move.l  PlayerY(pc),d1
        addq.l  #4,d1
        cmp.l   ForceY(pc),d1
        beq.s   .handle_fire
        blt.s   .fr_yu
        addq.l  #4,ForceY
        bra.s   .handle_fire
.fr_yu: subq.l  #4,ForceY

        ; --- Handle Fire, Wave Cannon, Diffusion Beam & Shield Charge ---
.handle_fire:
        btst    #INP_FIRE,d0
        beq.s   .fire_rel
        ; Fire button is HELD
        tst.l   WasFireDown(pc)
        bne.s   .charging
        ; Initial press: fire weapon-specific normal shot (damage = 1!)
        move.l  #1,WasFireDown
        moveq   #1,d5                   ; normal shot damage = 1
        move.l  WeaponType,d6
        cmp.l   #1,d6
        beq.s   .wp_red
        cmp.l   #2,d6
        beq.s   .wp_blue
        cmp.l   #3,d6
        beq.s   .wp_yel
        clr.l   d4                      ; Normal cyan laser
        bsr     spawn_bullet
        bra.s   .wp_opts
.wp_red:
        clr.l   d4                      ; Red twin laser
        bsr     spawn_bullet
        bra.s   .wp_opts
.wp_blue:
        moveq   #-4,d4                  ; Blue 45-deg bouncing lasers
        bsr     spawn_bullet
        moveq   #4,d4
        bsr     spawn_bullet
        bra.s   .wp_opts
.wp_yel:
        moveq   #-2,d4                  ; Yellow 3-way spread
        bsr     spawn_bullet
        moveq   #0,d4
        bsr     spawn_bullet
        moveq   #2,d4
        bsr     spawn_bullet
.wp_opts:
        ; Both orbiting Option Drones (top & bottom) fire with ALL weapons when PowerStage >= 3!
        cmp.l   #3,PowerStage
        blt     .upd_bullets
        bsr     spawn_option_bullet
        bra     .upd_bullets
.charging:
        ; If a Giger Bio-Leech Bat is latched, energy is DRAINED instead of charging!
        tst.l   BatDraining
        bne.s   .bat_drain_tick
        ; Charging Wave/Diffusion Beam while NOT shooting -> BOTH Beam and Shield charge!
        move.l  BeamCharge(pc),d3
        addq.l  #2,d3
        cmp.l   #100,d3
        ble.s   .sv_bc
        move.l  #100,d3
.sv_bc: move.l  d3,BeamCharge
        cmp.l   #2,PowerStage
        blt     .upd_bullets
        move.l  ShieldCharge(pc),d3
        addq.l  #1,d3
        cmp.l   #100,d3
        ble.s   .sv_sc1
        move.l  #100,d3
.sv_sc1:move.l  d3,ShieldCharge
        bra     .upd_bullets
.bat_drain_tick:
        move.l  BeamCharge(pc),d3
        beq.s   .bd_sh
        subq.l  #1,d3
        move.l  d3,BeamCharge
.bd_sh: move.l  ShieldCharge(pc),d3
        beq     .upd_bullets
        subq.l  #1,d3
        move.l  d3,ShieldCharge
        bra     .upd_bullets
.fire_rel:
        ; If a Giger Bio-Leech Bat is latched, drain energy instead of charging!
        tst.l   BatDraining
        bne.s   .bat_drain_rel
        ; Not firing -> Shield charges smoothly when PowerStage >= 2!
        cmp.l   #2,PowerStage
        blt.s   .fr_no_sh
        move.l  ShieldCharge(pc),d3
        addq.l  #1,d3
        cmp.l   #100,d3
        ble.s   .sv_sc2
        move.l  #100,d3
.sv_sc2:move.l  d3,ShieldCharge
        bra.s   .fr_no_sh
.bat_drain_rel:
        move.l  BeamCharge(pc),d3
        beq.s   .bdr_sh
        subq.l  #1,d3
        move.l  d3,BeamCharge
.bdr_sh:move.l  ShieldCharge(pc),d3
        beq.s   .fr_no_sh
        subq.l  #1,d3
        move.l  d3,ShieldCharge
.fr_no_sh:
        ; Fire button RELEASED?
        tst.l   WasFireDown(pc)
        beq.s   .upd_bullets
        clr.l   WasFireDown
        move.l  BeamCharge(pc),d3
        clr.l   BeamCharge
        cmp.l   #85,d3
        bge.s   .fire_diff
        cmp.l   #30,d3
        bge.s   .fire_wave
        bra.s   .upd_bullets
.fire_wave:
        ; Standard Wave Cannon: 3-beam piercing wave (dmg=18, SHIELD breaks!)
        tst.l   ShieldCharge
        beq.s   .fw_nosh
        clr.l   ShieldCharge
        moveq   #9,d0                   ; SFX_SHIELD_BRK
        move.l  #195,d1
        bsr     _AudioPlaySFX
.fw_nosh:
        moveq   #1,d0                   ; SFX_WAVE
        move.l  #210,d1
        bsr     _AudioPlaySFX
        moveq   #18,d5
        moveq   #0,d4
        bsr     spawn_bullet
        moveq   #-1,d4
        bsr     spawn_bullet
        moveq   #1,d4
        bsr     spawn_bullet
        bra     .upd_bullets
.fire_diff:
        ; DIFFUSION WAVE CANNON: 5-beam spread fan (dmg=30, SHIELD breaks!)
        tst.l   ShieldCharge
        beq.s   .fd_nosh
        clr.l   ShieldCharge
        moveq   #9,d0                   ; SFX_SHIELD_BRK
        move.l  #210,d1
        bsr     _AudioPlaySFX
.fd_nosh:
        moveq   #1,d0                   ; SFX_WAVE
        move.l  #240,d1
        bsr     _AudioPlaySFX
        moveq   #30,d5
        moveq   #-4,d4
        bsr     spawn_bullet
        moveq   #-2,d4
        bsr     spawn_bullet
        moveq   #0,d4
        bsr     spawn_bullet
        moveq   #2,d4
        bsr     spawn_bullet
        moveq   #4,d4
        bsr     spawn_bullet

        ; --- Update Bullets ---
.upd_bullets:
        lea     Bullets(pc),a0
        moveq   #MAX_BULLETS-1,d7
.bl:    tst.l   (a0)                    ; active?
        beq.s   .bn
        move.l  4(a0),d0
        add.l   #BULLET_SPEED,d0
        cmp.l   #1264,d0
        blt.s   .bok
        clr.l   (a0)                    ; off-screen -> deactivate
        bra.s   .bn
.bok:   move.l  d0,4(a0)
        move.l  12(a0),d2               ; vy (Wave/Diffusion/Blue bounce spread)
        add.l   d2,8(a0)
        ; Blue Rebound Laser (WeaponType == 2) bounces off ceiling/floor!
        cmp.l   #2,WeaponType
        bne.s   .no_bnc
        move.l  8(a0),d1
        cmp.l   #56,d1
        bge.s   .chk_fb
        move.l  #56,8(a0)
        neg.l   12(a0)
        bra.s   .no_bnc
.chk_fb:
        cmp.l   #612,d1
        ble.s   .no_bnc
        move.l  #612,8(a0)
        neg.l   12(a0)
.no_bnc:
        ; Bullet vs Solid Background Tile check (and destroy if destructible!)
        add.l   CamX(pc),d0
        add.l   #12,d0
        move.l  8(a0),d1
        add.l   #4,d1
        add.l   CamY(pc),d1
        movem.l d0-d1/a0,-(sp)
        bsr     _TileIsSolid
        tst.l   d0
        beq.s   .b_free
        movem.l (sp)+,d0-d1/a0
        movem.l a0,-(sp)
        bsr     _TileDamage
        tst.l   d0
        beq.s   .b_kill
        ; Spawn explosion at screen coords of hit tile
        move.l  (sp),a0
        move.l  4(a0),d0
        move.l  8(a0),d1
        sub.l   #12,d1
        bsr     _EnemiesSpawnExpl
.b_kill:
        movem.l (sp)+,a0
        clr.l   (a0)
        bra.s   .bn
.b_free:
        add.l   #12,sp
.bn:    add.l   #16,a0
        dbra    d7,.bl

        lea     Bullets(pc),a0
        move.l  CamX(pc),d0
        move.l  CamY(pc),d1
        bsr     _EnemiesUpdate

        ; --- Smooth Horizontal Scroll (2 px/frame = 100 px/s; Stage 2 clamps at Boss Arena 3264!) ---
        move.l  CamX(pc),d0
        addq.l  #2,d0
        tst.l   PrxIsPano
        beq.s   .cx_s1
        cmp.l   #3264,d0
        blt.s   .cx_ok
        move.l  #3264,d0
        bra.s   .cx_ok
.cx_s1:
        cmp.l   #19840,d0
        blt.s   .cx_ok
        moveq   #0,d0
.cx_ok: move.l  d0,CamX

        ; Soft vertical camera follow (960px tall world -> cam_y 0..240; 0 in parallax mode)
        tst.l   HasParallax
        beq.s   .cy_legacy
        clr.l   CamY
        bra.s   .rf_begin
.cy_legacy:
        move.l  PlayerY(pc),d1
        sub.l   #260,d1
        bge.s   .cy_lo
        moveq   #0,d1
.cy_lo: cmp.l   #240,d1
        ble.s   .cy_ok
        move.l  #240,d1
.cy_ok: move.l  d1,CamY

        ; --- Render Frame ---
.rf_begin:
        bsr     _DispBeginFrame

        tst.l   HasParallax
        beq.s   .rf_legacy
        move.l  FrameCount(pc),d0
        bsr     _ParallaxUpdateAnims
        move.l  CamX(pc),d0
        bsr     _ParallaxDraw
        bra.s   .rf_done
.rf_legacy:
        move.l  CamX(pc),d0
        bsr     _TileStreamLevel1

        move.l  CamX(pc),d0
        move.l  FrameCount(pc),d1
        bsr     _TileAnimateLevel1

        move.l  CamX(pc),d0
        moveq   #0,d2
        divu.l  #1600,d2:d0
        move.l  d2,d0
        move.l  CamY(pc),d1
        bsr     _DispCopyBG24
.rf_done:

        ; Player R-9 Starfighter (hidden while exploding, blinks during respawn!)
        tst.l   PlayerDeathTimer
        bne.s   .skip_ship
        move.l  InvulTimer,d0
        beq.s   .dr_ship
        btst    #2,d0
        bne.s   .skip_ship
.dr_ship:
        ; Dynamic additive thruster flame behind ship (flares when accelerating right!)
        move.l  FrameCount(pc),d0
        btst    #1,d0
        beq.s   .no_thr
        lea     ThrusterSpr,a0
        move.l  ScrBack,a1
        move.l  PlayerX(pc),d0
        sub.l   #20,d0
        btst    #INP_RIGHT,CurInput+3
        beq.s   .thr_ok
        subq.l  #6,d0                   ; longer thrust flare when boosting right!
.thr_ok:
        move.l  PlayerY(pc),d1
        add.l   #24,d1
        moveq   #32,d2
        moveq   #16,d3
        move.l  #32*3,d4
        bsr     _BlitAdd24
.no_thr:
        ; Banking animation: UP = pitch up, DOWN = pitch down, idle = level!
        lea     ShipMidSpr,a0
        move.l  CurInput(pc),d0
        btst    #INP_UP,d0
        beq.s   .chk_sh_dn
        lea     ShipUpSpr,a0
        bra.s   .do_sh_blit
.chk_sh_dn:
        btst    #INP_DOWN,d0
        beq.s   .do_sh_blit
        lea     ShipDnSpr,a0
.do_sh_blit:
        move.l  ScrBack,a1
        move.l  PlayerX(pc),d0
        move.l  PlayerY(pc),d1
        move.l  #128,d2
        moveq   #64,d3
        move.l  #128*3,d4
        bsr     _BlitKey24
.skip_ship:

        ; Energy Shield Aura around Player Ship (when PowerStage >= 2 & ShieldCharge >= 35!)
        tst.l   PlayerDeathTimer
        bne.s   .no_sh_aura
        cmp.l   #2,PowerStage
        blt.s   .no_sh_aura
        cmp.l   #35,ShieldCharge
        blt.s   .no_sh_aura
        bsr     draw_shield_aura
.no_sh_aura:

        ; Force Pod Orb (ONLY when PowerStage >= 1!)
        tst.l   PowerStage(pc)
        beq.s   .no_force_dr
        lea     ForceSpr,a0
        move.l  ScrBack,a1
        move.l  ForceX(pc),d0
        move.l  ForceY(pc),d1
        moveq   #56,d2
        moveq   #56,d3
        move.l  #56*3,d4
        bsr     _BlitKey24
.no_force_dr:

        ; 2 Option Drones orbiting above & below ship (ONLY when PowerStage >= 3!)
        cmp.l   #3,PowerStage
        blt.s   .no_opts_dr
        lea     OptionSpr,a0
        move.l  ScrBack,a1
        move.l  PlayerX(pc),d0
        addq.l  #8,d0
        move.l  PlayerY(pc),d1
        sub.l   #46,d1
        moveq   #48,d2
        moveq   #32,d3
        move.l  #48*3,d4
        bsr     _BlitKey24

        lea     OptionSpr,a0
        move.l  ScrBack,a1
        move.l  PlayerX(pc),d0
        addq.l  #8,d0
        move.l  PlayerY(pc),d1
        add.l   #78,d1
        moveq   #48,d2
        moveq   #32,d3
        move.l  #48*3,d4
        bsr     _BlitKey24
.no_opts_dr:

        bsr     _EnemiesDraw

        ; Draw active additive plasma laser bolts (BlitAdd24, 48x16)
        lea     Bullets(pc),a2
        moveq   #MAX_BULLETS-1,d7
.drb:   move.l  (a2),d5                 ; d5 = damage (1=normal, 18=wave, 30=diffusion)
        beq     .drn
        cmp.l   #30,d5
        bge.s   .drb_diff
        cmp.l   #18,d5
        bge.s   .drb_wave
        ; Normal laser bolt (1x)
        lea     LaserSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        moveq   #48,d2
        moveq   #16,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
        bra.s   .drn
.drb_wave:
        ; Wave Cannon bolt (2x stacked for medium-thick glowing beam)
        lea     LaserSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        subq.l  #3,d1
        moveq   #48,d2
        moveq   #16,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
        lea     LaserSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        addq.l  #3,d1
        moveq   #48,d2
        moveq   #16,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
        bra.s   .drn
.drb_diff:
        ; DIFFUSION BEAM bolt (FAT! 3x stacked vertically + extended glowing core!)
        lea     LaserSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        subq.l  #6,d1
        moveq   #48,d2
        moveq   #16,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
        lea     LaserSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        moveq   #48,d2
        moveq   #16,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
        lea     LaserSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        addq.l  #6,d1
        moveq   #48,d2
        moveq   #16,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
        lea     LaserSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        add.l   #16,d0
        move.l  8(a2),d1
        moveq   #48,d2
        moveq   #16,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
.drn:   add.l   #16,a2
        dbra    d7,.drb

        ; Draw Bottom HUD Bar (1280x40 at y=680)
        lea     HudSpr,a0
        move.l  ScrBack,a1
        moveq   #0,d0
        move.l  #680,d1
        move.l  #1280,d2
        moveq   #40,d3
        move.l  #1280*3,d4
        bsr     _BlitCopy24
        bsr     draw_beam_gauge
        bsr     draw_hud_stats
        bsr     draw_lives_hud
        bsr     draw_score_hud
        bsr     _EnemiesDrawBossBar

        bsr     _DispFlip

        ; If SIM mode, capture 3 key frames across 20s (Frame 150, 500, 900)
        tst.l   AutoSimExit(pc)
        beq.s   .no_snap
        move.l  FrameCount(pc),d0
        cmp.l   #150,d0
        beq.s   .sn_k1
        cmp.l   #500,d0
        beq.s   .sn_k2
        cmp.l   #900,d0
        beq.s   .sn_k3
        bra.s   .no_snap
.sn_k1: move.b  #'1',d1
        bra.s   .sn_go
.sn_k2: move.b  #'2',d1
        bra.s   .sn_go
.sn_k3: move.b  #'3',d1
.sn_go: lea     snap_dyn_name(pc),a0
        move.b  #'0',5(a0)
        move.b  d1,6(a0)
        bsr     save_ppm_frame
.no_snap:

.frame_tail:
        move.l  TimerBase(pc),a6
        lea     EcNow(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcNow+4(pc),d0
        sub.l   FrameEcStart(pc),d0
        move.l  d0,LastRenderTicks
        add.l   d0,RenderTicksSum

        ; Update rolling live FPS every 25 frames (~0.5s window)
        addq.l  #1,FpsFrames
        cmp.l   #25,FpsFrames
        blt.s   .fps_skip
        clr.l   FpsFrames
        move.l  EcNow+4(pc),d0
        move.l  FpsStartEC(pc),d1
        move.l  d0,FpsStartEC
        tst.l   d1
        beq.s   .fps_skip
        sub.l   d1,d0                   ; elapsed ticks for 25 frames
        beq.s   .fps_skip
        move.l  DispEFreq,d1
        mulu.l  #25,d1
        moveq   #0,d2
        divu.l  d0,d2:d1                ; d1 = FPS
        cmp.l   #99,d1
        ble.s   .fps_ok
        move.l  #99,d1
.fps_ok:move.l  d1,LiveFPS
.fps_skip:

        bsr     _DispWaitVBL

        addq.l  #1,FrameCount
        tst.l   AutoSimExit(pc)
        beq     .game_loop
        move.l  FrameCount(pc),d0
        cmp.l   #SIM_FRAMES,d0
        blt     .game_loop

.loop_done:
        move.l  TimerBase(pc),a6
        lea     EcNow(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcNow+4(pc),d0
        sub.l   EcStart(pc),d0
        move.l  d0,TicksRes

        lea     msg_f(pc),a0
        bsr     print_str
        move.l  FrameCount(pc),d0
        bsr     print_dec
        lea     msg_s(pc),a0
        bsr     print_str
        move.l  ShotsFired(pc),d0
        bsr     print_dec
        lea     msg_px(pc),a0
        bsr     print_str
        move.l  PlayerX(pc),d0
        bsr     print_dec
        lea     msg_py(pc),a0
        bsr     print_str
        move.l  PlayerY(pc),d0
        bsr     print_dec
        lea     msg_tk(pc),a0
        bsr     print_str
        move.l  TicksRes(pc),d0
        bsr     print_dec
        lea     msg_ht(pc),a0
        bsr     print_str
        move.l  HitsCount,d0
        bsr     print_dec
        lea     msg_kl(pc),a0
        bsr     print_str
        move.l  KillsCount,d0
        bsr     print_dec
        lea     msg_tc(pc),a0
        bsr     print_str
        move.l  TileCrashCount,d0
        bsr     print_dec
        lea     msg_tb(pc),a0
        bsr     print_str
        move.l  TilesBroken,d0
        bsr     print_dec
        lea     msg_rt(pc),a0
        bsr     print_str
        move.l  RenderTicksSum(pc),d0
        bsr     print_dec
        lea     msg_ef(pc),a0
        bsr     print_str
        move.l  DispEFreq,d0
        bsr     print_dec
        lea     msg_nl(pc),a0
        bsr     print_str

.cleanup:
        move.l  4.w,a6
        move.l  MapMem(pc),d0
        beq.s   .cn
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.cn:
        bsr     _AudioStopAll
        bsr     _Finale2Free
        bsr     _ParallaxFree
        bsr     _EnemiesFree
        bsr     _DispFree
.close_timer:
        move.l  4.w,a6
        lea     TimerReq(pc),a1
        jsr     _LVOCloseDevice(a6)
.close_dos:
        move.l  LogFH(pc),d1
        beq.s   .cd2
        move.l  DosBase(pc),a6
        jsr     _LVOClose(a6)
.cd2:   move.l  4.w,a6
        move.l  DosBase(pc),a1
        jsr     _LVOCloseLibrary(a6)
.exit:  movem.l (sp)+,d2-d7/a2-a6
        moveq   #0,d0
        rts

; ============================================================================
; Bullet & Asset Builders
; ============================================================================
clear_bullets:
        lea     Bullets(pc),a0
        moveq   #MAX_BULLETS*4-1,d0
.cb:    clr.l   (a0)+
        dbra    d0,.cb
        rts

; ----------------------------------------------------------------------------
; _PlayerResetGear - Reset to bare ship ONLY on game start or after losing a life!
; ----------------------------------------------------------------------------
_PlayerResetGear:
        clr.l   PowerStage
        clr.l   WeaponType
        clr.l   ForceState
        clr.l   BeamCharge
        clr.l   ShieldCharge
        clr.l   WasFireDown
        move.l  PlayerX(pc),d0
        add.l   #132,d0
        move.l  d0,ForceX
        move.l  PlayerY(pc),d0
        addq.l  #4,d0
        move.l  d0,ForceY
        rts

; d4 = vy (signed), d5 = damage (1=normal, 18=wave, 30=diffusion)
spawn_bullet:
        tst.l   PowerStage(pc)
        beq.s   .sb_ship
        move.l  ForceX(pc),d1
        add.l   #52,d1
        move.l  ForceY(pc),d2
        add.l   #20,d2
        bra.s   spawn_bullet_at
.sb_ship:
        move.l  PlayerX(pc),d1
        add.l   #122,d1
        move.l  PlayerY(pc),d2
        add.l   #24,d2
; d1 = x, d2 = y, d4 = vy, d5 = damage
spawn_bullet_at:
        lea     Bullets(pc),a0
        moveq   #MAX_BULLETS-1,d0
.sb:    tst.l   (a0)
        beq.s   .found
        add.l   #16,a0
        dbra    d0,.sb
        rts
.found: move.l  d5,(a0)                 ; active = damage (1 / 18 / 30)!
        move.l  d1,4(a0)
        move.l  d2,8(a0)
        move.l  d4,12(a0)
        addq.l  #1,ShotsFired
        movem.l d0-d1,-(sp)
        moveq   #0,d0                   ; SFX_LASER
        move.l  #115,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        rts

spawn_option_bullet:
        ; Top option drone bullet (drawn at PlayerY - 46, height 32)
        lea     Bullets(pc),a0
        moveq   #MAX_BULLETS-1,d0
.sob:   tst.l   (a0)
        beq.s   .sobf
        add.l   #16,a0
        dbra    d0,.sob
        bra.s   .sob_bot
.sobf:  move.l  #1,(a0)
        move.l  PlayerX(pc),d1
        add.l   #48,d1
        move.l  d1,4(a0)
        move.l  PlayerY(pc),d1
        sub.l   #34,d1
        move.l  d1,8(a0)
        clr.l   12(a0)
        addq.l  #1,ShotsFired
.sob_bot:
        ; Bottom option drone bullet (drawn at PlayerY + 78, height 32)
        lea     Bullets(pc),a0
        moveq   #MAX_BULLETS-1,d0
.sob2:  tst.l   (a0)
        beq.s   .sobf2
        add.l   #16,a0
        dbra    d0,.sob2
        rts
.sobf2: move.l  #1,(a0)
        move.l  PlayerX(pc),d1
        add.l   #48,d1
        move.l  d1,4(a0)
        move.l  PlayerY(pc),d1
        add.l   #86,d1
        move.l  d1,8(a0)
        clr.l   12(a0)
        addq.l  #1,ShotsFired
        rts

; Map:
;   0..31  : 8x4 seamless industrial cavern backdrop (tx&7) + ((ty&3)<<3)
;   32..39 : metal floor/ceiling girders (solid)
;   40..51 : biomech alien ribs/tubes (solid)
;   52..55 : destructible glowing orange bio-pods (solid + destructible!)
;   56..59 : dripping slime (non-solid)
build_map:
        movem.l d2-d5/a2,-(sp)
        move.l  MapMem(pc),a2
        moveq   #0,d3                   ; y = 0..MAP_H-1
.y:     moveq   #0,d2                   ; x = 0..MAP_W-1
.x:     ; Top ceiling girders (y < 2) & biomech overhang (y == 2)
        cmp.l   #2,d3
        blt.s   .girder
        cmp.l   #2,d3
        beq.s   .biomech
        ; Bottom floor girders (y >= 40) & biomech crust (y == 39)
        cmp.l   #40,d3
        bge.s   .girder
        cmp.l   #39,d3
        beq.s   .biomech

        ; Periodic biomech pillars with embedded destructible bio-pods (52..55)
        move.l  d2,d0
        and.l   #31,d0
        cmp.l   #14,d0
        blt.s   .chk_slime
        cmp.l   #17,d0
        bgt.s   .chk_slime
        cmp.l   #11,d3
        blt.s   .pillar
        cmp.l   #32,d3
        bge.s   .pillar
.chk_slime:
        cmp.l   #3,d3
        bne.s   .open
        move.l  d2,d0
        and.l   #7,d0
        cmp.l   #3,d0
        bne.s   .open
        move.l  d2,d0
        and.l   #3,d0
        add.b   #56,d0                  ; dripping slime 56..59
        move.b  d0,(a2)+
        bra.s   .nx
.open:  move.l  d2,d0
        and.l   #7,d0
        move.l  d3,d1
        and.l   #3,d1
        lsl.l   #3,d1
        add.l   d1,d0                   ; 0..31 seamless cavern backdrop
        move.b  d0,(a2)+
        bra.s   .nx
.girder:
        move.l  d2,d0
        eor.l   d3,d0
        and.l   #7,d0
        add.b   #32,d0                  ; 32..39 metal girders
        move.b  d0,(a2)+
        bra.s   .nx
.biomech:
        move.l  d2,d0
        add.l   d3,d0
        and.l   #7,d0
        cmp.l   #5,d0
        beq.s   .biopod
        add.b   #40,d0                  ; 40..47 biomech ribs
        move.b  d0,(a2)+
        bra.s   .nx
.pillar:
        cmp.l   #15,d0
        blt.s   .biomech
        cmp.l   #16,d0
        bgt.s   .biomech
        move.l  d3,d1
        and.l   #3,d1
        cmp.l   #2,d1
        bne.s   .biomech
.biopod:
        move.l  d2,d0
        eor.l   d3,d0
        and.l   #3,d0
        add.b   #52,d0                  ; 52..55 glowing orange destructible bio-pods
        move.b  d0,(a2)+
.nx:    addq.l  #1,d2
        cmp.l   #MAP_W,d2
        blt.s   .x
        addq.l  #1,d3
        cmp.l   #MAP_H,d3
        blt.s   .y
        movem.l (sp)+,d2-d5/a2
        rts

save_ppm_frame:
        movem.l d2-d4/a6,-(sp)
        move.l  DosBase(pc),a6
        move.l  a0,d1
        move.l  #MODE_NEWFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq.s   .sx
        move.l  d4,d1
        lea     ppm_hdr(pc),a0
        move.l  a0,d2
        moveq   #15,d3
        jsr     _LVOWrite(a6)
        move.l  d4,d1
        move.l  ScrBack,d2
        move.l  #1280*720*3,d3
        jsr     _LVOWrite(a6)
        move.l  d4,d1
        jsr     _LVOClose(a6)
.sx:    movem.l (sp)+,d2-d4/a6
        rts

write_lvlerr_file:
        movem.l d2-d4/a6,-(sp)
        move.l  DosBase(pc),a6
        lea     lvlerr_file(pc),a0
        move.l  a0,d1
        move.l  #MODE_NEWFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq.s   .wx
        move.l  LvlLoadErr,d0
        add.b   #'0',d0
        lea     lvlerr_ch(pc),a0
        move.b  d0,(a0)
        move.l  d4,d1
        move.l  a0,d2
        moveq   #1,d3
        jsr     _LVOWrite(a6)
        move.l  d4,d1
        jsr     _LVOClose(a6)
.wx:    movem.l (sp)+,d2-d4/a6
        rts
lvlerr_file: dc.b "RAM:lvlerr.txt",0
lvlerr_ch:   dc.b "0",0
        even

print_str:
        movem.l d2-d3/a6,-(sp)
        move.l  a0,d2
        moveq   #0,d3
.l:     tst.b   (a0)+
        beq.s   .w
        addq.l  #1,d3
        bra.s   .l
.w:     move.l  DosBase(pc),a6
        move.l  StdOut(pc),d1
        beq.s   .w2
        jsr     _LVOWrite(a6)
.w2:    move.l  LogFH(pc),d1
        beq.s   .w3
        jsr     _LVOWrite(a6)
.w3:    movem.l (sp)+,d2-d3/a6
        rts

print_dec:
        movem.l d2-d3/a0-a1,-(sp)
        lea     decbuf+12(pc),a0
        clr.b   (a0)
        tst.l   d0
        bne.s   .dl
        move.b  #'0',-(a0)
        bra.s   .dp
.dl:    moveq   #0,d1
        divu.l  #10,d1:d0
        add.b   #'0',d1
        move.b  d1,-(a0)
        tst.l   d0
        bne.s   .dl
.dp:    bsr     print_str
        movem.l (sp)+,d2-d3/a0-a1
        rts

dosname:    dc.b "dos.library",0
timername:  dc.b "timer.device",0
logname:    dc.b "RAM:shooter.log",0
simfile:    dc.b "RAM:SIM",0
snap1_name: dc.b "RAM:snap1.ppm",0
snap_dyn_name: dc.b "RAM:t00.ppm",0
snap_title_name: dc.b "RAM:snap_title.ppm",0
title_file: dc.b "RAM:title.raw",0
        even
snap2_name: dc.b "RAM:snap2.ppm",0
snap3_name: dc.b "RAM:snap3.ppm",0
ppm_hdr:    dc.b "P6",10,"1280 720",10,"255",10,0
arg_tmpl:   dc.b "SIM/S",0
msg_simok:  dc.b "MODE: SIM=1 (300 frames / 6s diag)",10,0
msg_lvlerr: dc.b "LVLERR=",0
msg_nosim:  dc.b "MODE: INTERACTIVE (ESC to quit)",10,0
msg_f:      dc.b "V4_TileShooter;FRAMES=",0
msg_s:      dc.b ";SHOTS=",0
msg_px:     dc.b ";PX=",0
msg_py:     dc.b ";PY=",0
msg_tk:     dc.b ";TICKS=",0
msg_ht:     dc.b ";HITS=",0
msg_kl:     dc.b ";KILLS=",0
msg_tc:     dc.b ";TILECRASH=",0
msg_tb:     dc.b ";TILESBROKEN=",0
msg_rt:     dc.b ";RENDERTICKS=",0
msg_ef:     dc.b ";EFREQ=",0
msg_nl:     dc.b 10,0
        even
DosBase:    dc.l 0
TimerBase:  dc.l 0
StdOut:     dc.l 0
LogFH:      dc.l 0
AutoSimExit:dc.l 0
ArgArray:   dc.l 0
RdArgsPtr:  dc.l 0
MapMem:     dc.l 0
PlayerX:    dc.l 200
PlayerY:    dc.l 340
CamX:       dc.l 0
CamY:       dc.l 0
CurInput:   dc.l 0
FireCD:     dc.l 0
BeamCharge: dc.l 0
ShieldCharge:dc.l 0
PowerStage: dc.l 0
ForceFireCD:dc.l 0
WasFireDown:dc.l 0
ForceState: dc.l 0
        xdef    ForceX
        xdef    ForceY
        xdef    CurInput
        xdef    PowerStage
        xdef    ShieldCharge
        xdef    ForceState
        xdef    _PlayerResetGear
ForceX:     dc.l 342
ForceY:     dc.l 344
ShotsFired: dc.l 0
FrameCount: dc.l 0
EcStart:        dc.l 0
FrameEcStart:   dc.l 0
RenderTicksSum: dc.l 0
LastRenderTicks:dc.l 0
TicksRes:       dc.l 0
EcNow:      dc.l 0,0
decbuf:     ds.b 16
TimerReq:   ds.b 48
Bullets:    ds.l MAX_BULLETS*4          ; active, x, y, vy

; ----------------------------------------------------------------------------
; draw_beam_gauge - Live Wave Cannon / Diffusion Charge bar in HUD (x=416..776)
; ----------------------------------------------------------------------------
draw_beam_gauge:
        movem.l d2-d7/a0-a1,-(sp)
        move.l  BeamCharge(pc),d4
        mulu.l  #360,d4
        moveq   #0,d5
        divu.l  #100,d5:d4              ; d4 = filled width 0..360 px
        move.l  ScrBack,a1
        add.l   #694*3840+416*3,a1
        moveq   #12,d5                  ; 13 rows tall (y=694..706)
.bgr:   move.l  a1,a0
        move.l  #359,d2
.bgx:   move.l  #359,d3
        sub.l   d2,d3                   ; col 0..359
        cmp.l   d4,d3
        bhs.s   .bg_empty
        ; Violet/red drain flicker while a Giger Bat is latched!
        tst.l   BatDraining
        beq.s   .bg_no_dr
        move.l  FrameCount(pc),d6
        btst    #2,d6
        beq.s   .bg_no_dr
        move.b  #$C0,(a0)+
        move.b  #$20,(a0)+
        move.b  #$E0,(a0)+
        bra.s   .bgn
.bg_no_dr:
        ; Diffusion window (BeamCharge >= 85) -> bright orange-gold flash!
        cmp.l   #85,BeamCharge
        blt.s   .bg_norm
        move.b  #$FF,(a0)+
        move.b  #$D0,(a0)+
        move.b  #$30,(a0)+
        bra.s   .bgn
.bg_norm:
        ; Cyan -> Yellow gradient
        move.l  d3,d6
        lsr.l   #1,d6
        add.l   #40,d6
        cmp.l   #255,d6
        ble.s   .rok
        move.l  #255,d6
.rok:   move.b  d6,(a0)+                ; R
        move.b  #$E8,(a0)+              ; G
        move.l  #255,d6
        sub.l   d3,d6
        bge.s   .bok2
        moveq   #20,d6
.bok2:  move.b  d6,(a0)+                ; B
        bra.s   .bgn
.bg_empty:
        move.b  #$0C,(a0)+
        move.b  #$12,(a0)+
        move.b  #$1E,(a0)+
.bgn:   dbra    d2,.bgx
        add.l   #3840,a1
        dbra    d5,.bgr
        ; Blue SHIELD charge bar directly right of BEAM (x=788..898, y=694..706)
        move.l  ShieldCharge(pc),d4
        mulu.l  #110,d4
        moveq   #0,d5
        divu.l  #100,d5:d4              ; 0..110 px
        move.l  ScrBack,a1
        add.l   #694*3840+788*3,a1
        moveq   #12,d5
.sgr:   move.l  a1,a0
        moveq   #109,d2
.sgx:   moveq   #109,d3
        sub.l   d2,d3
        cmp.l   d4,d3
        bhs.s   .sg_emp
        move.b  #$38,(a0)+              ; electric cyan-blue shield bar!
        move.b  #$B8,(a0)+
        move.b  #$FF,(a0)+
        bra.s   .sgn
.sg_emp:
        move.b  #$0C,(a0)+
        move.b  #$14,(a0)+
        move.b  #$24,(a0)+
.sgn:   dbra    d2,.sgx
        add.l   #3840,a1
        dbra    d5,.sgr
        movem.l (sp)+,d2-d7/a0-a1
        rts

; draw_shield_aura - Round pulsing additive cyan energy bubble around Player Ship!
draw_shield_aura:
        movem.l d2-d4/a0-a1,-(sp)
        move.l  FrameCount(pc),d0
        btst    #0,d0                   ; subtle 25 Hz shimmer when below 70%
        bne.s   .sa_go
        cmp.l   #70,ShieldCharge
        blt.s   .sa_done
.sa_go: lea     ShieldSpr,a0
        move.l  ScrBack,a1
        move.l  PlayerX(pc),d0
        subq.l  #8,d0
        move.l  PlayerY(pc),d1
        sub.l   #12,d1
        move.l  #144,d2
        moveq   #88,d3
        move.l  #144*3,d4
        bsr     _BlitAdd24
.sa_done:
        movem.l (sp)+,d2-d4/a0-a1
        rts

; ----------------------------------------------------------------------------
; draw_lives_hud - Mask out lost ship icons in bottom-right HUD (930/975/1020)
; ----------------------------------------------------------------------------
draw_lives_hud:
        movem.l d2-d6/a0-a1,-(sp)
        move.l  Lives,d4                ; 1..3 remaining
        moveq   #2,d7                   ; icon index 2..0
.li_loop:
        move.l  d7,d0
        addq.l  #1,d0
        cmp.l   d4,d0
        ble.s   .li_keep
        ; Mask out icon at x = 928 + d7*45, y = 692..710 (36x18 px)
        move.l  d7,d1
        mulu.l  #45,d1
        add.l   #928,d1
        mulu.l  #3,d1
        move.l  ScrBack,a1
        add.l   #692*3840,a1
        add.l   d1,a1
        moveq   #17,d5
.lr:    move.l  a1,a0
        moveq   #35,d6
.lx:    move.b  #$16,(a0)+
        move.b  #$1C,(a0)+
        move.b  #$28,(a0)+
        dbra    d6,.lx
        add.l   #3840,a1
        dbra    d5,.lr
.li_keep:
        dbra    d7,.li_loop
        movem.l (sp)+,d2-d6/a0-a1
        rts

; ----------------------------------------------------------------------------
; draw_score_hud - Draw 6-digit live Score at top-left (x=20, y=14)
; ----------------------------------------------------------------------------
draw_score_hud:
        movem.l d2-d7/a2-a3,-(sp)
        move.l  Score,d0
        lea     hud_score_buf+6(pc),a3
        clr.b   (a3)
        moveq   #5,d7
.sc_lp: moveq   #0,d5
        divu.l  #10,d5:d0
        add.b   #'0',d5
        move.b  d5,-(a3)
        dbra    d7,.sc_lp
        move.l  a3,a2
        move.l  #20,d2
        move.l  #14,d3
        move.l  #$00FFFFFF,d4
        bsr     hud_draw_str
        movem.l (sp)+,d2-d7/a2-a3
        rts

hud_score_buf:  ds.b 10
        even

; ----------------------------------------------------------------------------
; draw_hud_stats - Draw "1280X720 24B" + live "XX.XMS" into bottom HUD bar
; ----------------------------------------------------------------------------
draw_hud_stats:
        movem.l d2-d7/a2-a4,-(sp)
        ; Static resolution & bit depth at x=64, y=695 (scale 2x2)
        lea     hud_mode_str(pc),a2
        move.l  #64,d2
        move.l  #695,d3
        move.l  #$00D0F0FF,d4           ; R=D0, G=F0, B=FF (light cyan-white)
        bsr     hud_draw_str

        ; Compute live frame time in tenths of ms: (LastRenderTicks * 10000) / DispEFreq
        move.l  LastRenderTicks(pc),d0
        move.l  DispEFreq,d1
        beq.s   .skip_ft
        mulu.l  #10000,d0
        moveq   #0,d5
        divu.l  d1,d5:d0                ; d0 = tenths of ms
        cmp.l   #999,d0
        ble.s   .ok_ft
        move.l  #999,d0
.ok_ft:
        lea     hud_ft_buf(pc),a3
        moveq   #0,d5
        divu.l  #100,d5:d0              ; d0 = tens, d5 = rem 0..99
        tst.l   d0
        beq.s   .sp_tens
        add.b   #'0',d0
        bra.s   .wr_tens
.sp_tens:
        moveq   #' ',d0
.wr_tens:
        move.b  d0,(a3)+
        move.l  d5,d0
        moveq   #0,d5
        divu.l  #10,d5:d0               ; d0 = ones, d5 = tenths
        add.b   #'0',d0
        move.b  d0,(a3)+
        move.b  #'.',(a3)+
        add.b   #'0',d5
        move.b  d5,(a3)+
        move.b  #'M',(a3)+
        move.b  #'S',(a3)+
        clr.b   (a3)

        lea     hud_ft_buf(pc),a2
        move.l  #184,d2
        move.l  #695,d3
        move.l  #$00FFE860,d4           ; bright yellow
        bsr     hud_draw_str

        ; Draw live "XXFPS" beside frame time (x=242, y=695, bright green)
        move.l  LiveFPS(pc),d0
        lea     hud_fps_buf(pc),a3
        moveq   #0,d5
        divu.l  #10,d5:d0               ; d0 = tens, d5 = ones
        add.b   #'0',d0
        move.b  d0,(a3)+
        add.b   #'0',d5
        move.b  d5,(a3)+
        move.b  #'F',(a3)+
        move.b  #'P',(a3)+
        move.b  #'S',(a3)+
        clr.b   (a3)
        lea     hud_fps_buf(pc),a2
        move.l  #242,d2
        move.l  #695,d3
        move.l  #$0060FF90,d4           ; bright green
        bsr     hud_draw_str
.skip_ft:
        movem.l (sp)+,d2-d7/a2-a4
        rts

; a2 = null-terminated str, d2 = x, d3 = y, d4 = $00RRGGBB
hud_draw_str:
        movem.l d2-d7/a2-a4,-(sp)
        move.l  ScrBack,a4
        mulu.l  #1280*3,d3
        add.l   d3,a4                   ; row base
.ch_loop:
        moveq   #0,d0
        move.b  (a2)+,d0
        beq     .done
        bsr     hud_glyph_ptr           ; -> a0 = 5-byte glyph (bits 2..0)
        moveq   #0,d5                   ; row 0..4
.gr:    move.b  (a0)+,d6
        moveq   #2,d7                   ; col 0..2
.gc:    btst    d7,d6
        beq.s   .next_c
        ; x = d2 + (2-d7)*2, y_off = d5*2 * 3840 (2x2 pixel block)
        moveq   #2,d1
        sub.l   d7,d1
        lsl.l   #1,d1
        add.l   d2,d1
        mulu.l  #3,d1
        move.l  a4,a1
        add.l   d1,a1
        move.l  d5,d1
        mulu.l  #1280*3*2,d1
        add.l   d1,a1
        ; Extract R, G, B from d4
        move.l  d4,d0
        swap    d0
        move.b  d0,(a1)
        move.b  d0,3(a1)
        move.b  d0,3840(a1)
        move.b  d0,3843(a1)
        move.l  d4,d0
        lsr.l   #8,d0
        move.b  d0,1(a1)
        move.b  d0,4(a1)
        move.b  d0,3841(a1)
        move.b  d0,3844(a1)
        move.b  d4,2(a1)
        move.b  d4,5(a1)
        move.b  d4,3842(a1)
        move.b  d4,3845(a1)
.next_c:
        dbra    d7,.gc
        addq.l  #1,d5
        cmp.l   #5,d5
        blt.s   .gr
        addq.l  #8,d2                   ; advance 8 px per char
        bra     .ch_loop
.done:  movem.l (sp)+,d2-d7/a2-a4
        rts

; d0 = ASCII char -> a0 = 5-byte 3x5 bitmap glyph
hud_glyph_ptr:
        lea     hud_glyphs(pc),a0
        cmp.b   #'0',d0
        blt.s   .chk_sp
        cmp.b   #'9',d0
        bgt.s   .chk_lt
        sub.b   #'0',d0
        bra.s   .mul
.chk_sp:
        cmp.b   #'.',d0
        beq.s   .dot
        moveq   #15,d0                  ; space
        bra.s   .mul
.dot:   moveq   #10,d0
        bra.s   .mul
.chk_lt:
        cmp.b   #'X',d0
        bne.s   .cB
        moveq   #11,d0
        bra.s   .mul
.cB:    cmp.b   #'B',d0
        bne.s   .cM
        moveq   #12,d0
        bra.s   .mul
.cM:    cmp.b   #'M',d0
        bne.s   .cS
        moveq   #13,d0
        bra.s   .mul
.cS:    cmp.b   #'S',d0
        bne.s   .cF
        moveq   #14,d0
        bra.s   .mul
.cF:    cmp.b   #'F',d0
        bne.s   .cP
        moveq   #16,d0
        bra.s   .mul
.cP:    cmp.b   #'P',d0
        bne.s   .sp
        moveq   #17,d0
        bra.s   .mul
.sp:    moveq   #15,d0
.mul:   mulu.l  #5,d0
        add.l   d0,a0
        rts

hud_mode_str:   dc.b "1280X720 24B",0
hud_ft_buf:     ds.b 12
hud_fps_buf:    ds.b 8
        even
FpsStartEC:     dc.l 0
FpsFrames:      dc.l 0
LiveFPS:        dc.l 50
hud_glyphs:
        dc.b 7,5,5,5,7                  ; 0
        dc.b 2,6,2,2,7                  ; 1
        dc.b 7,1,7,4,7                  ; 2
        dc.b 7,1,7,1,7                  ; 3
        dc.b 5,5,7,1,1                  ; 4
        dc.b 7,4,7,1,7                  ; 5
        dc.b 7,4,7,5,7                  ; 6
        dc.b 7,1,1,1,1                  ; 7
        dc.b 7,5,7,5,7                  ; 8
        dc.b 7,5,7,1,7                  ; 9
        dc.b 0,0,0,0,2                  ; . (10)
        dc.b 5,5,2,5,5                  ; X (11)
        dc.b 6,5,6,5,6                  ; B (12)
        dc.b 5,7,5,5,5                  ; M (13)
        dc.b 7,4,7,1,7                  ; S (14)
        dc.b 0,0,0,0,0                  ; space (15)
        dc.b 7,4,6,4,4                  ; F (16)
        dc.b 7,5,7,4,4                  ; P (17)
        even

; ----------------------------------------------------------------------------
; load_title_art, draw_title_screen, restart_game, update_highscore
; ----------------------------------------------------------------------------
load_title_art:
        movem.l d2-d5/a6,-(sp)
        clr.l   TitleMem
        move.l  DosBase(pc),a6
        lea     title_file(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq.s   .lt_done
        move.l  4.w,a6
        move.l  #1280*720*3+64,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,TitleMem
        beq.s   .lt_close
        move.l  DosBase(pc),a6
        move.l  d4,d1
        move.l  d0,d2
        move.l  #1280*720*3,d3
        jsr     _LVORead(a6)
.lt_close:
        move.l  DosBase(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
.lt_done:
        movem.l (sp)+,d2-d5/a6
        rts

draw_title_screen:
        movem.l d2-d5/a0-a1,-(sp)
        bsr     _DispBeginFrame
        move.l  TitleMem(pc),d0
        beq.s   .dt_fb
        move.l  d0,a0
        move.l  ScrBack,a1
        move.l  #(1280*720*3)/64-1,d5
.dt_cp: move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        dbra    d5,.dt_cp
        bra.s   .dt_fl
.dt_fb: tst.l   HasParallax
        beq.s   .dt_old
        move.l  CamX(pc),d0
        bsr     _ParallaxDraw
        bra.s   .dt_fl
.dt_old:move.l  CamX(pc),d0
        moveq   #0,d2
        divu.l  #1600,d2:d0
        move.l  d2,d0
        move.l  CamY(pc),d1
        bsr     _DispCopyBG24
.dt_fl: bsr     _DispFlip
        movem.l (sp)+,d2-d5/a0-a1
        rts

update_highscore:
        move.l  Score,d0
        cmp.l   HighScore(pc),d0
        ble.s   .uh_ok
        move.l  d0,HighScore
.uh_ok: rts

restart_game:
        move.l  #200,PlayerX
        move.l  #340,PlayerY
        clr.l   CamX
        clr.l   CamY
        clr.l   ClearDelay
        clr.l   Score
        move.l  #3,Lives
        bsr     _PlayerResetGear
        bsr     clear_bullets
        bsr     _EnemiesInit
        move.l  #STATE_PLAY,GameState
        rts

GameState:  dc.l 0
HighScore:  dc.l 0
ClearDelay: dc.l 0
TitleMem:   dc.l 0

        section data,data
        cnop    0,64
TileSetBin: incbin "assets/tileset.bin"
        cnop    0,64
ShipMidSpr: incbin "assets/ship_mid.bin"
        cnop    0,64
ShipUpSpr:  incbin "assets/ship_up.bin"
        cnop    0,64
ShipDnSpr:  incbin "assets/ship_dn.bin"
        cnop    0,64
ForceSpr:   incbin "assets/force.bin"
        cnop    0,64
ShieldSpr:  incbin "assets/shield.bin"
        cnop    0,64
OptionSpr:  incbin "assets/option.bin"
        cnop    0,64
LaserSpr:   incbin "assets/laser.bin"
        cnop    0,64
ThrusterSpr:incbin "assets/thruster.bin"
        cnop    0,64
HudSpr:     incbin "assets/hud.bin"
        cnop    0,64
OvPauseSpr: incbin "assets/ov_pause.bin"
        cnop    0,64
OvGameOverSpr: incbin "assets/ov_gameover.bin"
        cnop    0,64
OvClearSpr: incbin "assets/ov_clear.bin"
        cnop    0,64
ClearFadeTick:  dc.l 0
PilotFired:     dc.l 0
PilotWait:      dc.l 0
CurStage:       dc.l 2
OvBadDaySpr:incbin "assets/ov_badday.bin"
