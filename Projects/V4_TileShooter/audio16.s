; ============================================================================
; audio16.s - Apollo Arne 16-Channel Hardware DMA Audio Engine
;   Channels 0..14 : 15-channel round-robin SFX pool (16-bit OneShot Stereo)
;   Channel  15    : Dedicated endless-loop BGM stream (RAM:bgm.mp3 decoded
;                    via mpega.library on load, fallback RAM:bgm.wav)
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
SFX_BURP        equ 11
SFX_LETSFIGHT   equ 12

_LVOOpenLibrary  equ -552
_LVOCloseLibrary equ -414
_LVOAllocVec    equ -684
_LVOFreeVec     equ -690
_LVOOpen        equ -30
_LVOClose       equ -36
_LVORead        equ -42
_LVOSeek        equ -66
MODE_OLDFILE    equ 1005
OFFSET_END      equ 1
OFFSET_BEGIN    equ -1

_LVOMPEGA_open         equ -30
_LVOMPEGA_close        equ -36
_LVOMPEGA_decode_frame equ -42
MPEGA_PCM_SIZE         equ 1152
ARNE_CLOCK             equ 3546895      ; PAL/V4 Arne clock for PER = clock / Hz

DMACON          equ $DFF096
DMACON2         equ $DFF296
ARNE_BASE       equ $DFF400
BGM_CH          equ 15
BGM_VOL         equ $8888               ; ~53% balanced under SFX

        section code,code
        ; keep SfxTable in code section (referenced PC-relatively)

_AudioInit:
        clr.l   NextChan
        clr.l   BgmMem
        clr.l   BgmBytes
        move.w  #$000F,DMACON           ; stop AUD0..AUD3
        move.w  #$0FFF,DMACON2          ; stop AUD4..AUD15
        rts

; ----------------------------------------------------------------------------
; _AudioLoadBGM - Prefer RAM:bgm.mp3 via mpega.library -> Arne AUD15 loop!
;                 Fallback to RAM:bgm.wav (16-bit stereo PCM, LE->BE swap).
;   a6 = DosBase
;   Returns d0 = 1 if started, 0 if missing/failed
; ----------------------------------------------------------------------------
_AudioLoadBGM:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  a6,DosSave
        bsr     load_bgm_mp3
        tst.l   d0
        bne.s   .bgm_started
        move.l  DosSave(pc),a6
        bra     load_bgm_wav
.bgm_started:
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; load_bgm_mp3 - Open mpega.library v2, decode RAM:bgm.mp3 into FastRAM as
;                interleaved BE 16-bit stereo PCM, start AUD15 DMA loop!
;   Returns d0 = 1 OK, 0 Fail (caller falls back to RAM:bgm.wav)
; ----------------------------------------------------------------------------
load_bgm_mp3:
        movem.l d2-d7/a2-a6,-(sp)
        clr.l   MpegaBase
        clr.l   MpegaStream
        clr.l   BgmMem

        ; Open mpega.library (version >= 2)
        move.l  4.w,a6
        lea     mpega_lib_name(pc),a1
        moveq   #2,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,MpegaBase
        beq     .mp3_fail

        ; Open RAM:bgm.mp3 using default DOS access (bs_access = NULL)
        move.l  MpegaBase(pc),a6
        lea     mp3_name(pc),a0
        lea     MpegaCtrl(pc),a1
        jsr     _LVOMPEGA_open(a6)
        move.l  d0,MpegaStream
        beq     .mp3_close_lib

        ; Read stream info (2-byte aligned Amiga struct offsets!)
        move.l  d0,a0
        moveq   #0,d5
        move.w  24(a0),d5               ; dec_channels (1 or 2)
        move.l  d5,MpegaDecCh
        move.l  28(a0),d6               ; dec_frequency (Hz)
        cmp.l   #8000,d6
        bge.s   .freq_ok
        move.l  #48000,d6
.freq_ok:
        move.l  d6,MpegaDecFreq

        ; Compute buffer bytes = (ms_duration/1000 + 2) * dec_frequency * 4
        move.l  14(a0),d4               ; ms_duration
        cmp.l   #1000,d4
        bgt.s   .dur_ok
        move.l  #190000,d4              ; safe default (~3:10) if header missing
.dur_ok:
        moveq   #0,d3
        divu.l  #1000,d3:d4             ; d4 = seconds
        addq.l  #2,d4                   ; +2s padding
        mulu.l  d6,d4                   ; stereo frames
        lsl.l   #2,d4                   ; * 4 bytes (16-bit L + 16-bit R)
        and.l   #~7,d4                  ; multiple of 8 bytes
        move.l  d4,MpegaMaxBytes

        ; Allocate FastRAM for decoded interleaved PCM
        move.l  4.w,a6
        move.l  d4,d0
        add.l   #64,d0
        move.l  #$10001,d1              ; MEMF_PUBLIC | MEMF_CLEAR
        jsr     _LVOAllocVec(a6)
        move.l  d0,BgmMem
        beq     .mp3_close_stream
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,BgmPtr
        move.l  d0,a4                   ; a4 = current write pointer

        ; Decode loop: MPEGA_decode_frame(mpds, pcm_ptrs)
        clr.l   MpegaOutBytes
        clr.l   MpegaErrStreak
