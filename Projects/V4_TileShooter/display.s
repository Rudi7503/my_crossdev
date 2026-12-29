; ============================================================================
; display.s - SAGA 1280x720x24 RGB888 ($0A04, 50Hz) Triple-Buffering & 2x2 BG
; ============================================================================

        xdef    _DispInit
        xdef    _DispFree
        xdef    _DispFreeBG2x
        xdef    _DispBeginFrame
        xdef    _DispFlip
        xdef    _DispWaitVBL
        xdef    _DispCopyBG24
        xdef    ScrBack
        xdef    Bg2xPtr
        xdef    DispEFreq

_LVOForbid          equ -132
_LVOPermit          equ -138
_LVOOpenLibrary     equ -552
_LVOCloseLibrary    equ -414
_LVOAllocVec        equ -684
_LVOFreeVec         equ -690
_LVOOpenDevice      equ -444
_LVOCloseDevice     equ -450
_LVOLoadView        equ -222
_LVOWaitTOF         equ -270
_LVORethinkDisplay  equ -390
_LVOReadEClock      equ -60
gb_ActiView         equ 34

GFXMODE             equ $DFF1F4
BPLHPT              equ $DFF1EC
BPLHMOD             equ $DFF1E6

SCR_W               equ 1280
SCR_H               equ 720
SCR_BPP             equ 3
SCR_PITCH           equ SCR_W*SCR_BPP           ; 3840 bytes
SCR_SIZE            equ SCR_PITCH*SCR_H+128     ; 2,764,928 bytes

BG_W                equ 2880                    ; 1600px ring + 1280px wrap (0 visible overwrite!)
BG_H                equ 960                     ; 960 px tall world!
BG_PITCH            equ BG_W*SCR_BPP            ; 8640 bytes
BG_SIZE             equ BG_PITCH*BG_H+128       ; 8,294,528 bytes

        section code,code

