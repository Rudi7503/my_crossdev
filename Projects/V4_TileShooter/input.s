; ============================================================================
; input.s - Hardware Input (Joystick Port 2, Apollo-Pad, Keyboard) +
;           Optional Joystick Simulator (toggle with 'J' or CLI 'SIM')
;
; Output bitmask in d0 (_InputRead):
;   Bit 0 = UP      Bit 1 = DOWN    Bit 2 = LEFT    Bit 3 = RIGHT
;   Bit 4 = FIRE    Bit 5 = QUIT (ESC)
; ============================================================================

        xdef    _InputInit
        xdef    _InputRead
        xdef    _InputSetSim
        xdef    SimActive

INP_UP      equ 0
INP_DOWN    equ 1
INP_LEFT    equ 2
INP_RIGHT   equ 3
INP_FIRE    equ 4
INP_QUIT    equ 5
INP_FORCE   equ 6
INP_PAUSE   equ 7
INP_TRAINER equ 8

JOY1DAT     equ $DFF00C
POTGOR      equ $DFF016
POTGO       equ $DFF034
APAD        equ $DFF220
CIAAPRA     equ $BFE001
CIAA_SDR    equ $BFEC01

        section code,code

; ----------------------------------------------------------------------------
; _InputInit - d0 = 1 to start with Joystick Simulator ON, 0 for OFF
; ----------------------------------------------------------------------------
_InputInit:
        move.l  d0,SimActive
        clr.l   SimTick
        clr.l   KeyState
        rts

; ----------------------------------------------------------------------------
; _InputSetSim - d0 = 0/1
; ----------------------------------------------------------------------------
_InputSetSim:
        move.l  d0,SimActive
        rts

; ----------------------------------------------------------------------------
; _InputRead -> d0 = input bitmask (INP_UP..INP_QUIT)
; ----------------------------------------------------------------------------
_InputRead:
        movem.l d2-d3,-(sp)
        moveq   #0,d0

        ; --- 1) Poll Keyboard rawkey via CIA-A SDR ($BFEC01) ---
        ; On Amiga, SDR holds ~(keycode << 1 | up_bit); bit 0 = 0 means key down
        move.b  CIAA_SDR,d1
        not.b   d1
        lsr.b   #1,d1                   ; d1 = raw keycode 0..$7F, C=1 if key UP
        bcs.s   .key_up
        cmp.b   #$45,d1                 ; ESC?
        bne.s   .k_j
        bset    #INP_QUIT,d0
        bra     .hw_joy
.k_j:   cmp.b   #$26,d1                 ; 'J' toggles simulator (debounced)
        bne.s   .k_wasd
        tst.l   JWasDown
        bne     .hw_joy
        move.l  #1,JWasDown
        eor.l   #1,SimActive
        bra     .hw_joy
.k_wasd:
        cmp.b   #$4C,d1                 ; Cursor Up
        beq.s   .ku
        cmp.b   #$11,d1                 ; 'W'
        bne.s   .kd1
.ku:    bset    #INP_UP,KeyState+3
        bra     .hw_joy
.kd1:   cmp.b   #$4D,d1                 ; Cursor Down
        beq.s   .kd
        cmp.b   #$21,d1                 ; 'S'
        bne.s   .kl1
.kd:    bset    #INP_DOWN,KeyState+3
        bra     .hw_joy
.kl1:   cmp.b   #$4F,d1                 ; Cursor Left
        beq.s   .kl
        cmp.b   #$20,d1                 ; 'A'
        bne.s   .kr1
.kl:    bset    #INP_LEFT,KeyState+3
        bra     .hw_joy
.kr1:   cmp.b   #$4E,d1                 ; Cursor Right
        beq.s   .kr
        cmp.b   #$22,d1                 ; 'D'
        bne.s   .kf1
.kr:    bset    #INP_RIGHT,KeyState+3
        bra.s   .hw_joy
.kf1:   cmp.b   #$40,d1                 ; Space = Fire
        bne.s   .k_f
        bset    #INP_FIRE,KeyState+3
        bra.s   .hw_joy
.k_f:   cmp.b   #$23,d1                 ; 'F' = Detach/Recall Force Pod
        bne.s   .k_p
        tst.l   FWasDown
        bne.s   .hw_joy
        move.l  #1,FWasDown
        bset    #INP_FORCE,d0
        bra.s   .hw_joy
.k_p:   cmp.b   #$19,d1                 ; 'P' = Pause toggle (debounced)
        bne.s   .k_t
        tst.l   PWasDown
        bne.s   .hw_joy
        move.l  #1,PWasDown
        bset    #INP_PAUSE,d0
        bra.s   .hw_joy
.k_t:   cmp.b   #$14,d1                 ; 'T' = Trainer mode toggle (debounced)
        bne.s   .hw_joy
        tst.l   TWasDown
        bne.s   .hw_joy
        move.l  #1,TWasDown
        bset    #INP_TRAINER,d0
        bra.s   .hw_joy

.key_up:
        cmp.b   #$26,d1
        bne.s   .ku_clr
        clr.l   JWasDown
        bra.s   .hw_joy
