; ============================================================================
; finale2.s - Stage 2 End-Boss Hybrid Finale Sequence
;   Loads RAM:stage2_finale.raw (35 raw 1280x720x24 RGB888 frames):
;     Frames  0..7  : open_f00..f07  (mouth opens wide + tentacles shoot out!)
;     Frame   8     : swallow_f02    (ship grabbed, blue thrust & electric sparks)
;     Frame   9     : swallow_f03    (jaws snap shut + SFX_BURP!)
;     Frames 10..34 : throat_f00..f24 (25 pre-rendered throat-dive @ 12.5 FPS)
; ============================================================================

        xdef    _Finale2Load
        xdef    _Finale2Free
        xdef    _Finale2Reset
        xdef    _Finale2Trigger
        xdef    _Finale2UpdateAndDraw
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

FRAME_BYTES     equ 1280*720*3              ; 2,764,800 bytes
NUM_FRAMES      equ 35                      ; 8 open + 2 swallow + 25 throat-dive
TOTAL_BYTES     equ FRAME_BYTES*NUM_FRAMES  ; 96,768,000 bytes (~92.3 MiB)
SFX_BURP        equ 11

MOUTH_TX        equ 850                     ; fly real ship straight INTO open boss jaws!
MOUTH_TY        equ 305                     ; target Y in front of open boss jaws

        section code,code

_Finale2Load:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  a6,FinDosBase
        clr.l   FinRawMem
        clr.l   FinPtr
        clr.l   FinLoaded
        bsr     _Finale2Reset

        lea     fin_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq.s   .fl_fail

        move.l  4.w,a6
        move.l  #TOTAL_BYTES+64,d0
        move.l  #$10001,d1                  ; MEMF_PUBLIC | MEMF_CLEAR
        jsr     _LVOAllocVec(a6)
        move.l  d0,FinRawMem
        beq.s   .fl_close_fail
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,FinPtr

        move.l  FinDosBase(pc),a6
        move.l  d4,d1
        move.l  FinPtr(pc),d2
        move.l  #TOTAL_BYTES,d3
        jsr     _LVORead(a6)
        move.l  d0,d5
        move.l  d4,d1
        jsr     _LVOClose(a6)
        cmp.l   #TOTAL_BYTES,d5
        bne.s   .fl_free_fail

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
        move.l  FinRawMem(pc),d0
        beq.s   .ff_done
        clr.l   FinRawMem
        clr.l   FinPtr
        move.l  d0,a1
        move.l  4.w,a6
        jsr     _LVOFreeVec(a6)
.ff_done:
        movem.l (sp)+,d2-d7/a2-a6
        rts

_Finale2Reset:
        clr.l   Finale2Active
        clr.l   FinState
        clr.l   FinTick
        clr.l   FinThroatIdx
        rts

_Finale2Trigger:
        tst.l   Finale2Active(pc)
        bne.s   .ft_done
        move.l  #1,Finale2Active
        move.l  #1,FinState
        clr.l   FinTick
        clr.l   FinThroatIdx
        move.l  PlayerX,FinStartX
        move.l  PlayerY,FinStartY
.ft_done:
        rts

; ----------------------------------------------------------------------------
; _Finale2UpdateAndDraw -> d0 = 0 inactive, 1 rendered frame, 2 finished!
; ----------------------------------------------------------------------------
_Finale2UpdateAndDraw:
        movem.l d2-d7/a2-a3,-(sp)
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
        movem.l (sp)+,d2-d7/a2-a3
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
        beq     .st_snap
        cmp.l   #5,d0
        beq     .st_dive
        clr.l   FinState
        clr.l   Finale2Active
        moveq   #2,d0
        movem.l (sp)+,d2-d7/a2-a3
        rts

.st_open:
        ; State 1 (24 frames = 0.48s @ 3 VBLs/frame): Smooth mouth opening & warm throat glow!
        move.l  FinTick(pc),d0
        subq.l  #1,d0
        moveq   #0,d1
        divu.l  #3,d1:d0                    ; 0..7
        cmp.l   #7,d0
        ble.s   .so_ok
        moveq   #7,d0
.so_ok:
        bsr     blit_fin_frame
        bsr     draw_pull_ship
        cmp.l   #24,FinTick(pc)
        blt     .fu_active
        move.l  #2,FinState
        clr.l   FinTick
        move.l  PlayerX,FinStartX
        move.l  PlayerY,FinStartY
        bra     .fu_active

.st_pull:
        ; State 2 (75 frames = 1.5s): Real ship flies automatically into open boss mouth!
        moveq   #7,d0                       ; open_f07 backdrop
        bsr     blit_fin_frame

        ; Lerp PlayerX/PlayerY from (FinStartX,FinStartY) -> (MOUTH_TX,MOUTH_TY) over 75 frames
        move.l  FinTick(pc),d2
        cmp.l   #75,d2
        ble.s   .sp_t
        move.l  #75,d2
.sp_t:
        move.l  #MOUTH_TX,d0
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
        ; State 3 (8 frames = 0.16s): Smooth push-in into mouth (snap_f00 = frame 8)!
        moveq   #8,d0
        bsr     blit_fin_frame
        cmp.l   #8,FinTick(pc)
        blt     .fu_active
        move.l  #4,FinState
        clr.l   FinTick
        moveq   #SFX_BURP,d0                ; Monster BURP right as jaws swallow the ship!
        move.l  #255,d1
        bsr     _AudioPlaySFX
        bra.s   .fu_active

.st_snap:
        ; State 4 (12 frames = 0.24s): Blend straight into mouth POV (snap_f01 = frame 9)!
        moveq   #9,d0
        bsr     blit_fin_frame
        cmp.l   #12,FinTick(pc)
        blt.s   .fu_active
        move.l  #5,FinState
        clr.l   FinTick
        clr.l   FinThroatIdx
        bra.s   .fu_active

.st_dive:
        ; State 5 (50 frames @ 25 FPS = 2 VBLs/frame): Silky smooth 25-frame throat dive!
        move.l  FinThroatIdx(pc),d0
        add.l   #10,d0
        bsr     blit_fin_frame
        move.l  FinTick(pc),d0
        btst    #0,d0                       ; advance every 2 VBLs = silky 25 FPS!
        bne.s   .fu_active
        addq.l  #1,FinThroatIdx
        cmp.l   #25,FinThroatIdx(pc)
        blt.s   .fu_active
        move.l  #6,FinState

.fu_active:
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a3
        rts
.fu_inactive:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a3
        rts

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

; blit_fin_frame: d0 = frame index (0..34), streams 2,764,800 bytes via MOVE16
blit_fin_frame:
        mulu.l  #FRAME_BYTES,d0
        move.l  FinPtr(pc),a0
        add.l   d0,a0
        move.l  ScrBack,a1
        move.l  #(FRAME_BYTES/64)-1,d1      ; 43,200 x (4 x MOVE16) = 2,764,800 bytes!
.bf_lp:
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        dbra    d1,.bf_lp
        rts

        section code,code
fin_name:       dc.b "RAM:stage2_finale.raw",0
        even
FinDosBase:     dc.l 0
FinRawMem:      dc.l 0
FinPtr:         dc.l 0
FinLoaded:      dc.l 0
Finale2Active:  dc.l 0
FinState:       dc.l 0
FinTick:        dc.l 0
FinThroatIdx:   dc.l 0
FinStartX:      dc.l 200
FinStartY:      dc.l 340
