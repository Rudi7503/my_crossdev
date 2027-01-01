; ============================================================================
; level3_test.s (v2) - Sharp 640x360->2x2 Level 3 3D Polar Gut Tunnel Benchmark
;   - Uses existing input.s (_InputRead) -> Digital Joypad Port 2 + Apollo-Pad + Keyboard!
;   - 1/8 sectors (8 wedges x 45 deg, TargetSec 0..7)
;   - Sharp 640x360 LUT -> 2x2 MOVE16 on fixed 1280x720x24
;   - Rich dark dripping slime + fused ship wrecks (~12.5% ambient, 50% headlight cone)
;   - Crisp 160x160 real rear hero fighter (8 rotated angles)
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
LUT_W               equ 640
LUT_H               equ 360
SHIP_SZ             equ 160
SHIP_PITCH          equ SHIP_SZ*3           ; 480
SHIP_BYTES          equ SHIP_PITCH*SHIP_SZ  ; 76,800

PH_FLASH1           equ 0
PH_DARK             equ 1
PH_FLASH2           equ 2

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

        moveq   #0,d0                       ; simulator OFF
        bsr     _InputInit

        bsr     _DispInit
        tst.l   d0
        beq     exit_close_timer
        bsr     _DispFreeBG2x

        ; Start at bottom of tunnel (angle 192 -> sector 6)
        move.l  #192,ShipAng
        clr.l   ScrollV
        clr.l   Phase
        move.l  #16,PhaseTick
        move.l  #2,TargetSec                ; top 1/8 wedge!
        move.l  #75,DarkDur
        clr.l   ResultKind
        clr.l   ShakeTick
        move.l  #$2468ACE1,RngSeed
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

        move.l  ShipAng(pc),d1
        btst    #INP_LEFT,d0
        beq.s   .chk_r
        addq.l  #4,d1
.chk_r: btst    #INP_RIGHT,d0
        beq.s   .ang_ok
        subq.l  #4,d1
.ang_ok:
        and.l   #255,d1
        move.l  d1,ShipAng

        addq.l  #3,ScrollV
        and.l   #255,ScrollV

        bsr     update_round

        bsr     _DispBeginFrame
        bsr     render_tunnel_640
        bsr     draw_rear_ship
        bsr     draw_fps_hud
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
; update_round: 1/8 sector (0..7) warning -> dark flight -> 2nd flash + check
; ============================================================================
update_round:
        tst.l   ShakeTick(pc)
        beq.s   .ur_go
        subq.l  #1,ShakeTick
.ur_go: subq.l  #1,PhaseTick
        bgt.s   .ur_done

        move.l  Phase(pc),d0
        cmp.l   #PH_FLASH1,d0
        beq.s   .to_dark
        cmp.l   #PH_DARK,d0
        beq.s   .to_flash2

        bsr     next_rng
        and.l   #7,d0                       ; 1/8 sector (0..7)!
        move.l  d0,TargetSec
        move.l  #PH_FLASH1,Phase
        move.l  #16,PhaseTick
        clr.l   ResultKind
        move.l  DarkDur(pc),d0
        cmp.l   #40,d0
        ble.s   .ur_done
        subq.l  #1,DarkDur
        rts

.to_dark:
        move.l  #PH_DARK,Phase
        move.l  DarkDur(pc),PhaseTick
        rts

.to_flash2:
        move.l  #PH_FLASH2,Phase
        move.l  #14,PhaseTick
        move.l  ShipAng(pc),d0
        lsr.l   #5,d0                       ; PlayerSec (0..7)
        cmp.l   TargetSec(pc),d0
        beq.s   .ur_hit
        move.l  #2,ResultKind
        move.l  #12,ShakeTick
        rts
.ur_hit:
        move.l  #1,ResultKind
.ur_done:
        rts

next_rng:
        move.l  RngSeed(pc),d0
        mulu.l  #1664525,d0
        add.l   #1013904223,d0
        move.l  d0,RngSeed
        lsr.l   #8,d0
        rts

; ============================================================================
; render_tunnel_640: Sharp 640x360 LUT -> 2x2 MOVE16 on 1280x720x24
;   - Ambient wall : 12.5% (>>3 & $1F1F1F) — dark dripping slime visible!
;   - Headlight    : 50%   (>>1 & $7F7F7F) — twin ship beam on player's 1/8 sector!
;   - 1st flash    : 100% + warm amber lift on TargetSec!
;   - 2nd flash    : 50% + green (HIT) / red (MISS)!
; ============================================================================
render_tunnel_640:
        movem.l d2-d7/a2-a6,-(sp)
        lea     GutLut,a2
        lea     GutTex,a3
        move.l  ScrBack,a1
        move.l  ScrollV(pc),d5
        move.l  ShipAng(pc),d6
        lsr.l   #5,d6                       ; player sector (0..7)
        move.l  TargetSec(pc),d7            ; target sector (0..7)

        moveq   #0,d4
        move.l  Phase(pc),d0
        cmp.l   #PH_FLASH1,d0
        bne.s   .chk_f2
        moveq   #1,d4
        bra.s   .rt_start