.mp3_dec_lp:
        move.l  MpegaBase(pc),a6
        move.l  MpegaStream(pc),a0
        lea     PcmPtrs(pc),a1
        jsr     _LVOMPEGA_decode_frame(a6)
        tst.l   d0
        bgt.s   .mp3_got_pcm
        beq.s   .mp3_dec_lp             ; 0 samples = skip empty frame
        cmp.l   #-1,d0                  ; MPEGA_ERR_EOF
        beq.s   .mp3_dec_done
        addq.l  #1,MpegaErrStreak
        cmp.l   #32,MpegaErrStreak
        bge.s   .mp3_dec_done
        bra.s   .mp3_dec_lp

.mp3_got_pcm:
        clr.l   MpegaErrStreak
        ; Guard against buffer overflow
        move.l  d0,d1
        lsl.l   #2,d1                   ; bytes = samples * 4
        move.l  MpegaOutBytes(pc),d2
        add.l   d1,d2
        cmp.l   MpegaMaxBytes(pc),d2
        bgt.s   .mp3_dec_done
        move.l  d2,MpegaOutBytes

        ; Interleave native BE 16-bit PCM into Arne buffer (L0, R0, L1, R1...)
        lea     PcmBufL,a2
        lea     PcmBufR,a3
        cmp.l   #1,MpegaDecCh
        bne.s   .mp3_ilv_lp
        move.l  a2,a3                   ; mono -> duplicate L into R
.mp3_ilv_lp:
        move.w  (a2)+,(a4)+
        move.w  (a3)+,(a4)+
        subq.l  #1,d0
        bgt.s   .mp3_ilv_lp
        bra.s   .mp3_dec_lp

.mp3_dec_done:
        ; Close stream & mpega.library (no longer needed during gameplay!)
        move.l  MpegaBase(pc),a6
        move.l  MpegaStream(pc),a0
        jsr     _LVOMPEGA_close(a6)
        clr.l   MpegaStream
        move.l  4.w,a6
        move.l  MpegaBase(pc),a1
        jsr     _LVOCloseLibrary(a6)
        clr.l   MpegaBase

        move.l  MpegaOutBytes(pc),d0
        and.l   #~7,d0                  ; multiple of 8 bytes (Arne 64-bit chunks)
        beq.s   .mp3_free_fail
        move.l  d0,BgmBytes

        ; Compute Arne period: PER = ARNE_CLOCK / dec_frequency
        move.l  #ARNE_CLOCK,d1
        moveq   #0,d2
        divu.l  MpegaDecFreq(pc),d2:d1
        move.w  d1,BgmPeriod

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

.mp3_free_fail:
        move.l  BgmMem(pc),d0
        beq.s   .mp3_fail
        clr.l   BgmMem
        move.l  d0,a1
        move.l  4.w,a6
        jsr     _LVOFreeVec(a6)
        bra.s   .mp3_fail

.mp3_close_stream:
        move.l  MpegaBase(pc),a6
        move.l  MpegaStream(pc),a0
        jsr     _LVOMPEGA_close(a6)
        clr.l   MpegaStream
.mp3_close_lib:
        move.l  4.w,a6
        move.l  MpegaBase(pc),a1
        jsr     _LVOCloseLibrary(a6)
        clr.l   MpegaBase
.mp3_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

load_bgm_wav:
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
        cmp.l   #12,d0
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
mp3_name:   dc.b "RAM:bgm.mp3",0
mpega_lib_name: dc.b "mpega.library",0
        even
MpegaBase:      dc.l 0
MpegaStream:    dc.l 0
MpegaDecCh:     dc.l 2
MpegaDecFreq:   dc.l 48000
MpegaMaxBytes:  dc.l 0
MpegaOutBytes:  dc.l 0
MpegaErrStreak: dc.l 0
; MPEGA_CTRL (46 bytes, 2-byte aligned classic m68k struct layout)
MpegaCtrl:
        dc.l    0                       ; +0  bs_access (NULL = DOS file)
        dc.w    0                       ; +4  layer_1_2.force_mono
        dc.w    1,2                     ; +6  layer_1_2.mono (freq_div=1, HIGH)
        dc.l    48000                   ; +10 layer_1_2.mono.freq_max
        dc.w    1,2                     ; +14 layer_1_2.stereo (freq_div=1, HIGH)
        dc.l    48000                   ; +18 layer_1_2.stereo.freq_max
        dc.w    0                       ; +22 layer_3.force_mono
        dc.w    1,2                     ; +24 layer_3.mono (freq_div=1, HIGH)
        dc.l    48000                   ; +28 layer_3.mono.freq_max
        dc.w    1,2                     ; +32 layer_3.stereo (freq_div=1, HIGH)
        dc.l    48000                   ; +36 layer_3.stereo.freq_max
        dc.w    0                       ; +40 check_mpeg
        dc.l    32768                   ; +42 stream_buffer_size
        even
PcmPtrs:
        dc.l    PcmBufL
        dc.l    PcmBufR
        section bss,bss
        cnop    0,8
PcmBufL: ds.w   MPEGA_PCM_SIZE
PcmBufR: ds.w   MPEGA_PCM_SIZE
        section code,code
        ; keep SfxTable in code section (referenced PC-relatively)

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
        dc.l    SfxClear,     (SfxClearEnd-SfxClear)/8-1
        dc.l    SfxBurp,      (SfxBurpEnd-SfxBurp)/8-1
        dc.l    SfxLetsFight, (SfxLetsFightEnd-SfxLetsFight)/8-1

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
        cnop    0,8
SfxBurp:    incbin  "assets/sfx_burp.raw"
SfxBurpEnd:
        cnop    0,8
SfxLetsFight:incbin "assets/sfx_letsfight.raw"
SfxLetsFightEnd:
