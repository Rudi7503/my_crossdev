; ============================================================================
; audio16.s - Apollo Arne 16-Channel Hardware DMA Audio Engine
;   Channels 0..14 : 15-channel round-robin SFX pool (16-bit OneShot Stereo)
;   Channel  15    : Dedicated endless-loop BGM stream (RAM:bgm.wav, FastRAM)
; ============================================================================

        xdef    _AudioInit
        xdef    _AudioLoadBGM
        xdef    _AudioStopAll
        xdef    _AudioPlaySFX

SFX_LASER       equ 0
SFX_WAVE        equ 1
SFX_EXPL        equ 2
SFX_HIT         equ 3
SFX_POWERUP     equ 4
SFX_WARN        equ 5
SFX_BIGEXPL     equ 6
SFX_BAT_LATCH   equ 7
SFX_SHIELD_HIT  equ 8
SFX_SHIELD_BRK  equ 9
SFX_CLEAR       equ 10

_LVOAllocVec    equ -684
_LVOFreeVec     equ -690
_LVOOpen        equ -30
_LVOClose       equ -36
_LVORead        equ -42
_LVOSeek        equ -66
MODE_OLDFILE    equ 1005
OFFSET_END      equ 1
OFFSET_BEGIN    equ -1

DMACON          equ $DFF096
DMACON2         equ $DFF296
ARNE_BASE       equ $DFF400
BGM_CH          equ 15
BGM_VOL         equ $8888               ; ~53% balanced under SFX

        section code,code

_AudioInit:
        clr.l   NextChan
        clr.l   BgmMem
        clr.l   BgmBytes
        move.w  #$000F,DMACON           ; stop AUD0..AUD3
        move.w  #$0FFF,DMACON2          ; stop AUD4..AUD15
        rts

; ----------------------------------------------------------------------------
; _AudioLoadBGM - Load RAM:bgm.wav (16-bit stereo PCM), byte-swap LE->BE,
;                 start endless hardware DMA loop on Arne channel AUD15!
;   a6 = DosBase
;   Returns d0 = 1 if started, 0 if RAM:bgm.wav missing/failed
; ----------------------------------------------------------------------------
_AudioLoadBGM:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  a6,DosSave
        lea     bgm_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4                   ; FH
        beq     .fail

        ; Determine file size via Seek(END) / Seek(BEGIN)
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_END,d3
        jsr     _LVOSeek(a6)
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_BEGIN,d3
        jsr     _LVOSeek(a6)
        move.l  d0,d5                   ; total file bytes
        cmp.l   #1024,d5
        blt     .close_fail

        ; Read 44-byte WAV header
        move.l  d4,d1
        lea     wav_hdr(pc),a0
        move.l  a0,d2
        moveq   #44,d3
        jsr     _LVORead(a6)
        cmp.l   #44,d0
        bne     .close_fail

        ; Read little-endian sample rate from offset 24 (44100->PER=80, 48000->PER=74)
        lea     wav_hdr+24(pc),a0
        moveq   #0,d6
        move.b  3(a0),d6
        lsl.l   #8,d6
        move.b  2(a0),d6
        lsl.l   #8,d6
        move.b  1(a0),d6
        lsl.l   #8,d6
        move.b  (a0),d6                 ; d6 = sample_rate (Hz)
        move.w  #80,d7                  ; default 44.1 kHz
        cmp.l   #47000,d6
        blt.s   .chk32
        move.w  #74,d7                  ; 48 kHz
        bra.s   .per_ok
.chk32: cmp.l   #34000,d6
        bgt.s   .per_ok
        move.w  #111,d7                 ; 32 kHz