.ku_clr:
        cmp.b   #$4C,d1
        beq.s   .cu
        cmp.b   #$11,d1
        bne.s   .cd1
.cu:    bclr    #INP_UP,KeyState+3
        bra.s   .hw_joy
.cd1:   cmp.b   #$4D,d1
        beq.s   .cd
        cmp.b   #$21,d1
        bne.s   .cl1
.cd:    bclr    #INP_DOWN,KeyState+3
        bra.s   .hw_joy
.cl1:   cmp.b   #$4F,d1
        beq.s   .cl
        cmp.b   #$20,d1
        bne.s   .cr1
.cl:    bclr    #INP_LEFT,KeyState+3
        bra.s   .hw_joy
.cr1:   cmp.b   #$4E,d1
        beq.s   .cr
        cmp.b   #$22,d1
        bne.s   .cf1
.cr:    bclr    #INP_RIGHT,KeyState+3
        bra.s   .hw_joy
.cf1:   cmp.b   #$40,d1
        bne.s   .cf_f
        bclr    #INP_FIRE,KeyState+3
        bra.s   .hw_joy
.cf_f:  cmp.b   #$23,d1
        bne.s   .cf_p
        clr.l   FWasDown
        bra.s   .hw_joy
.cf_p:  cmp.b   #$19,d1
        bne.s   .cf_t
        clr.l   PWasDown
        bra.s   .hw_joy
.cf_t:  cmp.b   #$14,d1
        bne.s   .hw_joy
        clr.l   TWasDown

.hw_joy:
        or.l    KeyState(pc),d0

        ; --- 2) Hardware Joystick Port 2 ($DFF00C + $BFE001 bit 7) ---
        move.w  JOY1DAT,d1
        btst    #1,d1                   ; Right
        beq.s   .j_l
        bset    #INP_RIGHT,d0
.j_l:   btst    #9,d1                   ; Left
        beq.s   .j_d
        bset    #INP_LEFT,d0
.j_d:   move.w  d1,d2
        lsr.w   #1,d2
        eor.w   d1,d2
        btst    #0,d2                   ; Down = bit 1 ^ bit 0
        beq.s   .j_u
        bset    #INP_DOWN,d0
.j_u:   btst    #8,d2                   ; Up = bit 9 ^ bit 8
        beq.s   .j_f
        bset    #INP_UP,d0
.j_f:   btst    #7,CIAAPRA              ; Fire Port 2 Button 1 (active low)
        bne.s   .j_f2
        bset    #INP_FIRE,d0
.j_f2:  ; Enable pull-up for Port 2 Button 2 (Pin 9 / POTGOR bit 14, active low!)
        move.w  #$C000,POTGO
        move.w  POTGOR,d1
        btst    #14,d1
        bne.s   .j2_up
        tst.l   J2WasDown
        bne.s   .chk_sim
        move.l  #1,J2WasDown
        bset    #INP_FORCE,d0           ; Button 2 -> detach / recall Force Pod!
        bra.s   .chk_sim
.j2_up: clr.l   J2WasDown

        ; --- 3) Optional Joystick Simulator ---
.chk_sim:
        tst.l   SimActive(pc)
        beq.s   .done

        move.l  SimTick(pc),d1
        addq.l  #1,SimTick

        ; Horizontal figure-8: Right for ticks 0..59, Left for 80..139 (period 160)
        move.l  d1,d2
        moveq   #0,d3
        divu.l  #160,d3:d2              ; d3 = tick % 160
        cmp.l   #60,d3
        bge.s   .s_left
        bset    #INP_RIGHT,d0
        bra.s   .s_vert
.s_left:
        cmp.l   #80,d3
        blt.s   .s_vert
        cmp.l   #140,d3
        bge.s   .s_vert
        bset    #INP_LEFT,d0

.s_vert:
        ; Vertical oscillation: Down for 0..39, Up for 40..79 (period 80)
        move.l  d1,d2
        moveq   #0,d3
        divu.l  #80,d3:d2               ; d3 = tick % 80
        cmp.l   #40,d3
        bge.s   .s_up
        bset    #INP_DOWN,d0
        bra.s   .s_fire
.s_up:  bset    #INP_UP,d0

.s_fire:
        ; SIM R-Type II showcase: hold fire 54/64 frames to charge & unleash Wave/Diffusion Cannon!
        move.l  d1,d2
        and.l   #63,d2
        cmp.l   #54,d2
        bge.s   .s_force
        bset    #INP_FIRE,d0
.s_force:
        ; Toggle Force Pod detach/recall periodically (every 200 frames)
        move.l  d1,d2
        moveq   #0,d3
        divu.l  #400,d3:d2
        cmp.l   #180,d3
        beq.s   .s_ftog
        cmp.l   #380,d3
        bne.s   .done
.s_ftog:
        bset    #INP_FORCE,d0

.done:  movem.l (sp)+,d2-d3
        rts

SimActive:  dc.l 0
SimTick:    dc.l 0
KeyState:   dc.l 0
JWasDown:   dc.l 0
FWasDown:   dc.l 0
PWasDown:   dc.l 0
TWasDown:   dc.l 0
J2WasDown:  dc.l 0