; ----------------------------------------------------------------------------
; _DispInit -> d0 = 1 OK, 0 Fail
; ----------------------------------------------------------------------------
_DispInit:
        movem.l d2-d7/a2-a6,-(sp)
        ori     #$800,sr                ; Apollo-bit: preserve E-regs across tasks

        move.l  4.w,a6
        lea     gfxname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,GfxBase
        beq     .fail

        lea     intname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,IntBase
        beq     .fail

        lea     timername(pc),a0
        moveq   #0,d0
        lea     TimerReq(pc),a1
        moveq   #0,d1
        jsr     _LVOOpenDevice(a6)
        tst.l   d0
        bne     .fail
        move.l  TimerReq+20(pc),TimerBase

        move.l  TimerBase(pc),a6
        lea     EcTmp(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  d0,DispEFreq

        ; Allocate 3 triple-buffers
        move.l  4.w,a6
        lea     BufMem(pc),a2
        lea     BufPtr(pc),a3
        moveq   #2,d7
.al:    move.l  #SCR_SIZE,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,(a2)+
        beq     .fail
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,(a3)+
        dbra    d7,.al

        ; Allocate 2x2 Background buffer (2560x1440x24bit)
        move.l  #BG_SIZE,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,Bg2xMem
        beq     .fail
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,Bg2xPtr

        ; Save ActiView and switch SAGA to 1280x720x24 ($0A04)
        move.l  GfxBase(pc),a6
        move.l  gb_ActiView(a6),OldView
        sub.l   a1,a1
        jsr     _LVOLoadView(a6)
        jsr     _LVOWaitTOF(a6)
        clr.l   CurBuf
        move.l  BufPtr(pc),ScrBack
        move.l  ScrBack(pc),BPLHPT
        move.w  #$0A04,GFXMODE
        move.w  #0,BPLHMOD
        move.w  #$0000,$DFF180          ; COLOR00 = black (never grey!)

        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

.fail:  bsr     _DispFree
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; _DispFree - Restore OS display and free buffers
; ----------------------------------------------------------------------------
_DispFree:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  GfxBase(pc),d0
        beq.s   .fmem
        move.l  OldView(pc),d1
        beq.s   .fmem
        move.l  d0,a6
        move.l  d1,a1
        jsr     _LVOLoadView(a6)
        jsr     _LVOWaitTOF(a6)
        move.l  IntBase(pc),d0
        beq.s   .fmem
        move.l  d0,a6
        jsr     _LVORethinkDisplay(a6)

.fmem:  move.l  4.w,a6
        move.l  Bg2xMem(pc),d0
        beq.s   .fb
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
        clr.l   Bg2xMem
.fb:    lea     BufMem(pc),a2
        moveq   #2,d7
.fl:    move.l  (a2),d0
        beq.s   .fn
        move.l  d0,a1
        clr.l   (a2)
        jsr     _LVOFreeVec(a6)
.fn:    addq.l  #4,a2
        dbra    d7,.fl

        move.l  TimerBase(pc),d0
        beq.s   .ci
        lea     TimerReq(pc),a1
        jsr     _LVOCloseDevice(a6)
        clr.l   TimerBase
.ci:    move.l  IntBase(pc),d0
        beq.s   .cg
        move.l  d0,a1
        jsr     _LVOCloseLibrary(a6)
        clr.l   IntBase
.cg:    move.l  GfxBase(pc),d0
        beq.s   .done
        move.l  d0,a1
        jsr     _LVOCloseLibrary(a6)
        clr.l   GfxBase
.done:  movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; _DispFreeBG2x - Release 8.29 MB ring-buffer when Variant 2 Parallax is active
; ----------------------------------------------------------------------------
_DispFreeBG2x:
        movem.l a6,-(sp)
        move.l  Bg2xMem(pc),d0
        beq.s   .fbx_done
        clr.l   Bg2xMem
        clr.l   Bg2xPtr
        move.l  4.w,a6
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.fbx_done:
        movem.l (sp)+,a6
        rts

; ----------------------------------------------------------------------------
; _DispBeginFrame - Select next backbuffer into ScrBack, enter Forbid
; ----------------------------------------------------------------------------
_DispBeginFrame:
        move.l  CurBuf(pc),d0
        lea     BufPtr(pc),a0
        move.l  (a0,d0.l*4),ScrBack
        move.l  4.w,a6
        jmp     _LVOForbid(a6)

; ----------------------------------------------------------------------------
; _DispFlip - Present ScrBack via BPLHPT, advance CurBuf, Permit
; ----------------------------------------------------------------------------
_DispFlip:
        move.l  ScrBack(pc),BPLHPT
        move.w  #$0A04,GFXMODE
        move.w  #0,BPLHMOD
        move.l  CurBuf(pc),d0
        addq.l  #1,d0
        cmp.l   #3,d0
        blt.s   .ok
        moveq   #0,d0
.ok:    move.l  d0,CurBuf
        move.l  4.w,a6
        jmp     _LVOPermit(a6)

; ----------------------------------------------------------------------------
; _DispWaitVBL - 50Hz frame pacing using EClock (20ms/frame, never hangs!)
; ----------------------------------------------------------------------------
_DispWaitVBL:
        movem.l d2-d3/a6,-(sp)
        move.l  DispEFreq(pc),d2
        moveq   #0,d3
        divu.l  #50,d3:d2               ; d2 = ticks per 50Hz frame (~14187)
        move.l  LastFrameEC(pc),d3
        bne.s   .wait
        move.l  TimerBase(pc),a6
        lea     EcTmp(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcTmp+4(pc),LastFrameEC
        bra.s   .done
.wait:  move.l  TimerBase(pc),a6
        lea     EcTmp(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  EcTmp+4(pc),d0
        sub.l   d3,d0
        cmp.l   d2,d0
        blo.s   .wait
        add.l   d2,d3
        move.l  d3,LastFrameEC
.done:  movem.l (sp)+,d2-d3/a6
        rts

; ----------------------------------------------------------------------------
; _DispCopyBG24 - Copy 1280x720 window from 2880x960 ring BG at (d0=cam_x, d1=cam_y)
;   cam_x wrapped to 0..1599, cam_y wrapped to 0..240
;   Uses MOVE16 (240 x 16B = 3840B/row -> 0 tail bytes needed!)
; ----------------------------------------------------------------------------
_DispCopyBG24:
        movem.l d2-d5/a0-a1,-(sp)
        ; Offset = cam_y * BG_PITCH + cam_x * 3
        mulu.l  #BG_PITCH,d1
        mulu.l  #3,d0
        add.l   d1,d0
        move.l  Bg2xPtr(pc),a0
        add.l   d0,a0
        move.l  ScrBack(pc),a1

        ; 3840 bytes = 240 * 16B -> 60 x (4x MOVE16) per row
        move.l  #BG_PITCH-SCR_PITCH,d4  ; 3840 bytes stride delta
        move.l  #SCR_H-1,d5
.row:   moveq   #59,d0
.m16:   move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        dbra    d0,.m16
        add.l   d4,a0
        dbra    d5,.row

        movem.l (sp)+,d2-d5/a0-a1
        rts

gfxname:    dc.b "graphics.library",0
intname:    dc.b "intuition.library",0
timername:  dc.b "timer.device",0
        even
        cnop    0,8
GfxBase:    dc.l 0
IntBase:    dc.l 0
TimerBase:  dc.l 0
OldView:    dc.l 0
DispEFreq:  dc.l 0
BufMem:     dc.l 0,0,0
BufPtr:     dc.l 0,0,0
CurBuf:     dc.l 0
ScrBack:    dc.l 0
Bg2xMem:    dc.l 0
Bg2xPtr:    dc.l 0
EcTmp:      dc.l 0,0
LastFrameEC:dc.l 0
TimerReq:   ds.b 48