.per_ok:
        move.w  d7,BgmPeriod

        ; Allocate FastRAM for PCM payload (file_size - 44, aligned to 64B)
        sub.l   #44,d5
        and.l   #~7,d5                  ; multiple of 8 bytes (Arne 64-bit chunks)
        move.l  d5,BgmBytes
        move.l  4.w,a6
        move.l  d5,d0
        add.l   #64,d0
        move.l  #$10001,d1              ; MEMF_PUBLIC | MEMF_CLEAR
        jsr     _LVOAllocVec(a6)
        move.l  d0,BgmMem
        beq.s   .close_fail
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,BgmPtr

        ; Restore DosBase and read full PCM directly into FastRAM
        move.l  DosSave(pc),a6
        move.l  d4,d1
        move.l  BgmPtr(pc),d2
        move.l  d5,d3
        jsr     _LVORead(a6)
        cmp.l   d5,d0
        blt.s   .close_fail

        move.l  d4,d1
        jsr     _LVOClose(a6)

        ; Byte-swap LE 16-bit WAV PCM -> BE 16-bit Arne PCM (rol.w #8,d0)
        move.l  BgmPtr(pc),a0
        move.l  BgmBytes(pc),d0
        lsr.l   #2,d0                   ; number of 32-bit pairs (2 samples)
        subq.l  #1,d0
.swap:  move.l  (a0),d1
        rol.w   #8,d1
        swap    d1
        rol.w   #8,d1
        swap    d1
        move.l  d1,(a0)+
        subq.l  #1,d0
        bge.s   .swap

        ; Start endless hardware DMA loop on Arne channel AUD15!
        move.w  #(1<<(BGM_CH-4)),DMACON2
        lea     ARNE_BASE+(BGM_CH*$10),a1
        move.l  BgmPtr(pc),(a1)         ; +0x00 PTR
        move.l  BgmBytes(pc),d0
        lsr.l   #3,d0                   ; 64-bit chunks
        subq.l  #1,d0
        move.l  d0,4(a1)                ; +0x04 LEN
        move.w  #BGM_VOL,8(a1)          ; +0x08 VOL (balanced stereo)
        move.w  #$0005,10(a1)           ; +0x0A CTRL: 16-bit LOOP Stereo!
        move.w  BgmPeriod(pc),12(a1)    ; +0x0C PER
        move.w  #($8000+(1<<(BGM_CH-4))),DMACON2

        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

.close_fail:
        move.l  DosSave(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
.fail:  moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

_AudioStopAll:
        move.w  #$000F,DMACON           ; stop AUD0..AUD3
        move.w  #$0FFF,DMACON2          ; stop AUD4..AUD15 (incl. BGM AUD15)
        move.l  BgmMem(pc),d0
        beq.s   .sdone
        move.l  d0,a1
        clr.l   BgmMem
        move.l  4.w,a6
        jsr     _LVOFreeVec(a6)
.sdone: rts

; ----------------------------------------------------------------------------
; _AudioPlaySFX - Play 16-bit Stereo OneShot SFX on Arne channels AUD0..AUD14
;   (AUD15 is reserved exclusively for endless-looping BGM!)
;   d0 = sfx_id (0..5), d1 = volume (0..255, mirrored L+R)
; ----------------------------------------------------------------------------
_AudioPlaySFX:
        movem.l d2-d4/a0-a1,-(sp)
        cmp.l   #10,d0
        bhi     .done

        ; Pick round-robin channel across AUD0..AUD14 (15 SFX channels!)
        move.l  NextChan(pc),d2
        move.l  d2,d3
        addq.l  #1,d3
        cmp.l   #15,d3
        blt.s   .nc_ok
        moveq   #0,d3
.nc_ok: move.l  d3,NextChan

        ; Stop previous DMA on this channel
        cmp.l   #4,d2
        blt.s   .stop_lo
        move.l  d2,d3
        subq.l  #4,d3
        moveq   #1,d4
        lsl.w   d3,d4
        move.w  d4,DMACON2
        bra.s   .lookup
.stop_lo:
        moveq   #1,d4
        lsl.w   d2,d4
        move.w  d4,DMACON

.lookup:
        lea     SfxTable(pc),a0
        lsl.l   #3,d0
        move.l  (a0,d0.l),d3            ; sample ptr
        move.l  4(a0,d0.l),d4           ; length in 64-bit chunks

        move.l  d2,d0
        lsl.l   #4,d0
        lea     ARNE_BASE,a1
        add.l   d0,a1

        move.l  d3,(a1)                 ; +0x00 PTR
        move.l  d4,4(a1)                ; +0x04 LEN
        and.w   #$00FF,d1
        move.w  d1,d3
        lsl.w   #8,d3
        or.w    d1,d3
        move.w  d3,8(a1)                ; +0x08 VOL
        move.w  #$0007,10(a1)           ; +0x0A CTRL: 16-bit OneShot Stereo
        move.w  #160,12(a1)             ; +0x0C PER: ~22.05 kHz

        cmp.l   #4,d2
        blt.s   .start_lo
        move.l  d2,d3
        subq.l  #4,d3
        moveq   #1,d4
        lsl.w   d3,d4
        or.w    #$8000,d4
        move.w  d4,DMACON2
        bra.s   .done
.start_lo:
        moveq   #1,d4
        lsl.w   d2,d4
        or.w    #$8000,d4
        move.w  d4,DMACON
.done:  movem.l (sp)+,d2-d4/a0-a1
        rts

NextChan:   dc.l 0
BgmMem:     dc.l 0
BgmPtr:     dc.l 0
BgmBytes:   dc.l 0
DosSave:    dc.l 0
BgmPeriod:  dc.w 80
wav_hdr:    ds.b 48
bgm_name:   dc.b "RAM:bgm.wav",0
        even

SfxTable:
        dc.l    SfxLaser, (SfxLaserEnd-SfxLaser)/8-1
        dc.l    SfxWave,  (SfxWaveEnd-SfxWave)/8-1
        dc.l    SfxExpl,  (SfxExplEnd-SfxExpl)/8-1
        dc.l    SfxHit,   (SfxHitEnd-SfxHit)/8-1
        dc.l    SfxPow,   (SfxPowEnd-SfxPow)/8-1
        dc.l    SfxWarn,    (SfxWarnEnd-SfxWarn)/8-1
        dc.l    SfxBigExpl, (SfxBigExplEnd-SfxBigExpl)/8-1
        dc.l    SfxBatLatch,(SfxBatLatchEnd-SfxBatLatch)/8-1
        dc.l    SfxShHit,   (SfxShHitEnd-SfxShHit)/8-1
        dc.l    SfxShBrk,   (SfxShBrkEnd-SfxShBrk)/8-1
        dc.l    SfxClear,   (SfxClearEnd-SfxClear)/8-1

        section data,data
        cnop    0,8
SfxBatLatch:incbin  "assets/sfx_bat_latch.raw"
SfxBatLatchEnd:
        cnop    0,8
SfxShHit:   incbin  "assets/sfx_shield_hit.raw"
SfxShHitEnd:
        cnop    0,8
SfxShBrk:   incbin  "assets/sfx_shield_break.raw"
SfxShBrkEnd:
        cnop    0,8
SfxClear:   incbin  "assets/sfx_clear.raw"
SfxClearEnd:
        cnop    0,8
SfxLaser:   incbin  "assets/sfx_laser.raw"
SfxLaserEnd:
        cnop    0,8
SfxWave:    incbin  "assets/sfx_wave.raw"
SfxWaveEnd:
        cnop    0,8
SfxExpl:    incbin  "assets/sfx_expl.raw"
SfxExplEnd:
        cnop    0,8
SfxHit:     incbin  "assets/sfx_hit.raw"
SfxHitEnd:
        cnop    0,8
SfxPow:     incbin  "assets/sfx_powerup.raw"
SfxPowEnd:
        cnop    0,8
SfxWarn:    incbin  "assets/sfx_warn.raw"
SfxWarnEnd:
        cnop    0,8
SfxBigExpl: incbin  "assets/sfx_big_expl.raw"
SfxBigExplEnd:
