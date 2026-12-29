; ============================================================================
; enemies.s - Enemy Waves, AABB Bullet Collision & Additive/Alpha Explosions
; ============================================================================

        xdef    _EnemiesInit
        xdef    _EnemiesFree
        xdef    _EnemiesUpdate
        xdef    _EnemiesDraw
        xdef    _EnemiesSpawnExpl
        xdef    HitsCount
        xdef    KillsCount
        xdef    TileCrashCount
        xdef    Score
        xdef    Lives
        xdef    InvulTimer
        xdef    PlayerDeathTimer
        xdef    WeaponType
        xdef    BatDraining
        xdef    BossActive
        xdef    BossDefeated
        xdef    TrainerMode
        xdef    ExplSpr

        xref    ScrBack
        xref    PrxIsPano
        xref    _Finale2Trigger
        xref    _BlitKey24
        xref    _BlitAlpha24
        xref    _BlitAdd24
        xref    _TileIsSolid
        xref    _TileDamage
        xref    HasParallax
        xref    _AudioPlaySFX
        xref    ForceX
        xref    ForceY
        xref    PowerStage
        xref    ShieldCharge
        xref    _PlayerResetGear
        xref    PlayerX
        xref    PlayerY
        xref    CurInput

_LVOAllocVec    equ -684
_LVOFreeVec     equ -690

MAX_ENEMIES     equ 16
MAX_EXPL        equ 16
MAX_BULLETS     equ 32

; Stage-1 3-minute timeline @ 50 Hz (~9000 frames total)
ACT2_TIME       equ 1750                ; 0:35 escalation start
MIDBOSS_QUIET   equ 3630                ; 1:12.6 quiet pause before mid-boss
MIDBOSS_WARN1   equ 3690                ; 1:13.8 warning SFX 1
MIDBOSS_WARN2   equ 3720                ; 1:14.4 warning SFX 2
MIDBOSS_TIME    equ 3750                ; 1:15.0 mid-boss arrival
ACT3_TIME       equ 5250                ; 1:45.0 act 3 high-intensity push
BOSS_QUIET_FROM equ 7630                ; 2:32.6 quiet pause before end-boss
BOSS_WARN1      equ 7690                ; 2:33.8 boss warning SFX 1
BOSS_WARN2      equ 7720                ; 2:34.4 boss warning SFX 2
BOSS_TIME       equ 7750                ; 2:35.0 end-boss arrival (~25s fight -> 3:00!)
MIDBOSS_MAX_HP  equ 90
BOSS_MAX_HP     equ 200
BOSS_RAGE_HP    equ 80

        section code,code

; ----------------------------------------------------------------------------
; _EnemiesInit -> d0 = 1 OK, 0 Fail
; ----------------------------------------------------------------------------
_EnemiesInit:
        lea     Enemies(pc),a0
        moveq   #MAX_ENEMIES*7-1,d0
.ce:    clr.l   (a0)+
        dbra    d0,.ce

        lea     Explosions(pc),a0
        moveq   #MAX_EXPL*4-1,d0
.cx:    clr.l   (a0)+
        dbra    d0,.cx

        lea     BossOrbs(pc),a0
        moveq   #8*4-1,d0
.co:    clr.l   (a0)+
        dbra    d0,.co

        clr.l   SpawnTimer
        clr.l   WaveSeed
        clr.l   HitsCount
        clr.l   KillsCount
        clr.l   TileCrashCount
        clr.l   BossTimer
        clr.l   BossRecoil
        clr.l   BossActive
        move.l  #BOSS_MAX_HP,BossHP
        clr.l   BossFlash
        clr.l   BossDeathTimer
        clr.l   BossDefeated
        clr.l   BossPartsOn
        clr.l   Boss2MouthPhase
        clr.l   Boss2CannonIdx
        clr.l   PlayerDeathTimer
        clr.l   Score
        move.l  #3,Lives
        clr.l   InvulTimer
        clr.l   WeaponType
        clr.l   PowActive
        clr.l   PowKillCnt
        clr.l   BatDraining
        move.l  #60,BatSpawnCD
        lea     Bats(pc),a0
        moveq   #11,d0
.cb_lp: clr.l   (a0)+
        dbra    d0,.cb_lp
        clr.l   CarrierActive
        move.l  #70,CarrierCD
        clr.l   MidBossActive
        clr.l   MidBossDefeated
        move.l  #MIDBOSS_MAX_HP,MidBossHP
        move.l  #1280,MidBossX
        move.l  #250,MidBossY
        move.l  #40,TurretCD
        clr.l   TurretSide
        lea     Turrets(pc),a0
        moveq   #MAX_TURRETS*6-1,d0
.ct_lp: clr.l   (a0)+
        dbra    d0,.ct_lp
        move.l  #1280,BossX
        move.l  #192,BossY
        moveq   #1,d0
        rts

_EnemiesFree:
        rts

; ----------------------------------------------------------------------------
; _EnemiesUpdate - a0 = Bullets array, d0 = CamX, d1 = CamY
;   Enemy struct (28 bytes / 7 longs):
;     0: active, 4: x (screen), 8: y (screen), 12: vx, 16: vy, 20: hp, 24: type (0=dumb, 1=evasive)
; ----------------------------------------------------------------------------
_EnemiesUpdate:
        movem.l d2-d7/a2-a4,-(sp)
        move.l  a0,a4                   ; save Bullets ptr
        move.l  d0,CurCamX
        move.l  d1,CurCamY

        ; --- 1) Scripted 3-Minute Stage-1 Wave Choreography (3 Acts + Boss Pauses) ---
        move.l  BossTimer(pc),d0
        ; Act 1 formations (0:00 - 0:35)
        cmp.l   #30,d0
        beq     .wave_v
        cmp.l   #110,d0
        beq     .wave_pincer
        cmp.l   #200,d0
        beq     .wave_swarm
        cmp.l   #650,d0
        beq     .wave_v
        cmp.l   #1100,d0
        beq     .wave_pincer
        cmp.l   #1500,d0
        beq     .wave_swarm
        ; Act 2 formations (0:35 - 1:15)
        cmp.l   #1800,d0
        beq     .wave_pincer
        cmp.l   #2300,d0
        beq     .wave_swarm
        cmp.l   #2800,d0
        beq     .wave_v
        cmp.l   #3250,d0
        beq     .wave_pincer
        ; Act 3 formations (1:45 - 2:35)
        cmp.l   #5300,d0
        beq     .wave_pincer
        cmp.l   #5900,d0
        beq     .wave_swarm
        cmp.l   #6500,d0
        beq     .wave_v
        cmp.l   #7100,d0
        beq     .wave_pincer
        ; Quiet dramatic pause before Mid-Boss (3630..3749)
        cmp.l   #MIDBOSS_QUIET,d0
        blt.s   .wave_esc
        cmp.l   #MIDBOSS_TIME,d0
        blt     .move_en
        ; Quiet dramatic pause before End-Boss (7630..7749)
        cmp.l   #BOSS_QUIET_FROM,d0
        blt.s   .wave_esc
        cmp.l   #BOSS_TIME,d0
        blt     .move_en
.wave_esc:
        ; In Stage 2 Boss Arena, keep arena clean (no random escort spawns!)
        tst.l   PrxIsPano
        beq.s   .we_go
        tst.l   BossActive(pc)
        bne     .move_en
.we_go:
        move.l  SpawnTimer(pc),d1
        beq.s   .do_spawn
        subq.l  #1,d1
        move.l  d1,SpawnTimer
        bra     .move_en
.do_spawn:
        bsr     spawn_enemy
        ; Scale spawn cooldown by act (keep boss fights cleaner with slower escorts)
        move.l  BossTimer(pc),d0
        tst.l   MidBossActive(pc)
        bne.s   .sp_boss_esc
        tst.l   BossActive(pc)
        bne.s   .sp_boss_esc
        cmp.l   #BOSS_TIME,d0
        bge.s   .sp_boss_esc
        cmp.l   #ACT3_TIME,d0
        bge.s   .sp_act3
        cmp.l   #ACT2_TIME,d0
        bge.s   .sp_act2
        move.l  #32,SpawnTimer
        bra     .move_en
.sp_act2:
        move.l  #24,SpawnTimer
        bra     .move_en
.sp_act3:
        move.l  #19,SpawnTimer
        bra     .move_en
.sp_boss_esc:
        move.l  #32,SpawnTimer
        bra     .move_en
.wave_v:
        move.l  #1240,d0
        move.l  #260,d1
        moveq   #0,d2
        bsr     spawn_enemy_at
        move.l  #1200,d0
        move.l  #350,d1
        moveq   #0,d2
        bsr     spawn_enemy_at
        move.l  #1240,d0
        move.l  #440,d1
        moveq   #0,d2
        bsr     spawn_enemy_at
        bra.s   .move_en
.wave_pincer:
        move.l  #1220,d0
        move.l  #170,d1
        moveq   #1,d2
        bsr     spawn_enemy_at
        move.l  #1260,d0
        move.l  #230,d1
        moveq   #1,d2
        bsr     spawn_enemy_at
        move.l  #1220,d0
        move.l  #470,d1
        moveq   #1,d2
        bsr     spawn_enemy_at
        move.l  #1260,d0
        move.l  #530,d1
        moveq   #1,d2
        bsr     spawn_enemy_at
        bra.s   .move_en
.wave_swarm:
        move.l  #1220,d0
        move.l  #250,d1
        moveq   #0,d2
        bsr     spawn_enemy_at
        move.l  #1250,d0
        move.l  #360,d1
        moveq   #0,d2
        bsr     spawn_enemy_at
        move.l  #1220,d0
        move.l  #470,d1
        moveq   #0,d2
        bsr     spawn_enemy_at

        ; --- 2) Move active enemies + Dodge AI (type 1) + Background Tile Collision ---
.move_en:
        lea     Enemies(pc),a2
        moveq   #MAX_ENEMIES-1,d7
.el:    tst.l   (a2)                    ; active?
        beq     .en

        ; Type 1 (Evasive): scan incoming bullets and dodge up/down!
        tst.l   24(a2)
        beq.s   .do_move
        move.l  4(a2),d2                ; ex
        move.l  8(a2),d3                ; ey
        move.l  a4,a3
        moveq   #MAX_BULLETS-1,d6
.dg:    tst.l   (a3)
        beq.s   .dgn
        move.l  4(a3),d0                ; bx
        cmp.l   d2,d0
        bge.s   .dgn                    ; bullet already past enemy
        move.l  d2,d1
        sub.l   d0,d1
        cmp.l   #220,d1                 ; within 220px ahead?
        bgt.s   .dgn
        move.l  8(a3),d0                ; by
        sub.l   d3,d0
        move.l  d0,d1
        bge.s   .dabs
        neg.l   d1
.dabs:  cmp.l   #36,d1                  ; in vertical danger lane?
        bgt.s   .dgn
        ; Dodge away from bullet!
        tst.l   d0
        bge.s   .dodge_up
        move.l  #5,16(a2)               ; dodge down
        bra.s   .do_move
.dodge_up:
        move.l  #-5,16(a2)              ; dodge up
        bra.s   .do_move
.dgn:   add.l   #16,a3
        dbra    d6,.dg

.do_move:
        move.l  4(a2),d0                ; x
        add.l   12(a2),d0               ; + vx
        cmp.l   #-32,d0
        bgt.s   .xok
        clr.l   (a2)                    ; left screen
        bra     .en
.xok:   move.l  d0,4(a2)
        move.l  8(a2),d1                ; y
        add.l   16(a2),d1               ; + vy
        cmp.l   #16,d1
        bge.s   .y1
        moveq   #16,d1
        neg.l   16(a2)
.y1:    cmp.l   #624,d1
        ble.s   .y2
        move.l  #624,d1
        neg.l   16(a2)
.y2:    move.l  d1,8(a2)

        ; Check Background Tilemap Collision at enemy center (ex+16, ey+16)
        move.l  4(a2),d0
        add.l   #16,d0
        add.l   CurCamX(pc),d0
        move.l  8(a2),d1
        add.l   #16,d1
        add.l   CurCamY(pc),d1
        movem.l d0-d1,-(sp)
        bsr     _TileIsSolid
        tst.l   d0
        beq.s   .no_tcrash
        movem.l (sp)+,d0-d1
        bsr     _TileDamage             ; destroy tile if destructible (4..5)
        ; Crashed into solid background tile -> explode!
        clr.l   (a2)
        addq.l  #1,TileCrashCount
        move.l  4(a2),d0
        move.l  8(a2),d1
        bsr     spawn_explosion
        bra     .en
.no_tcrash:
        addq.l  #8,sp

        ; --- 2b) Enemy Body vs Force Pod (indestructible ramming shield!) ---
        move.l  4(a2),d0                ; ex
        move.l  8(a2),d1                ; ey
        move.l  ForceX,d2
        sub.l   #64,d2
        cmp.l   d2,d0
        blt.s   .chk_pl_col
        add.l   #120,d2
        cmp.l   d2,d0
        bgt.s   .chk_pl_col
        move.l  ForceY,d2
        sub.l   #44,d2
        cmp.l   d2,d1
        blt.s   .chk_pl_col
        add.l   #100,d2
        cmp.l   d2,d1
        bgt.s   .chk_pl_col
        ; Force Pod rammed & destroyed enemy!
        clr.l   (a2)
        addq.l  #1,KillsCount
        add.l   #500,Score
        bsr     spawn_explosion
        movem.l d0-d1,-(sp)
        moveq   #2,d0                   ; SFX_EXPL
        move.l  #195,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        bra     .en

.chk_pl_col:
        ; --- 2c) Enemy Body vs Player Ship Collision! ---
        tst.l   InvulTimer(pc)
        bne.s   .en
        move.l  4(a2),d0                ; ex
        move.l  8(a2),d1                ; ey
        move.l  PlayerX,d2
        sub.l   #58,d2
        cmp.l   d2,d0
        blt.s   .en
        add.l   #154,d2
        cmp.l   d2,d0
        bgt.s   .en
        move.l  PlayerY,d2
        sub.l   #38,d2
        cmp.l   d2,d1
        blt.s   .en
        add.l   #90,d2
        cmp.l   d2,d1
        bgt.s   .en
        ; Direct collision with enemy -> BOTH explode & lose all power-ups!
        clr.l   (a2)
        move.l  #65,PlayerDeathTimer
        move.l  #125,InvulTimer
        bsr     _PlayerResetGear
        move.l  PlayerX,d0
        add.l   #16,d0
        move.l  PlayerY,d1
        add.l   #4,d1
        bsr     spawn_explosion
        add.l   #32,d0
        add.l   #10,d1
        bsr     spawn_explosion
        add.l   #28,d0
        sub.l   #12,d1
        bsr     spawn_explosion
        movem.l d0-d1,-(sp)
        moveq   #6,d0                   ; SFX_BIGEXPL (1.6s blast!)
        move.l  #255,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        tst.l   TrainerMode(pc)
        bne.s   .en
        subq.l  #1,Lives
        bge.s   .en
        clr.l   Lives                   ; keep at 0 -> triggers GAME OVER in main.s!

.en:    add.l   #28,a2
        dbra    d7,.el

        ; --- 3) AABB Collision: Bullets (16x8) vs Enemies (32x32) ---
        move.l  a4,a3                   ; Bullets
        moveq   #MAX_BULLETS-1,d6
.bl:    tst.l   (a3)
        beq     .bn
        move.l  4(a3),d2                ; bx
        move.l  8(a3),d3                ; by

        lea     Enemies(pc),a2
        moveq   #MAX_ENEMIES-1,d7
.cl:    tst.l   (a2)
        beq.s   .cn
        move.l  4(a2),d0                ; ex
        sub.l   d2,d0
        bge.s   .ax
        neg.l   d0
.ax:    cmp.l   #48,d0
        bge.s   .cn
        move.l  8(a2),d1                ; ey
        add.l   #24,d1                  ; center y vs bullet
        sub.l   d3,d1
        bge.s   .ay
        neg.l   d1
.ay:    cmp.l   #30,d1
        bge.s   .cn

        ; Hit!
        clr.l   (a3)                    ; deactivate bullet
        addq.l  #1,HitsCount
        add.l   #100,Score
        subq.l  #1,20(a2)               ; hp--
        bgt.s   .en_hit_sfx
        ; Killed!
        clr.l   (a2)
        addq.l  #1,KillsCount
        add.l   #500,Score
        move.l  4(a2),d0
        move.l  8(a2),d1
        bsr     spawn_explosion
        movem.l d0-d1,-(sp)
        moveq   #2,d0                   ; SFX_EXPL
        move.l  #190,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        ; Drop POW-Armor Crystal every 3rd kill!
        addq.l  #1,PowKillCnt
        cmp.l   #3,PowKillCnt
        blt     .bn
        clr.l   PowKillCnt
        move.l  #1,PowActive
        move.l  4(a2),PowX
        move.l  8(a2),PowY
        bra     .bn
.en_hit_sfx:
        movem.l d0-d1,-(sp)
        moveq   #3,d0                   ; SFX_HIT
        move.l  #120,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        bra.s   .bn

.cn:    add.l   #28,a2
        dbra    d7,.cl

        ; --- 3b) Bullet vs Boss Hitbox (only when BossActive != 0 and not defeated!) ---
        tst.l   BossDefeated(pc)
        bne     .bn
        tst.l   BossActive(pc)
        beq     .bn
        move.l  BossX(pc),d0
        add.l   #40,d0
        cmp.l   d0,d2
        blt     .bn
        add.l   #240,d0
        cmp.l   d0,d2
        bgt     .bn
        move.l  BossY(pc),d1
        add.l   #20,d1
        cmp.l   d1,d3
        blt     .bn
        add.l   #270,d1
        cmp.l   d1,d3
        bgt     .bn
        ; Boss HIT! Normal shot = 1 dmg, Beam = 18 dmg, Diffusion = 30 dmg!
        move.l  (a3),d4                 ; bullet damage stored in active field
        clr.l   (a3)                    ; deactivate bullet
        tst.l   BossDeathTimer(pc)
        bne.s   .bn                     ; already exploding!
        addq.l  #1,HitsCount
        add.l   #100,Score
        move.l  #4,BossFlash
        move.l  d2,d0
        move.l  d3,d1
        sub.l   #16,d1
        bsr     spawn_explosion
        movem.l d0-d1,-(sp)
        moveq   #3,d0                   ; SFX_HIT
        move.l  #125,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        sub.l   d4,BossHP
        bgt.s   .chk_s2_hp
        tst.l   PrxIsPano
        beq.s   .s1_boss_die
        ; Stage 2: NEVER kill/explode boss -> clamp HP and trigger swallow finale!
        move.l  #1,BossHP
        bra.s   .do_s2_trig
.chk_s2_hp:
        tst.l   PrxIsPano
        beq.s   .bn
        cmp.l   #(BOSS_MAX_HP/2),BossHP
        bgt.s   .bn
.do_s2_trig:
        ; Clear all active enemy shots & immediately launch swallow finale!
        lea     BossOrbs(pc),a0
        moveq   #8*4-1,d0
.s2_oclr:
        clr.l   (a0)+
        dbra    d0,.s2_oclr
        move.l  #1,Boss2MouthPhase
        bsr     _Finale2Trigger
        bra.s   .bn
.s1_boss_die:
        ; Boss defeated! Start 80-frame (~1.6s) shaking chain-explosion!
        addq.l  #1,KillsCount
        add.l   #5000,Score
        move.l  #80,BossDeathTimer
        clr.l   BossHP
        movem.l d0-d1,-(sp)
        moveq   #6,d0                   ; SFX_BIGEXPL (1.6s massive cinematic blast!)
        move.l  #255,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1

.bn:    add.l   #16,a3
        dbra    d6,.bl

        ; --- 4) Update BossDeathTimer -> Shatter into 4 falling pieces -> Gone forever! ---
        tst.l   BossDeathTimer(pc)
        beq     .upd_bparts
        subq.l  #1,BossDeathTimer
        move.l  BossDeathTimer(pc),d0
        beq.s   .bdeath_shatter
        ; Violent death shake (+-5px) while exploding!
        btst    #0,d0
        beq.s   .shk_l
        addq.l  #5,BossX
        bra.s   .shk_ok
.shk_l: subq.l  #5,BossX
.shk_ok:
        cmp.l   #40,d0
        bne.s   .bchk_tick
        moveq   #6,d0                   ; 2nd massive blast right before shatter!
        move.l  #255,d1
        bsr     _AudioPlaySFX
        bra.s   .bspawn
.bchk_tick:
        and.l   #3,d0
        bne     .upd_bparts
.bspawn:
        move.l  BossX(pc),d0
        move.l  BossDeathTimer(pc),d2
        mulu.l  #29,d2
        and.l   #255,d2
        add.l   d2,d0
        move.l  BossY(pc),d1
        move.l  BossDeathTimer(pc),d2
        mulu.l  #43,d2
        and.l   #255,d2
        add.l   d2,d1
        bsr     spawn_explosion
        move.l  BossX(pc),d0
        add.l   #70,d0
        move.l  BossY(pc),d1
        add.l   #100,d1
        bsr     spawn_explosion
        add.l   #110,d0
        add.l   #50,d1
        bsr     spawn_explosion
        move.l  BossDeathTimer(pc),d0
        and.l   #7,d0
        bne.s   .upd_bparts
        moveq   #2,d0
        move.l  #220,d1
        bsr     _AudioPlaySFX
        bra.s   .upd_bparts
.bdeath_shatter:
        ; Boss explodes into 4 falling 160x160 pieces & NEVER comes back!
        move.l  #1,BossDefeated
        clr.l   BossActive
        move.l  #1,BossPartsOn
        move.l  BossX(pc),d0
        move.l  BossY(pc),d1
        lea     BossParts(pc),a0
        ; Piece 0 (Top-Left: skull)
        move.l  d0,(a0)
        move.l  d1,4(a0)
        move.l  #-3,8(a0)
        move.l  #-5,12(a0)
        ; Piece 1 (Top-Right: crest)
        move.l  d0,16(a0)
        add.l   #160,16(a0)
        move.l  d1,20(a0)
        move.l  #2,24(a0)
        move.l  #-6,28(a0)
        ; Piece 2 (Bottom-Left: twin cannons)
        move.l  d0,32(a0)
        move.l  d1,36(a0)
        add.l   #160,36(a0)
        move.l  #-2,40(a0)
        move.l  #-2,44(a0)
        ; Piece 3 (Bottom-Right: torso/tail)
        move.l  d0,48(a0)
        add.l   #160,48(a0)
        move.l  d1,52(a0)
        add.l   #160,52(a0)
        move.l  #2,56(a0)
        move.l  #-3,60(a0)
        ; Final shattering boom!
        moveq   #6,d0
        move.l  #255,d1
        bsr     _AudioPlaySFX
        ; Clear all active purple boss orbs
        lea     BossOrbs(pc),a0
        moveq   #8*4-1,d0
.co_clr:clr.l   (a0)+
        dbra    d0,.co_clr

.upd_bparts:
        tst.l   BossPartsOn(pc)
        beq.s   .no_bdeath
        lea     BossParts(pc),a2
        moveq   #0,d6                   ; count still on-screen
        moveq   #3,d7
.bp_lp: move.l  4(a2),d1
        cmp.l   #740,d1
        bge.s   .bp_nxt
        addq.l  #1,d6
        move.l  8(a2),d0
        add.l   d0,(a2)                 ; x += vx
        move.l  12(a2),d0
        add.l   d0,4(a2)                ; y += vy
        ; Gravity every 3rd frame
        move.l  BossTimer(pc),d2
        and.l   #3,d2
        bne.s   .bp_tr
        addq.l  #1,12(a2)               ; vy += 1
.bp_tr: ; Trailing explosion smoke every 4th frame
        move.l  BossTimer(pc),d2
        add.l   d7,d2
        and.l   #3,d2
        bne.s   .bp_nxt
        move.l  (a2),d0
        add.l   #56,d0
        move.l  4(a2),d1
        add.l   #56,d1
        bsr     spawn_explosion
.bp_nxt:add.l   #16,a2
        dbra    d7,.bp_lp
        tst.l   d6
        bne.s   .no_bdeath
        clr.l   BossPartsOn             ; all pieces fell off-screen!
.no_bdeath:
        tst.l   PlayerDeathTimer(pc)
        beq.s   .no_pdeath
        subq.l  #1,PlayerDeathTimer
        move.l  PlayerDeathTimer(pc),d0
        and.l   #3,d0
        bne.s   .no_pdeath
        ; Keep erupting fireballs across the destroyed Player Ship!
        move.l  PlayerX,d0
        move.l  PlayerDeathTimer(pc),d2
        mulu.l  #17,d2
        and.l   #95,d2
        add.l   d2,d0
        move.l  PlayerY,d1
        move.l  PlayerDeathTimer(pc),d2
        mulu.l  #13,d2
        and.l   #47,d2
        add.l   d2,d1
        bsr     spawn_explosion
        move.l  PlayerX,d0
        add.l   #36,d0
        move.l  PlayerY,d1
        add.l   #10,d1
        bsr     spawn_explosion
.no_pdeath:
        tst.l   InvulTimer(pc)
        ble.s   .no_inv
        subq.l  #1,InvulTimer
.no_inv:
        tst.l   PowActive(pc)
        beq.s   .no_pow
        subq.l  #2,PowX
        bgt.s   .pow_col
        clr.l   PowActive
        bra.s   .no_pow
.pow_col:
        ; Check pickup by Player Ship or Force Pod!
        move.l  PowX(pc),d0
        move.l  PowY(pc),d1
        move.l  PlayerX,d2
        sub.l   #20,d2
        cmp.l   d2,d0
        blt.s   .chk_fpow
        add.l   #156,d2
        cmp.l   d2,d0
        bgt.s   .chk_fpow
        move.l  PlayerY,d2
        sub.l   #20,d2
        cmp.l   d2,d1
        blt.s   .chk_fpow
        add.l   #96,d2
        cmp.l   d2,d1
        bgt.s   .chk_fpow
        bra.s   .got_pow
.chk_fpow:
        move.l  ForceX,d2
        sub.l   #20,d2
        cmp.l   d2,d0
        blt.s   .no_pow
        add.l   #88,d2
        cmp.l   d2,d0
        bgt.s   .no_pow
        move.l  ForceY,d2
        sub.l   #20,d2
        cmp.l   d2,d1
        blt.s   .no_pow
        add.l   #88,d2
        cmp.l   d2,d1
        bgt.s   .no_pow
.got_pow:
        clr.l   PowActive
        add.l   #500,Score
        movem.l d0-d1,-(sp)
        moveq   #4,d0                   ; SFX_POWERUP
        move.l  #220,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        ; Power-Up Progression: 1=Force Lv1, 2=Shield (+100%), 3=Options+Force Lv2, 4=Force Lv3!
        move.l  PowerStage,d3
        cmp.l   #4,d3
        bge.s   .ps_max
        addq.l  #1,d3
        move.l  d3,PowerStage
.ps_max:
        cmp.l   #2,d3
        blt.s   .ps_no_sh
        move.l  #100,ShieldCharge       ; fill shield when unlocking/upgrading!
.ps_no_sh:
        move.l  BossTimer(pc),d2
        lsr.l   #5,d2
        and.l   #3,d2
        move.l  d2,d3
        cmp.l   #3,d3
        blt.s   .wp_ok
        moveq   #1,d3
.wp_ok: addq.l  #1,d3                   ; 1=Red, 2=Blue, 3=Yellow
        move.l  d3,WeaponType
        bsr     spawn_explosion
.no_pow:
        lea     Explosions(pc),a2
        moveq   #MAX_EXPL-1,d7
.xl:    tst.l   (a2)
        beq.s   .xn
        subq.l  #1,(a2)
.xn:    add.l   #16,a2
        dbra    d7,.xl

        ; --- 5) Boss Entrance (Stage 1: timer+MidBoss; Stage 2: CamX >= 3264!) ---
        addq.l  #1,BossTimer
        tst.l   BossDefeated(pc)
        bne     .skip_boss_upd
        tst.l   PrxIsPano
        beq.s   .s1_boss_chk
        ; Stage 2: activate integrated Xenomorph wall-boss once camera stops at 3264!
        tst.l   BossActive(pc)
        bne.s   .s2_boss_on
        cmp.l   #3264,CurCamX(pc)
        blt     .skip_boss_upd
        move.l  #1,BossActive
        move.l  #810,BossX
        move.l  #110,BossY
.s2_boss_on:
        ; Phase 2 (HP <= 50% OR 3:00 / 9000 frames elapsed): clear orbs & trigger finale immediately!
        cmp.l   #9000,BossTimer(pc)
        bge.s   .s2_go_p2
        cmp.l   #(BOSS_MAX_HP/2),BossHP
        bgt.s   .s2_fire_3
.s2_go_p2:
        move.l  #1,Boss2MouthPhase
        lea     BossOrbs(pc),a2
        moveq   #8*4-1,d7
.s2_clr_orbs:
        clr.l   (a2)+
        dbra    d7,.s2_clr_orbs
        bsr     _Finale2Trigger
        bra     .skip_boss_upd
.s2_fire_3:
        ; Phase 1: alternate firing slow heavy aimed orbs from the 3 cannons every 24 frames!
        move.l  BossTimer(pc),d0
        moveq   #0,d1
        divu.l  #24,d1:d0
        tst.l   d1
        bne     .skip_boss_upd
        lea     BossOrbs(pc),a2
        moveq   #7,d7
.s2_fo: tst.l   (a2)
        beq.s   .s2_sp_orb
        add.l   #16,a2
        dbra    d7,.s2_fo
        bra     .skip_boss_upd
.s2_sp_orb:
        move.l  #2,(a2)                 ; type 2 = slow heavy cannon orb!
        move.l  Boss2CannonIdx(pc),d3
        move.l  d3,d4
        addq.l  #1,d4
        cmp.l   #3,d4
        blt.s   .s2_ci_ok
        moveq   #0,d4
.s2_ci_ok:
        move.l  d4,Boss2CannonIdx
        tst.l   d3
        beq.s   .s2_can0
        cmp.l   #1,d3
        beq.s   .s2_can1
        move.l  #945,d1                 ; Cannon 2: lower arm
        move.l  #515,d2
        bra.s   .s2_aim
.s2_can0:
        move.l  #910,d1                 ; Cannon 0: upper arm
        move.l  #360,d2
        bra.s   .s2_aim
.s2_can1:
        move.l  #920,d1                 ; Cannon 1: middle arm
        move.l  #455,d2
.s2_aim:
        move.l  d1,4(a2)
        move.l  d2,8(a2)
        ; Aim slowly toward PlayerY (-2..+2 vy)
        move.l  PlayerY,d3
        sub.l   d2,d3
        asr.l   #6,d3
        cmp.l   #3,d3
        ble.s   .s2_vhi
        moveq   #3,d3
.s2_vhi:cmp.l   #-3,d3
        bge.s   .s2_vlo
        moveq   #-3,d3
.s2_vlo:move.l  d3,12(a2)
        bra     .skip_boss_upd

.s1_boss_chk:
        tst.l   BossActive(pc)
        bne.s   .boss_on
        tst.l   MidBossDefeated(pc)
        beq     .skip_boss_upd
        cmp.l   #BOSS_TIME,BossTimer
        blt.s   .chk_warn_sfx
        move.l  #1,BossActive
        move.l  #1280,BossX
        move.l  #192,BossY
        bra.s   .boss_on
.chk_warn_sfx:
        cmp.l   #BOSS_WARN1,BossTimer
        beq.s   .play_warn
        cmp.l   #BOSS_WARN2,BossTimer
        bne     .skip_boss_upd
.play_warn:
        moveq   #5,d0                   ; SFX_WARN
        move.l  #200,d1
        bsr     _AudioPlaySFX
        bra     .skip_boss_upd
.boss_on:
        ; Stop moving/firing while Boss is actively exploding in BossDeathTimer!
        tst.l   BossDeathTimer(pc)
        bne     .skip_boss_upd
        tst.l   BossFlash(pc)
        ble.s   .no_fl
        subq.l  #1,BossFlash
.no_fl:
        tst.l   BossRecoil(pc)
        ble.s   .no_rec
        subq.l  #2,BossRecoil
        bge.s   .no_rec
        clr.l   BossRecoil
.no_rec:
        lea     SineTab(pc),a0
        move.l  BossTimer(pc),d0
        move.l  d0,d1
        lsr.l   #1,d1
        and.l   #63,d1
        move.b  (a0,d1.l),d1
        ext.w   d1
        ext.l   d1
        asr.l   #1,d1                   ; -24..+24 X sway
        add.l   #916,d1
        add.l   BossRecoil(pc),d1       ; kickback on fire!
        move.l  d1,BossX

        move.l  d0,d2
        add.l   d0,d2                   ; faster Y weave (2x)
        lsr.l   #1,d2
        and.l   #63,d2
        move.b  (a0,d2.l),d2
        ext.w   d2
        ext.l   d2                      ; -48..+48 Y float
        add.l   #192,d2
        move.l  d2,BossY

        ; Smooth entrance slide from right edge (start at BOSS_TIME)
        move.l  BossTimer(pc),d0
        sub.l   #BOSS_TIME,d0
        cmp.l   #64,d0
        bge.s   .boss_in
        moveq   #64,d1
        sub.l   d0,d1
        mulu.l  #6,d1
        add.l   d1,BossX
.boss_in:

        ; Fire purple plasma orbs (Phase A: every 16 frames, Phase B Rage HP<=BOSS_RAGE_HP: every 8 frames!)
        move.l  BossTimer(pc),d0
        cmp.l   #BOSS_RAGE_HP,BossHP
        bgt.s   .phase_a
        and.l   #7,d0
        bra.s   .chk_fire_orb
.phase_a:
        and.l   #15,d0
.chk_fire_orb:
        bne.s   .skip_boss_upd
        move.l  #12,BossRecoil          ; instant recoil kickback!
        lea     BossOrbs(pc),a2
        moveq   #7,d7
.fo:    tst.l   (a2)
        beq.s   .sp_orb
        add.l   #16,a2
        dbra    d7,.fo
        bra.s   .skip_boss_upd
.sp_orb:
        move.l  #1,(a2)
        move.l  BossX(pc),d1
        move.l  BossY(pc),d2
        move.l  BossTimer(pc),d0
        btst    #4,d0
        beq.s   .orb_up
        add.l   #74,d1                  ; lower cannon X
        add.l   #196,d2                 ; lower cannon Y
        move.l  d1,4(a2)
        move.l  d2,8(a2)
        move.l  #1,12(a2)               ; slight downward angle
        bra.s   .skip_boss_upd
.orb_up:
        add.l   #8,d1                   ; upper cannon X
        add.l   #148,d2                 ; upper cannon Y
        move.l  d1,4(a2)
        move.l  d2,8(a2)
        move.l  BossTimer(pc),d0
        and.l   #32,d0
        beq.s   .vy0
        move.l  #-2,12(a2)              ; upward spread
        bra.s   .skip_boss_upd
.vy0:   clr.l   12(a2)                  ; straight shot
.skip_boss_upd:
        bsr     update_bats
        bsr     update_m3_enemies

        ; Always update ALL enemy/turret/mid-boss/boss orbs every frame!
        lea     BossOrbs(pc),a2
        moveq   #7,d7
.uo:    move.l  (a2),d5                 ; 1 = normal orb (vx=-10), 2 = heavy boss orb (vx=-5)
        beq     .uon
        cmp.l   #2,d5
        bne.s   .uo_norm
        subq.l  #5,4(a2)                ; slow heavy Stage-2 cannon shot!
        bra.s   .uo_chkx
.uo_norm:
        sub.l   #10,4(a2)
.uo_chkx:
        ble     .kill_orb
        move.l  12(a2),d0
        add.l   d0,8(a2)
        cmp.l   #48,8(a2)
        blt     .kill_orb
        cmp.l   #640,8(a2)
        bgt     .kill_orb
        move.l  4(a2),d0
        move.l  8(a2),d1
        ; Check Force Pod Shield collision (ONLY when PowerStage >= 1!)
        tst.l   PowerStage
        beq.s   .no_fblk
        move.l  ForceX,d2
        cmp.l   d2,d0
        blt.s   .no_fblk
        add.l   #56,d2
        cmp.l   d2,d0
        bgt.s   .no_fblk
        move.l  ForceY,d2
        cmp.l   d2,d1
        blt.s   .no_fblk
        add.l   #56,d2
        cmp.l   d2,d1
        bgt.s   .no_fblk
        clr.l   (a2)                    ; orb blocked by Force Pod shield!
        bsr     spawn_explosion
        bra     .uon
.no_fblk:
        ; Check purple orb hit vs Player Ship (when InvulTimer == 0)
        tst.l   InvulTimer(pc)
        bne     .uon
        move.l  PlayerX,d2
        add.l   #16,d2
        cmp.l   d2,d0
        blt.s   .uon
        add.l   #96,d2
        cmp.l   d2,d0
        bgt.s   .uon
        move.l  PlayerY,d2
        add.l   #10,d2
        cmp.l   d2,d1
        blt.s   .uon
        add.l   #44,d2
        cmp.l   d2,d1
        bgt.s   .uon
        move.l  (a2),d5                 ; save orb type (2 = heavy strips full shield!)
        clr.l   (a2)
        ; Energy Shield intercepts normal shots (PowerStage >= 2 & ShieldCharge >= 35)!
        cmp.l   #2,PowerStage
        blt.s   .no_shield_save
        cmp.l   #35,ShieldCharge
        blt.s   .no_shield_save
        cmp.l   #2,d5
        bne.s   .sh_norm_dmg
        clr.l   ShieldCharge            ; heavy Stage-2 cannon shot drains full shield!
        bra.s   .sh_hit_fx
.sh_norm_dmg:
        sub.l   #35,ShieldCharge
.sh_hit_fx:
        move.l  #20,InvulTimer
        movem.l d0-d1,-(sp)
        moveq   #8,d0                   ; SFX_SHIELD_HIT (crystalline absorb!)
        move.l  #210,d1
        bsr     _AudioPlaySFX
        tst.l   ShieldCharge
        bgt.s   .sh_ok
        movem.l d0-d1,-(sp)
        moveq   #9,d0                   ; SFX_SHIELD_BRK!
        move.l  #220,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
.sh_ok:
        movem.l (sp)+,d0-d1
        bsr     spawn_explosion
        bra.s   .uon
.no_shield_save:
        ; Dramatic 65-frame (~1.3s) Player Ship Explosion + lose ALL power-ups!
        move.l  #65,PlayerDeathTimer
        bsr     _PlayerResetGear
        move.l  PlayerX,d0
        add.l   #16,d0
        move.l  PlayerY,d1
        add.l   #4,d1
        bsr     spawn_explosion
        add.l   #32,d0
        add.l   #10,d1
        bsr     spawn_explosion
        add.l   #28,d0
        sub.l   #12,d1
        bsr     spawn_explosion
        movem.l d0-d1,-(sp)
        moveq   #6,d0                   ; SFX_BIGEXPL (massive player ship blast!)
        move.l  #255,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        move.l  #125,InvulTimer         ; covers explosion + respawn blink!
        tst.l   TrainerMode(pc)
        bne.s   .uon
        subq.l  #1,Lives
        bge.s   .uon
        clr.l   Lives                   ; keep at 0 -> triggers GAME OVER in main.s!
        bra     .uon
.kill_orb:
        clr.l   (a2)
.uon:   add.l   #16,a2
        dbra    d7,.uo
        ; Ambient dying embers/smoke over defeated Boss Wreck (wx=17280, wy=576)
        move.l  #17280,d0
        sub.l   CurCamX(pc),d0          ; screen_x of wreck
        cmp.l   #-320,d0
        blt.s   .no_wreck_fx
        cmp.l   #1280,d0
        bgt.s   .no_wreck_fx
        move.l  BossTimer(pc),d2
        and.l   #15,d2
        bne.s   .no_wreck_fx
        add.l   #138,d0                 ; over dying orange chest core
        move.l  #576+96,d1
        sub.l   CurCamY(pc),d1
        bsr     spawn_explosion
        move.l  #17280+76,d0
        sub.l   CurCamX(pc),d0          ; over broken plasma cannon
        move.l  #576+56,d1
        sub.l   CurCamY(pc),d1
        bsr     spawn_explosion
.no_wreck_fx:
        movem.l (sp)+,d2-d7/a2-a4
        rts

; ----------------------------------------------------------------------------
; _EnemiesDraw - Draw active enemies (BlitKey24) & explosions (BlitAdd24)
; ----------------------------------------------------------------------------
_EnemiesDraw:
        movem.l d2-d7/a2-a3,-(sp)
        ; Draw falling Boss debris pieces if shattered!
        tst.l   BossPartsOn(pc)
        beq.s   .chk_boss_draw
        lea     BossParts(pc),a2
        lea     BossPartTab,a3
        moveq   #3,d7
.dr_bp: move.l  4(a2),d1
        cmp.l   #720,d1
        bge.s   .dr_bpn
        move.l  (a2),d0
        move.l  (a3),a0
        move.l  ScrBack,a1
        move.l  #160,d2
        move.l  #160,d3
        move.l  #160*3,d4
        bsr     _BlitKey24
.dr_bpn:add.l   #16,a2
        addq.l  #4,a3
        dbra    d7,.dr_bp
.chk_boss_draw:
        tst.l   PrxIsPano
        bne     .no_muz                 ; Stage 2 boss is integrated into background!
        tst.l   BossDefeated(pc)
        bne     .no_muz
        tst.l   BossActive(pc)
        beq     .no_muz
        ; Draw Biomech Boss (320x320) cycling 8 animation frames (tail whip, arm sway, breathing!)
        move.l  BossTimer(pc),d0
        lsr.l   #2,d0
        and.l   #7,d0
        lea     BossFrameTab(pc),a0
        move.l  (a0,d0.l*4),a0
        move.l  ScrBack,a1
        move.l  BossX(pc),d0
        move.l  BossY(pc),d1
        move.l  #320,d2
        move.l  #320,d3
        move.l  #320*3,d4
        bsr     _BlitKey24

        ; Pulsing additive orange bio-core glow on Boss chest (constant in Phase B Rage HP<=BOSS_RAGE_HP!)
        tst.l   BossFlash(pc)
        bne.s   .do_core
        cmp.l   #BOSS_RAGE_HP,BossHP
        ble.s   .do_core
        move.l  BossTimer(pc),d0
        btst    #2,d0
        beq.s   .no_core
.do_core:
        lea     ExplSpr,a0
        move.l  ScrBack,a1
        move.l  BossX(pc),d0
        add.l   #144,d0
        move.l  BossY(pc),d1
        add.l   #116,d1
        moveq   #48,d2
        moveq   #48,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
        tst.l   BossFlash(pc)
        beq.s   .no_core
        ; Double-bright additive hit flash on chest & skull
        lea     ExplSpr,a0
        move.l  ScrBack,a1
        move.l  BossX(pc),d0
        add.l   #110,d0
        move.l  BossY(pc),d1
        add.l   #70,d1
        moveq   #48,d2
        moveq   #48,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
.no_core:
        ; Pulsing purple muzzle flash on Boss arm cannons disabled (all enemy/boss shots remain active!)
        bra.s   .no_muz
        move.l  BossTimer(pc),d0
        btst    #3,d0
        beq.s   .no_muz
        lea     PorbSpr,a0
        move.l  ScrBack,a1
        move.l  BossX(pc),d0
        add.l   #4,d0
        move.l  BossY(pc),d1
        add.l   #144,d1
        moveq   #24,d2
        moveq   #24,d3
        move.l  #24*3,d4
        bsr     _BlitAdd24

        lea     PorbSpr,a0
        move.l  ScrBack,a1
        move.l  BossX(pc),d0
        add.l   #74,d0
        move.l  BossY(pc),d1
        add.l   #194,d1
        moveq   #24,d2
        moveq   #24,d3
        move.l  #24*3,d4
        bsr     _BlitAdd24
.no_muz:
        ; Draw 8-slot Boss purple plasma orbs (type 2 = huge glowing Stage-2 cannon orb!)
        lea     BossOrbs(pc),a2
        moveq   #7,d7
.do:    move.l  (a2),d5
        beq.s   .don
        lea     PorbSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        moveq   #24,d2
        moveq   #24,d3
        move.l  #24*3,d4
        bsr     _BlitAdd24
        cmp.l   #2,d5
        bne.s   .don
        ; Extra bright additive orange core around heavy Stage-2 cannon shot!
        lea     ExplSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        sub.l   #12,d0
        move.l  8(a2),d1
        sub.l   #12,d1
        moveq   #48,d2
        moveq   #48,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
.don:   add.l   #16,a2
        dbra    d7,.do

        ; Draw active enemies with organic sine-wave wobble & pulsing core glow
        lea     SineTab(pc),a3
        lea     Enemies(pc),a2
        moveq   #MAX_ENEMIES-1,d7
.de:    tst.l   (a2)
        beq.s   .den
        move.l  BossTimer(pc),d5
        add.l   d5,d5
        move.l  d7,d6
        mulu.l  #11,d6
        add.l   d6,d5
        and.l   #63,d5
        move.b  (a3,d5.l),d5
        ext.w   d5
        ext.l   d5
        asr.l   #2,d5                   ; -12..+12 px vertical wobble

        move.l  BossTimer(pc),d6
        add.l   d7,d6
        lsr.l   #2,d6
        and.l   #3,d6
        tst.l   24(a2)
        beq.s   .e0_sel
        lea     Enemy1FrameTab(pc),a0
        move.l  (a0,d6.l*4),a0
        bra.s   .e0
.e0_sel:
        lea     Enemy0FrameTab(pc),a0
        move.l  (a0,d6.l*4),a0
.e0:    move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        add.l   d5,d1
        moveq   #88,d2
        moveq   #56,d3
        move.l  #88*3,d4
        bsr     _BlitKey24

        ; Pulsing additive bio-core glow on Type 1 interceptors
        tst.l   24(a2)
        beq.s   .den
        move.l  BossTimer(pc),d6
        add.l   d7,d6
        btst    #2,d6
        beq.s   .den
        lea     PorbSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        add.l   #32,d0
        move.l  8(a2),d1
        add.l   d5,d1
        add.l   #16,d1
        moveq   #24,d2
        moveq   #24,d3
        move.l  #24*3,d4
        bsr     _BlitAdd24
.den:   add.l   #28,a2
        dbra    d7,.de

        lea     Explosions(pc),a2
        moveq   #MAX_EXPL-1,d7
.dx:    tst.l   (a2)
        beq.s   .dxn
        lea     ExplSpr,a0
        move.l  ScrBack,a1
        move.l  4(a2),d0
        move.l  8(a2),d1
        moveq   #48,d2
        moveq   #48,d3
        move.l  #48*3,d4
        bsr     _BlitAdd24
.dxn:   add.l   #16,a2
        dbra    d7,.dx

        ; Draw animated 24x24 spinning faceted POW-Armor Crystal (4 frames, R/B/Y)
        tst.l   PowActive(pc)
        beq.s   .no_dpow
        move.l  PowX(pc),d0
        move.l  PowY(pc),d1
        cmp.l   #0,d0
        blt.s   .no_dpow
        cmp.l   #1256,d0
        bgt.s   .no_dpow
        cmp.l   #48,d1
        blt.s   .no_dpow
        cmp.l   #640,d1
        bgt.s   .no_dpow
        ; Soft additive aura pulse behind crystal
        move.l  BossTimer(pc),d2
        btst    #2,d2
        beq.s   .no_paura
        movem.l d0-d1,-(sp)
        lea     PorbSpr,a0
        move.l  ScrBack,a1
        moveq   #24,d2
        moveq   #24,d3
        move.l  #24*3,d4
        bsr     _BlitAdd24
        movem.l (sp)+,d0-d1
.no_paura:
        ; Select color (0=Red, 1=Blue, 2=Yellow) + spin frame (0..3)
        move.l  BossTimer(pc),d2
        lsr.l   #5,d2
        and.l   #3,d2
        cmp.l   #3,d2
        blt.s   .pcol_ok
        moveq   #0,d2
.pcol_ok:
        lsl.l   #2,d2                   ; color * 4
        move.l  BossTimer(pc),d3
        lsr.l   #2,d3
        and.l   #3,d3                   ; spin frame 0..3
        add.l   d3,d2                   ; index 0..11
        lea     PowFrameTab,a0
        move.l  (a0,d2.l*4),a0
        move.l  ScrBack,a1
        moveq   #24,d2
        moveq   #24,d3
        move.l  #24*3,d4
        bsr     _BlitKey24
.no_dpow:
        ; Draw Giger Bio-Leech Bats (80x64, 4 frames: hanging/dive/flap/latched!)
        lea     Bats(pc),a2
        moveq   #MAX_BATS-1,d7
.db_lp: move.l  (a2),d4                 ; state
        beq.s   .db_nxt
        move.l  4(a2),d0
        move.l  8(a2),d1
        cmp.l   #1,d4
        bne.s   .db_f_chk2
        ; State 1 is stored in WORLD coords -> convert to screen coords!
        sub.l   CurCamX(pc),d0
        sub.l   CurCamY(pc),d1
        moveq   #0,d3                   ; frame 0: hanging upside-down!
        bra.s   .db_go
.db_f_chk2:
        cmp.l   #3,d4
        bne.s   .db_flap
        moveq   #3,d3                   ; frame 3: latched violet drain!
        bra.s   .db_go
.db_flap:
        moveq   #1,d3
        move.l  BossTimer(pc),d2
        btst    #2,d2
        beq.s   .db_go
        moveq   #2,d3                   ; alternating wings 1/2
.db_go: lea     BatFrameTab,a0
        move.l  (a0,d3.l*4),a0
        move.l  ScrBack,a1
        moveq   #80,d2
        moveq   #64,d3
        move.l  #80*3,d4
        bsr     _BlitKey24
.db_nxt:add.l   #24,a2
        dbra    d7,.db_lp
        bsr     draw_m3_enemies
        movem.l (sp)+,d2-d7/a2-a3
        rts

; Draw sleek BOSS HP bar at top-center (x=440..840, y=14..27)
        xdef    _EnemiesDrawBossBar
_EnemiesDrawBossBar:
        tst.l   BossDefeated(pc)
        bne.s   .bar_ret
        tst.l   BossActive(pc)
        bne.s   .bar_go
        ; Flash red warning bar strictly during Mid-Boss or End-Boss warning windows!
        move.l  BossTimer(pc),d0
        tst.l   MidBossDefeated(pc)
        bne.s   .chk_bwarn
        cmp.l   #MIDBOSS_WARN1,d0
        blt.s   .bar_ret
        cmp.l   #MIDBOSS_TIME,d0
        bge.s   .bar_ret
        bra.s   .warn_flash
.chk_bwarn:
        cmp.l   #BOSS_QUIET_FROM,d0
        blt.s   .bar_ret
        cmp.l   #BOSS_TIME,d0
        bge.s   .bar_ret
.warn_flash:
        btst    #3,d0
        beq.s   .bar_ret
        move.l  ScrBack,a1
        add.l   #14*3840+440*3,a1
        moveq   #13,d5
.wr:    move.l  a1,a0
        move.l  #399,d2
.wx:    move.b  #$FF,(a0)+
        move.b  #$20,(a0)+
        move.b  #$20,(a0)+
        dbra    d2,.wx
        add.l   #3840,a1
        dbra    d5,.wr
.bar_ret:
        rts
.bar_go:
        movem.l d2-d6/a0-a1,-(sp)
        move.l  ScrBack,a1
        add.l   #14*3840+440*3,a1       ; top-left of bar (400px wide x 14px tall)
        move.l  BossHP(pc),d4
        mulu.l  #400,d4
        moveq   #0,d5
        divu.l  #BOSS_MAX_HP,d5:d4      ; 0..BOSS_MAX_HP -> 0..400 filled px
        moveq   #13,d5                  ; row 0..13
.br:    move.l  a1,a0
        move.l  #399,d2                 ; x 0..399
.bx:    tst.l   d5
        beq.s   .border
        cmp.l   #13,d5
        beq.s   .border
        tst.l   d2
        beq.s   .border
        cmp.l   #399,d2
        beq.s   .border
        ; Inside bar: x < (400 - d2)? Use col = 399 - d2
        move.l  #399,d3
        sub.l   d2,d3
        cmp.l   d4,d3
        bhs.s   .empty
        ; Gradient fill: red -> orange -> yellow
        move.b  #$FF,(a0)+              ; R
        move.l  d3,d6
        lsr.l   #1,d6
        cmp.l   #220,d6
        ble.s   .gok
        move.l  #220,d6
.gok:   move.b  d6,(a0)+                ; G
        move.b  #$30,(a0)+              ; B
        bra.s   .bnx
.empty: move.b  #$14,(a0)+
        move.b  #$18,(a0)+
        move.b  #$24,(a0)+
        bra.s   .bnx
.border:move.b  #$70,(a0)+
        move.b  #$90,(a0)+
        move.b  #$B0,(a0)+
.bnx:   dbra    d2,.bx
        add.l   #3840,a1
        dbra    d5,.br
        movem.l (sp)+,d2-d6/a0-a1
        rts

; ----------------------------------------------------------------------------
; Internal helpers
; ----------------------------------------------------------------------------
spawn_enemy_at:
        lea     Enemies(pc),a0
        moveq   #MAX_ENEMIES-1,d3
.sea:   tst.l   (a0)
        beq.s   .seaf
        add.l   #28,a0
        dbra    d3,.sea
        rts
.seaf:  move.l  #1,(a0)
        move.l  d0,4(a0)
        move.l  d1,8(a0)
        move.l  #-6,12(a0)              ; fast formation speed
        move.l  #1,16(a0)
        move.l  #2,20(a0)
        move.l  d2,24(a0)
        rts

spawn_enemy:
        lea     Enemies(pc),a0
        moveq   #MAX_ENEMIES-1,d0
.se:    tst.l   (a0)
        beq.s   .found
        add.l   #28,a0
        dbra    d0,.se
        rts
.found: move.l  #1,(a0)
        move.l  #1240,4(a0)             ; spawn at right edge
        move.l  WaveSeed(pc),d1
        addq.l  #1,WaveSeed
        mulu.l  #73,d1
        and.l   #255,d1
        add.l   #200,d1                 ; y = 200..455
        move.l  d1,8(a0)
        move.l  #-5,12(a0)              ; vx = -5 px/frame
        move.l  WaveSeed(pc),d1
        and.l   #1,d1
        beq.s   .vy1
        move.l  #-2,16(a0)
        move.l  #1,24(a0)               ; type 1: evasive
        bra.s   .hp
.vy1:   move.l  #2,16(a0)
        clr.l   24(a0)                  ; type 0: dumb
.hp:    move.l  #2,20(a0)               ; 2 HP
        rts

_EnemiesSpawnExpl:
spawn_explosion:
        lea     Explosions(pc),a0
        moveq   #MAX_EXPL-1,d2
.sx:    tst.l   (a0)
        beq.s   .found
        add.l   #16,a0
        dbra    d2,.sx
        rts
.found: move.l  #14,(a0)                ; 14 frames duration
        move.l  d0,4(a0)
        move.l  d1,8(a0)
        rts

Boss2MouthPhase: dc.l 0
Boss2CannonIdx:  dc.l 0
TrainerMode:     dc.l 1                 ; ON by default (infinite lives, toggle with 'T'!)
SpawnTimer: dc.l 0
WaveSeed:   dc.l 0
BossTimer:  dc.l 0
BossX:      dc.l 920
BossY:      dc.l 200
BossRecoil: dc.l 0
BossActive: dc.l 0
BossHP:     dc.l BOSS_MAX_HP
BossFlash:  dc.l 0
BossDeathTimer: dc.l 0
BossDefeated:   dc.l 0
BossPartsOn:    dc.l 0
BossParts:      ds.l 4*4                ; 4 pieces: x, y, vx, vy
PlayerDeathTimer: dc.l 0
Score:      dc.l 0
Lives:      dc.l 3
InvulTimer: dc.l 0
WeaponType: dc.l 0
PowActive:  dc.l 0
PowX:       dc.l 0
PowY:       dc.l 0
PowKillCnt: dc.l 0
HitsCount:      dc.l 0
KillsCount:     dc.l 0
TileCrashCount: dc.l 0
CurCamX:        dc.l 0
CurCamY:        dc.l 0
Enemies:        ds.l MAX_ENEMIES*7      ; active, x, y, vx, vy, hp, type
Explosions:     ds.l MAX_EXPL*4         ; timer, x, y, pad
BossOrbs:       ds.l 8*4                ; active, x, y, vy
SineTab:
        dc.b   0,  5,  9, 14, 18, 23, 27, 31, 34, 37, 40, 42, 44, 46, 47, 48
        dc.b  48, 48, 47, 46, 44, 42, 40, 37, 34, 31, 27, 23, 18, 14,  9,  5
        dc.b   0, -5, -9,-14,-18,-23,-27,-31,-34,-37,-40,-42,-44,-46,-47,-48
        dc.b -48,-48,-47,-46,-44,-42,-40,-37,-34,-31,-27,-23,-18,-14, -9, -5
        even

BossFrameTab:
        dc.l    BossF0,BossF1,BossF2,BossF3,BossF4,BossF5,BossF6,BossF7
MAX_BATS    equ 2
BatSpawnCD: dc.l 60
BatDraining:dc.l 0
BatLastDir: dc.l 0
Bats:       ds.l MAX_BATS*6             ; state, x, y, timer, hp, shake

; ----------------------------------------------------------------------------
; update_bats - Giger Bio-Leech Bats (ceiling hang -> swoop after ship passes
;   -> latch & drain Beam/Shield for 5s (250 frames) -> detach & flee left!)
; ----------------------------------------------------------------------------
update_bats:
        movem.l d2-d7/a2-a4,-(sp)
        clr.l   BatDraining

        subq.l  #1,BatSpawnCD
        bgt.s   .ub_loop_start
        move.l  #320,BatSpawnCD         ; ~6.4s between spawns
        lea     Bats(pc),a2
        moveq   #MAX_BATS-1,d7
.ub_sp: tst.l   (a2)
        beq.s   .ub_do_sp
        add.l   #24,a2
        dbra    d7,.ub_sp
        bra.s   .ub_loop_start
.ub_do_sp:
        move.l  #1,(a2)                 ; state 1 = hanging on ceiling (world coords!)
        move.l  CurCamX(pc),d0
        add.l   #1240,d0
        move.l  d0,4(a2)                ; world_x locked to ceiling!
        move.l  #38,8(a2)               ; world_y = ceiling
        tst.l   HasParallax
        beq.s   .ub_by_ok
        move.l  #104,8(a2)              ; hang cleanly below steel ceiling beam!
.ub_by_ok:
        clr.l   12(a2)                  ; timer
        move.l  #2,16(a2)               ; hp = 2 (easy to shoot!)
        clr.l   20(a2)                  ; shake counter

.ub_loop_start:
        lea     Bats(pc),a2
        moveq   #MAX_BATS-1,d7
.ub_lp: move.l  (a2),d4                 ; state
        beq     .ub_nxt
        cmp.l   #1,d4
        beq.s   .ub_hang
        cmp.l   #2,d4
        beq.s   .ub_dive
        cmp.l   #3,d4
        beq     .ub_latch
        ; state 4: detached & fleeing left off-screen
        subq.l  #7,4(a2)
        subq.l  #1,8(a2)
        cmp.l   #-90,4(a2)
        bgt     .ub_nxt
        clr.l   (a2)
        bra     .ub_nxt

.ub_hang:
        ; Truly locked to ceiling world coordinates! Swoop once ship has flown PAST!
        move.l  4(a2),d0
        sub.l   CurCamX(pc),d0          ; screen_x
        cmp.l   #-90,d0
        bge.s   .uh_ok
        clr.l   (a2)
        bra     .ub_nxt
.uh_ok:
        move.l  PlayerX,d1
        sub.l   #80,d1
        cmp.l   d0,d1
        ble.s   .ub_hit_chk
        ; Convert world coords to screen coords when detaching to dive!
        move.l  d0,4(a2)
        move.l  8(a2),d1
        sub.l   CurCamY(pc),d1
        move.l  d1,8(a2)
        move.l  #2,(a2)                 ; SWOOP!
        bra.s   .ub_hit_chk

.ub_dive:
        move.l  PlayerX,d0
        add.l   #32,d0
        move.l  4(a2),d1
        cmp.l   d0,d1
        beq.s   .ud_y
        blt.s   .ud_r
        subq.l  #5,4(a2)
        bra.s   .ud_y
.ud_r:  addq.l  #5,4(a2)
.ud_y:  move.l  PlayerY,d0
        sub.l   #10,d0
        move.l  8(a2),d1
        cmp.l   d0,d1
        beq.s   .ud_col
        blt.s   .ud_d
        subq.l  #6,8(a2)
        bra.s   .ud_col
.ud_d:  addq.l  #6,8(a2)
.ud_col:
        move.l  4(a2),d0
        move.l  8(a2),d1
        move.l  PlayerX,d2
        sub.l   #48,d2
        cmp.l   d2,d0
        blt.s   .ub_hit_chk
        add.l   #144,d2
        cmp.l   d2,d0
        bgt.s   .ub_hit_chk
        move.l  PlayerY,d2
        sub.l   #44,d2
        cmp.l   d2,d1
        blt.s   .ub_hit_chk
        add.l   #96,d2
        cmp.l   d2,d1
        bgt.s   .ub_hit_chk
        ; LATCHED! Drain Beam & Shield for 5s (250 frames)!
        move.l  #3,(a2)
        move.l  #250,12(a2)
        clr.l   20(a2)
        move.l  #1,BatDraining
        movem.l d0-d1,-(sp)
        moveq   #7,d0                   ; SFX_BAT_LATCH!
        move.l  #220,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        bra     .ub_nxt

.ub_hit_chk:
        move.l  a4,a3                   ; Bullets ptr
        moveq   #MAX_BULLETS-1,d6
.ub_bl: tst.l   (a3)
        beq.s   .ub_bn
        move.l  4(a3),d0
        sub.l   4(a2),d0
        cmp.l   #-24,d0
        blt.s   .ub_bn
        cmp.l   #84,d0
        bgt.s   .ub_bn
        move.l  8(a3),d1
        sub.l   8(a2),d1
        cmp.l   #-16,d1
        blt.s   .ub_bn
        cmp.l   #68,d1
        bgt.s   .ub_bn
        clr.l   (a3)
        subq.l  #1,16(a2)
        bgt.s   .ub_bn
        clr.l   (a2)
        add.l   #300,Score
        addq.l  #1,KillsCount
        move.l  4(a2),d0
        move.l  8(a2),d1
        bsr     spawn_explosion
        bra.s   .ub_nxt
.ub_bn: add.l   #16,a3
        dbra    d6,.ub_bl
        bra.s   .ub_nxt

.ub_latch:
        move.l  PlayerX,d0
        add.l   #28,d0
        move.l  d0,4(a2)
        move.l  PlayerY,d1
        sub.l   #18,d1
        move.l  d1,8(a2)
        move.l  #1,BatDraining
        move.l  BossTimer(pc),d2
        and.l   #15,d2
        bne.s   .ul_no_fx
        bsr     spawn_explosion
.ul_no_fx:
        ; Shake off with rapid Joystick/Keyboard direction reversals (8 reversals -> drop!)
        move.l  CurInput,d0
        and.l   #$0F,d0                 ; UP/DOWN/LEFT/RIGHT mask
        cmp.l   BatLastDir(pc),d0
        beq.s   .ul_no_shk
        move.l  d0,BatLastDir
        addq.l  #1,20(a2)
        cmp.l   #8,20(a2)
        blt.s   .ul_no_shk
        move.l  #4,(a2)                 ; shaken off by player!
        bra.s   .ub_nxt
.ul_no_shk:
        ; Shake off with rapid Force Pod contact!
        tst.l   PowerStage
        beq.s   .ul_no_f
        move.l  ForceX,d0
        sub.l   4(a2),d0
        cmp.l   #-56,d0
        blt.s   .ul_no_f
        cmp.l   #70,d0
        bgt.s   .ul_no_f
        move.l  ForceY,d1
        sub.l   8(a2),d1
        cmp.l   #-52,d1
        blt.s   .ul_no_f
        cmp.l   #52,d1
        bgt.s   .ul_no_f
        addq.l  #2,20(a2)
        cmp.l   #6,20(a2)
        blt.s   .ul_no_f
        move.l  #4,(a2)
        bra.s   .ub_nxt
.ul_no_f:
        subq.l  #1,12(a2)
        bgt.s   .ub_nxt
        move.l  #4,(a2)                 ; 5s over -> detach & flee left!

.ub_nxt:add.l   #24,a2
        dbra    d7,.ub_lp
        movem.l (sp)+,d2-d7/a2-a4
        rts

BatFrameTab:
        dc.l    BatF0,BatF1,BatF2,BatF3

; ============================================================================
; Milestone 3: Red Power-Up Carrier Drone, Floor/Ceiling Turrets & Mid-Boss
; ============================================================================
MAX_TURRETS     equ 4
CarrierActive:  dc.l 0
CarrierX:       dc.l 0
CarrierY:       dc.l 0
CarrierHP:      dc.l 2
CarrierCD:      dc.l 70
TurretCD:       dc.l 40
TurretSide:     dc.l 0
Turrets:        ds.l MAX_TURRETS*6      ; active, x, y, hp, fire_cd, is_top
MidBossActive:  dc.l 0
MidBossDefeated:dc.l 0
MidBossX:       dc.l 1280
MidBossY:       dc.l 250
MidBossHP:      dc.l MIDBOSS_MAX_HP
MidBossFireCD:  dc.l 55
MidBossDir:     dc.l 2

; d0=x, d1=y, d2=vy -> spawn purple orb in shared BossOrbs pool
spawn_enemy_orb:
        lea     BossOrbs(pc),a0
        moveq   #7,d3
.seo:   tst.l   (a0)
        beq.s   .seo_ok
        add.l   #16,a0
        dbra    d3,.seo
        rts
.seo_ok:move.l  #1,(a0)
        move.l  d0,4(a0)
        move.l  d1,8(a0)
        move.l  d2,12(a0)
        rts

; d0=rx, d1=ry, d2=rw, d3=rh -> damage player ship (shield or life loss) if overlapping!
check_player_rect:
        tst.l   InvulTimer(pc)
        bne.s   .cpr_no
        tst.l   PlayerDeathTimer(pc)
        bne.s   .cpr_no
        movem.l d4-d5,-(sp)
        move.l  PlayerX,d4
        add.l   #16,d4
        move.l  d0,d5
        add.l   d2,d5
        cmp.l   d5,d4
        bgt.s   .cpr_out
        add.l   #88,d4
        cmp.l   d0,d4
        blt.s   .cpr_out
        move.l  PlayerY,d4
        add.l   #10,d4
        move.l  d1,d5
        add.l   d3,d5
        cmp.l   d5,d4
        bgt.s   .cpr_out
        add.l   #42,d4
        cmp.l   d1,d4
        blt.s   .cpr_out
        cmp.l   #2,PowerStage
        blt.s   .cpr_die
        cmp.l   #35,ShieldCharge
        blt.s   .cpr_die
        sub.l   #35,ShieldCharge
        move.l  #25,InvulTimer
        movem.l d0-d1,-(sp)
        moveq   #8,d0
        move.l  #210,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        bra.s   .cpr_out
.cpr_die:
        move.l  #65,PlayerDeathTimer
        move.l  #125,InvulTimer
        bsr     _PlayerResetGear
        move.l  PlayerX,d0
        move.l  PlayerY,d1
        bsr     spawn_explosion
        moveq   #6,d0
        move.l  #255,d1
        bsr     _AudioPlaySFX
        tst.l   TrainerMode(pc)
        bne.s   .cpr_out
        subq.l  #1,Lives
        bge.s   .cpr_out
        clr.l   Lives
.cpr_out:
        movem.l (sp)+,d4-d5
.cpr_no:
        rts

; d0=x, d1=y -> guaranteed Power-Up crystal drop!
drop_powerup:
        move.l  #1,PowActive
        move.l  d0,PowX
        move.l  d1,PowY
        rts

update_m3_enemies:
        movem.l d2-d7/a2-a4,-(sp)

        ; --- A) Red Power-Up Carrier Drone ---
        tst.l   CarrierActive(pc)
        bne.s   .car_upd
        subq.l  #1,CarrierCD
        bgt.s   .tur_sp
        move.l  #380,CarrierCD
        move.l  #1,CarrierActive
        move.l  #1260,CarrierX
        move.l  #210,CarrierY
        move.l  #2,CarrierHP
        bra.s   .tur_sp
.car_upd:
        subq.l  #3,CarrierX
        cmp.l   #-80,CarrierX
        bgt.s   .car_bob
        clr.l   CarrierActive
        bra.s   .tur_sp
.car_bob:
        move.l  BossTimer(pc),d0
        btst    #4,d0
        beq.s   .cb_dn
        subq.l  #1,CarrierY
        bra.s   .car_hit
.cb_dn: addq.l  #1,CarrierY
.car_hit:
        move.l  a4,a3                   ; Bullets ptr
        moveq   #MAX_BULLETS-1,d6
.ch_lp: tst.l   (a3)
        beq.s   .ch_nx
        move.l  4(a3),d0
        sub.l   CarrierX(pc),d0
        cmp.l   #-24,d0
        blt.s   .ch_nx
        cmp.l   #74,d0
        bgt.s   .ch_nx
        move.l  8(a3),d1
        sub.l   CarrierY(pc),d1
        cmp.l   #-16,d1
        blt.s   .ch_nx
        cmp.l   #52,d1
        bgt.s   .ch_nx
        clr.l   (a3)
        subq.l  #1,CarrierHP
        bgt.s   .ch_nx
        clr.l   CarrierActive
        add.l   #500,Score
        addq.l  #1,KillsCount
        move.l  CarrierX(pc),d0
        move.l  CarrierY(pc),d1
        bsr     spawn_explosion
        bsr     drop_powerup            ; GUARANTEED crystal drop!
        bra.s   .tur_sp
.ch_nx: add.l   #16,a3
        dbra    d6,.ch_lp

        ; --- B) Floor & Ceiling Turrets (clear & disable during Stage 2 Boss Arena!) ---
.tur_sp:
        tst.l   PrxIsPano
        beq.s   .tur_sp_go
        tst.l   BossActive(pc)
        beq.s   .tur_sp_go
        ; Clear all active turrets during Stage 2 Boss Arena!
        lea     Turrets(pc),a2
        moveq   #MAX_TURRETS*6-1,d7
.ts_clr:clr.l   (a2)+
        dbra    d7,.ts_clr
        bra     .tur_loop
.tur_sp_go:
        subq.l  #1,TurretCD
        bgt.s   .tur_loop
        move.l  #150,TurretCD
        cmp.l   #ACT3_TIME,BossTimer(pc)
        blt.s   .tur_pick
        move.l  #120,TurretCD
.tur_pick:
        lea     Turrets(pc),a2
        moveq   #MAX_TURRETS-1,d7
.ts_lp: tst.l   (a2)
        beq.s   .ts_go
        add.l   #24,a2
        dbra    d7,.ts_lp
        bra.s   .tur_loop
.ts_go: move.l  #1,(a2)
        move.l  CurCamX(pc),d0
        add.l   #1250,d0
        move.l  d0,4(a2)                ; WORLD x locked to floor/ceiling!
        move.l  TurretSide(pc),d0
        eor.l   #1,TurretSide
        move.l  d0,20(a2)               ; is_top (0=floor, 1=ceiling)
        beq.s   .ts_fl
        move.l  #38,8(a2)               ; world_y = ceiling
        tst.l   HasParallax
        beq.s   .ts_fin
        move.l  #108,8(a2)              ; mount cleanly under new steel ceiling beam!
        bra.s   .ts_fin
.ts_fl: move.l  #760,8(a2)              ; world_y = floor
        tst.l   HasParallax
        beq.s   .ts_fin
        move.l  #520,8(a2)              ; mount cleanly on new steel floor lip!
.ts_fin:move.l  #3,12(a2)               ; hp = 3
        move.l  #55,16(a2)              ; fire_cd

.tur_loop:
        lea     Turrets(pc),a2
        moveq   #MAX_TURRETS-1,d7
.tl_lp: tst.l   (a2)
        beq     .tl_nx
        move.l  4(a2),d4
        sub.l   CurCamX(pc),d4          ; d4 = screen_x
        cmp.l   #-64,d4
        bgt.s   .tl_fire
        clr.l   (a2)
        bra     .tl_nx
.tl_fire:
        move.l  8(a2),d5
        sub.l   CurCamY(pc),d5          ; d5 = screen_y
        subq.l  #1,16(a2)
        bgt.s   .tl_hit
        move.l  #80,16(a2)
        move.l  d4,d0
        move.l  d5,d1
        add.l   #20,d1
        moveq   #0,d2
        move.l  PlayerY,d3
        cmp.l   d1,d3
        beq.s   .tf_go
        blt.s   .tf_up
        moveq   #2,d2
        bra.s   .tf_go
.tf_up: moveq   #-2,d2
.tf_go: bsr     spawn_enemy_orb
.tl_hit:
        ; Player body collision vs Turret!
        move.l  d4,d0
        move.l  d5,d1
        moveq   #56,d2
        moveq   #48,d3
        bsr     check_player_rect
        move.l  a4,a3
        moveq   #MAX_BULLETS-1,d6