.chk_f2:
        cmp.l   #PH_FLASH2,d0
        bne.s   .rt_start
        move.l  ResultKind(pc),d0
        cmp.l   #1,d0
        bne.s   .chk_ms
        moveq   #2,d4
        bra.s   .rt_start
.chk_ms:
        moveq   #3,d4

.rt_start:
        move.w  #LUT_H-1,-(sp)
.row:   move.l  a1,a4
        move.w  #LUT_W-1,-(sp)
.px:    moveq   #0,d0
        move.b  (a2)+,d0                    ; u (0..255)
        moveq   #0,d1
        move.b  (a2)+,d1                    ; v (0..255)
        add.b   d5,d1

        move.l  d0,d3
        lsr.l   #5,d3                       ; sector 0..7 (1/8 wedge!)

        lsl.w   #8,d1
        or.b    d0,d1
        move.l  (a3,d1.l*4),d2              ; 0x00RRGGBB

        tst.l   d4
        beq.s   .chk_head
        cmp.l   d7,d3
        bne.s   .chk_head

        cmp.l   #1,d4
        bne.s   .f2_col
        ; 1st bright flash: 100% + soft amber glow
        add.l   #$00282008,d2
        cmp.l   #$00FFFFFF,d2
        ble.s   .emit_2x
        move.l  #$00FFFFFF,d2
        bra.s   .emit_2x
.f2_col:
        lsr.l   #1,d2
        and.l   #$7F7F7F,d2
        cmp.l   #2,d4
        bne.s   .f2_red
        add.l   #$00084810,d2
        bra.s   .emit_2x
.f2_red:
        add.l   #$00580808,d2
        bra.s   .emit_2x

.chk_head:
        cmp.l   d6,d3
        bne.s   .amb_dark
        ; Player's 1/8 sector headlight cone (50%!)
        lsr.l   #1,d2
        and.l   #$7F7F7F,d2
        bra.s   .emit_2x
.amb_dark:
        ; Dark dripping tunnel walls (12.5%!)
        lsr.l   #3,d2
        and.l   #$1F1F1F,d2

.emit_2x:
        move.l  d2,d0
        lsr.l   #8,d0                       ; G
        move.l  d2,d1
        swap    d1                          ; R
        move.b  d1,(a1)+
        move.b  d0,(a1)+
        move.b  d2,(a1)+
        move.b  d1,(a1)+
        move.b  d0,(a1)+
        move.b  d2,(a1)+

        subq.w  #1,(sp)
        bge     .px
        addq.l  #2,sp

        moveq   #59,d0                      ; 2x vertical via MOVE16 (3840 bytes)
.m16:   move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        move16  (a4)+,(a1)+
        dbra    d0,.m16

        subq.w  #1,(sp)
        bge     .row
        addq.l  #2,sp
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ============================================================================
; draw_rear_ship: 160x160 real rear hero fighter hugging circle radius 220px
; ============================================================================
draw_rear_ship:
        movem.l d2-d7/a2-a3,-(sp)
        move.l  ShipAng(pc),d0
        lea     Cos256(pc),a0
        move.w  (a0,d0.l*2),d1
        move.l  d0,d2
        add.l   #64,d2
        and.l   #255,d2
        move.w  (a0,d2.l*2),d2

        muls.w  #215,d1
        asr.l   #8,d1
        move.l  #640,d3
        sub.l   d1,d3
        sub.l   #SHIP_SZ/2,d3

        muls.w  #215,d2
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
.ns:
        move.l  ShipAng(pc),d0
        lsr.l   #5,d0                       ; 0..7 matching 8 ship angles!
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
        move.b  #'1',(a0)+
        move.b  #'/',(a0)+
        move.b  #'8',(a0)+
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
        bne.s   .lg_sl
        lea     glyph_colon(pc),a4
        rts
.lg_sl: cmp.b   #'/',d0
        bne.s   .lg_spc
        lea     glyph_slash(pc),a4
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
glyph_slash: dc.b $01,$01,$02,$04,$08,$10,$10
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
ShipAng:    dc.l 192
ScrollV:    dc.l 0
Phase:      dc.l 0
PhaseTick:  dc.l 16
TargetSec:  dc.l 2
DarkDur:    dc.l 75
ResultKind: dc.l 0
ShakeTick:  dc.l 0
RngSeed:    dc.l $2468ACE1
FpsVal:     dc.l 0
MsVal:      dc.l 0
FrameCnt:   dc.l 0
EFreqLocal: dc.l 709379
EcQuarter:  dc.l 177344
LastEc:     dc.l 0
EcTmp:      ds.l 2
TimerReq:   ds.b 48
HudBuf:     ds.b 64

        section data,data
        cnop    0,8
GutTex:     incbin "assets/level3_gut_tex.raw"
        cnop    0,8
GutLut:     incbin "assets/level3_lut_640.bin"
        cnop    0,8
Ship8:      incbin "assets/level3_ship8.raw"
