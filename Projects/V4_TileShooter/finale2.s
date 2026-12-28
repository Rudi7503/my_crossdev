; ============================================================================
; finale2.s - Stage 2 End-Boss Finale Sequence
;   Loads RAM:stage2_finale.raw (28 raw 1280x720x24 RGB888 frames):
;     Frame  0     : swallow_f01 (mouth wide open, tentacles emerging)
;     Frame  1     : swallow_f02 (ship grabbed, blue thrust & electric sparks)
;     Frame  2     : swallow_f03 (jaws snap shut + SFX_BURP!)
;     Frames 3..27 : throat_f00..f24 (25 pre-rendered throat-dive @ 12.5 FPS)
; ============================================================================

        xdef    _Finale2Load
        xdef    _Finale2Free
        xdef    _Finale2Reset
        xdef    _Finale2Trigger
        xdef    _Finale2UpdateAndDraw
        xdef    Finale2Active

        xref    ScrBack
        xref    _AudioPlaySFX

_LVOAllocVec    equ -684
_LVOFreeVec     equ -690
_LVOOpen        equ -30
_LVOClose       equ -36
_LVORead        equ -42
MODE_OLDFILE    equ 1005

FRAME_BYTES     equ 1280*720*3          ; 2,764,800 bytes
NUM_FRAMES      equ 28                  ; 3 swallow + 25 throat-dive
TOTAL_BYTES     equ FRAME_BYTES*NUM_FRAMES ; 77,414,400 bytes (~73.8 MiB)
SFX_BURP        equ 11

        section code,code

; ----------------------------------------------------------------------------
; _Finale2Load - a6 = DosBase -> d0 = 1 OK, 0 Fail
; ----------------------------------------------------------------------------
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
        move.l  #$10001,d1              ; MEMF_PUBLIC | MEMF_CLEAR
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

; ----------------------------------------------------------------------------
; _Finale2Trigger - Start swallow -> burp -> 25-frame throat-dive finale!
; ----------------------------------------------------------------------------
_Finale2Trigger:
        tst.l   Finale2Active(pc)
        bne.s   .ft_done
        move.l  #1,Finale2Active
        move.l  #1,FinState
        clr.l   FinTick
        clr.l   FinThroatIdx
.ft_done:
        rts

; ----------------------------------------------------------------------------
; _Finale2UpdateAndDraw -> d0 = 0 inactive, 1 rendered frame, 2 finished!
;   Caller must call _DispBeginFrame before and _DispFlip when d0 == 1.
; ----------------------------------------------------------------------------
_Finale2UpdateAndDraw:
        movem.l d2-d7/a2-a3,-(sp)
        move.l  FinState(pc),d0
        beq     .fu_inactive

        ; If sequence file wasn't loaded, play burp & complete cleanly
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
        beq.s   .st_sw1
        cmp.l   #2,d0
        beq.s   .st_sw2
        cmp.l   #3,d0
        beq.s   .st_sw3
        cmp.l   #4,d0
        beq.s   .st_dive
        ; Finished!
        clr.l   FinState
        clr.l   Finale2Active
        moveq   #2,d0
        movem.l (sp)+,d2-d7/a2-a3
        rts

.st_sw1:
        ; Frame 0: mouth opens wide, tentacles shoot out (0.9s = 45 frames)
        moveq   #0,d0
        bsr     blit_fin_frame
        cmp.l   #45,FinTick(pc)
        blt.s   .fu_active
        move.l  #2,FinState
        clr.l   FinTick
        bra.s   .fu_active

.st_sw2:
        ; Frame 1: ship grabbed, full blue thrust & electric sparks (1.3s = 65 frames)
        moveq   #1,d0
        bsr     blit_fin_frame
        cmp.l   #65,FinTick(pc)
        blt.s   .fu_active
        move.l  #3,FinState
        clr.l   FinTick
        ; Trigger monster BURP SFX right as jaws snap shut!
        moveq   #SFX_BURP,d0
        move.l  #255,d1
        bsr     _AudioPlaySFX
        bra.s   .fu_active

.st_sw3:
        ; Frame 2: jaws snap shut (0.64s = 32 frames)
        moveq   #2,d0
        bsr     blit_fin_frame
        cmp.l   #32,FinTick(pc)
        blt.s   .fu_active
        move.l  #4,FinState
        clr.l   FinTick
        clr.l   FinThroatIdx
        bra.s   .fu_active

.st_dive:
        ; Frames 3..27: 25 throat-dive frames @ 12.5 FPS (4 VBLs/frame = 2.0s)
        move.l  FinThroatIdx(pc),d0
        addq.l  #3,d0
        bsr     blit_fin_frame
        move.l  FinTick(pc),d0
        and.l   #3,d0
        bne.s   .fu_active
        addq.l  #1,FinThroatIdx
        cmp.l   #25,FinThroatIdx(pc)
        blt.s   .fu_active
        move.l  #5,FinState
        bra.s   .fu_active

.fu_active:
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a3
        rts
.fu_inactive:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a3
        rts

; blit_fin_frame: d0 = frame index (0..27), streams 2,764,800 bytes via MOVE16
blit_fin_frame:
        mulu.l  #FRAME_BYTES,d0
        move.l  FinPtr(pc),a0
        add.l   d0,a0
        move.l  ScrBack,a1
        move.l  #(FRAME_BYTES/64)-1,d1  ; 43,200 x (4 x MOVE16) = 2,764,800 bytes!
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