.th_lp: tst.l   (a3)
        beq.s   .th_nx
        move.l  4(a3),d0
        sub.l   d4,d0
        cmp.l   #-24,d0
        blt.s   .th_nx
        cmp.l   #60,d0
        bgt.s   .th_nx
        move.l  8(a3),d1
        sub.l   d5,d1
        cmp.l   #-16,d1
        blt.s   .th_nx
        cmp.l   #52,d1
        bgt.s   .th_nx
        clr.l   (a3)
        subq.l  #1,12(a2)
        bgt.s   .th_nx
        clr.l   (a2)
        add.l   #250,Score
        addq.l  #1,KillsCount
        move.l  d4,d0
        move.l  d5,d1
        bsr     spawn_explosion
        bra.s   .tl_nx
.th_nx: add.l   #16,a3
        dbra    d6,.th_lp
.tl_nx: add.l   #24,a2
        dbra    d7,.tl_lp

        ; --- C) Biomech War-Core Mid-Boss (Stage 1: 3750 / 1:15; Stage 2: 700 / 14s!) ---
        tst.l   MidBossDefeated(pc)
        bne     .m3_done
        tst.l   MidBossActive(pc)
        bne.s   .mb_upd
        move.l  BossTimer(pc),d0
        tst.l   PrxIsPano
        beq.s   .mb_s1_t
        cmp.l   #640,d0
        beq.s   .mb_warn
        cmp.l   #670,d0
        beq.s   .mb_warn
        cmp.l   #700,d0
        bne     .m3_done
        bra.s   .mb_spawn
.mb_s1_t:
        cmp.l   #MIDBOSS_WARN1,d0
        beq.s   .mb_warn
        cmp.l   #MIDBOSS_WARN2,d0
        beq.s   .mb_warn
        cmp.l   #MIDBOSS_TIME,d0
        bne     .m3_done
.mb_spawn:
        move.l  #1,MidBossActive
        move.l  #MIDBOSS_MAX_HP,MidBossHP
        move.l  #1280,MidBossX
        move.l  #250,MidBossY
        move.l  #45,MidBossFireCD
        bra     .m3_done
.mb_warn:
        moveq   #5,d0                   ; SFX_WARN
        move.l  #190,d1
        bsr     _AudioPlaySFX
        bra     .m3_done
.mb_upd:
        ; Slide into arena to x=960, bob vertically
        cmp.l   #960,MidBossX(pc)
        ble.s   .mb_bob
        subq.l  #3,MidBossX
.mb_bob:
        move.l  MidBossDir(pc),d0
        add.l   d0,MidBossY
        cmp.l   #120,MidBossY(pc)
        bgt.s   .mb_cbot
        move.l  #2,MidBossDir
.mb_cbot:
        cmp.l   #460,MidBossY(pc)
        blt.s   .mb_fire
        move.l  #-2,MidBossDir
.mb_fire:
        subq.l  #1,MidBossFireCD
        bgt.s   .mb_hit
        move.l  #55,MidBossFireCD
        move.l  MidBossX(pc),d0
        move.l  MidBossY(pc),d1
        add.l   #24,d1
        moveq   #0,d2
        bsr     spawn_enemy_orb
        move.l  MidBossX(pc),d0
        move.l  MidBossY(pc),d1
        add.l   #124,d1
        moveq   #0,d2
        bsr     spawn_enemy_orb
.mb_hit:
        ; Player body collision vs Mid-Boss!
        move.l  MidBossX(pc),d0
        move.l  MidBossY(pc),d1
        move.l  #180,d2
        move.l  #148,d3
        bsr     check_player_rect
        move.l  a4,a3
        moveq   #MAX_BULLETS-1,d6
.mh_lp: move.l  (a3),d4                 ; damage (1 / 18 / 30)!
        beq.s   .mh_nx
        move.l  4(a3),d0
        sub.l   MidBossX(pc),d0
        cmp.l   #-24,d0
        blt.s   .mh_nx
        cmp.l   #192,d0
        bgt.s   .mh_nx
        move.l  8(a3),d1
        sub.l   MidBossY(pc),d1
        cmp.l   #-16,d1
        blt.s   .mh_nx
        cmp.l   #160,d1
        bgt.s   .mh_nx
        clr.l   (a3)
        addq.l  #1,HitsCount
        add.l   #100,Score
        move.l  4(a3),d0
        move.l  8(a3),d1
        bsr     spawn_explosion
        sub.l   d4,MidBossHP
        bgt.s   .mh_nx
        ; Mid-Boss destroyed! Big explosion + guaranteed crystal drop!
        clr.l   MidBossActive
        move.l  #1,MidBossDefeated
        add.l   #2500,Score
        addq.l  #1,KillsCount
        move.l  MidBossX(pc),d0
        add.l   #64,d0
        move.l  MidBossY(pc),d1
        add.l   #56,d1
        bsr     spawn_explosion
        bsr     drop_powerup
        movem.l d0-d1,-(sp)
        moveq   #6,d0                   ; SFX_BIGEXPL
        move.l  #240,d1
        bsr     _AudioPlaySFX
        movem.l (sp)+,d0-d1
        bra.s   .m3_done
.mh_nx: add.l   #16,a3
        dbra    d6,.mh_lp
.m3_done:
        movem.l (sp)+,d2-d7/a2-a4
        rts

draw_m3_enemies:
        ; Draw Carrier Drone (72x48)
        tst.l   CarrierActive(pc)
        beq.s   .dm_tur
        lea     CarrierSpr,a0
        move.l  ScrBack,a1
        move.l  CarrierX(pc),d0
        move.l  CarrierY(pc),d1
        moveq   #72,d2
        moveq   #48,d3
        move.l  #72*3,d4
        bsr     _BlitKey24
.dm_tur:
        ; Draw Floor & Ceiling Turrets (56x48)
        lea     Turrets(pc),a2
        moveq   #MAX_TURRETS-1,d7
.dt_lp: tst.l   (a2)
        beq.s   .dt_nx
        lea     TurretDnSpr,a0
        tst.l   20(a2)
        beq.s   .dt_go
        lea     TurretUpSpr,a0
.dt_go: move.l  ScrBack,a1
        move.l  4(a2),d0
        sub.l   CurCamX(pc),d0
        move.l  8(a2),d1
        sub.l   CurCamY(pc),d1
        moveq   #56,d2
        moveq   #48,d3
        move.l  #56*3,d4
        bsr     _BlitKey24
.dt_nx: add.l   #24,a2
        dbra    d7,.dt_lp
        ; Draw Mid-Boss (192x160)
        tst.l   MidBossActive(pc)
        beq.s   .dm_done
        lea     MidBossSpr,a0
        move.l  ScrBack,a1
        move.l  MidBossX(pc),d0
        move.l  MidBossY(pc),d1
        move.l  #192,d2
        move.l  #160,d3
        move.l  #192*3,d4
        bsr     _BlitKey24
.dm_done:
        rts

Enemy0FrameTab:
        dc.l    Enemy0F0,Enemy0F1,Enemy0F2,Enemy0F3
Enemy1FrameTab:
        dc.l    Enemy1F0,Enemy1F1,Enemy1F2,Enemy1F3

        section data,data
        cnop    0,64
BatF0: incbin  "assets/bat_f0.bin"
        cnop    0,64
BatF1: incbin  "assets/bat_f1.bin"
        cnop    0,64
BatF2: incbin  "assets/bat_f2.bin"
        cnop    0,64
BatF3: incbin  "assets/bat_f3.bin"
        cnop    0,64
CarrierSpr: incbin "assets/carrier.bin"
        cnop    0,64
TurretDnSpr:incbin "assets/turret_dn.bin"
        cnop    0,64
TurretUpSpr:incbin "assets/turret_up.bin"
        cnop    0,64
MidBossSpr: incbin "assets/midboss.bin"
        cnop    0,64
Enemy0F0:       incbin  "assets/enemy0_f0.bin"
        cnop    0,64
Enemy0F1:       incbin  "assets/enemy0_f1.bin"
        cnop    0,64
Enemy0F2:       incbin  "assets/enemy0_f2.bin"
        cnop    0,64
Enemy0F3:       incbin  "assets/enemy0_f3.bin"
        cnop    0,64
Enemy1F0:       incbin  "assets/enemy1_f0.bin"
        cnop    0,64
Enemy1F1:       incbin  "assets/enemy1_f1.bin"
        cnop    0,64
Enemy1F2:       incbin  "assets/enemy1_f2.bin"
        cnop    0,64
Enemy1F3:       incbin  "assets/enemy1_f3.bin"
        cnop    0,64
ExplSpr:        incbin  "assets/expl.bin"
        cnop    0,64
BossF0:         incbin  "assets/boss_f0.bin"
        cnop    0,64
BossF1:         incbin  "assets/boss_f1.bin"
        cnop    0,64
BossF2:         incbin  "assets/boss_f2.bin"
        cnop    0,64
BossF3:         incbin  "assets/boss_f3.bin"
        cnop    0,64
BossF4:         incbin  "assets/boss_f4.bin"
        cnop    0,64
BossF5:         incbin  "assets/boss_f5.bin"
        cnop    0,64
BossF6:         incbin  "assets/boss_f6.bin"
        cnop    0,64
BossF7:         incbin  "assets/boss_f7.bin"
        cnop    0,64
BossPartTab:
        dc.l    BossP0,BossP1,BossP2,BossP3
        cnop    0,64
BossP0: incbin  "assets/boss_p0.bin"
        cnop    0,64
BossP1: incbin  "assets/boss_p1.bin"
        cnop    0,64
BossP2: incbin  "assets/boss_p2.bin"
        cnop    0,64
BossP3: incbin  "assets/boss_p3.bin"
        cnop    0,64
PorbSpr:        incbin  "assets/porb.bin"
        cnop    0,64
PowFrameTab:
        dc.l    PowR0,PowR1,PowR2,PowR3
        dc.l    PowB0,PowB1,PowB2,PowB3
        dc.l    PowY0,PowY1,PowY2,PowY3
        cnop    0,64
PowR0:  incbin  "assets/pow_r0.bin"
        cnop    0,64
PowR1:  incbin  "assets/pow_r1.bin"
        cnop    0,64
PowR2:  incbin  "assets/pow_r2.bin"
        cnop    0,64
PowR3:  incbin  "assets/pow_r3.bin"
        cnop    0,64
PowB0:  incbin  "assets/pow_b0.bin"
        cnop    0,64
PowB1:  incbin  "assets/pow_b1.bin"
        cnop    0,64
PowB2:  incbin  "assets/pow_b2.bin"
        cnop    0,64
PowB3:  incbin  "assets/pow_b3.bin"
        cnop    0,64
PowY0:  incbin  "assets/pow_y0.bin"
        cnop    0,64
PowY1:  incbin  "assets/pow_y1.bin"
        cnop    0,64
PowY2:  incbin  "assets/pow_y2.bin"
        cnop    0,64
PowY3:  incbin  "assets/pow_y3.bin"
