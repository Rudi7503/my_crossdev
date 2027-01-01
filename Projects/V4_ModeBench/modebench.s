; ============================================================================
; modebench.s - A6000 Core 12900 PRM Instruction Check & 4K SAGA Mode Benchmark
; Tests:
;   1. PRM/ODS instructions: Apollo-bit (ori #$800,sr), STOREM3, MOVE16.count, MOVE16.wm.count
;   2. 4K (3840x2160) scrolling copy into SAGA GFXMODE (640x480, 1280x720, 1920x1080)
;      across 8/16/24/32-bit comparing MOVE16 vs AMMX 2x load/store (BLT-045)
; ============================================================================

_LVOForbid          equ -132
_LVOPermit          equ -138
_LVOOpenLibrary     equ -552
_LVOCloseLibrary    equ -414
_LVOAllocVec        equ -684
_LVOFreeVec         equ -690
_LVOOpenDevice      equ -444
_LVOCloseDevice     equ -450
_LVOCacheClearE     equ -642

_LVOOutput          equ -60
_LVOOpen            equ -30
_LVOClose           equ -36
_LVOWrite           equ -48
MODE_NEWFILE        equ 1006

_LVOLoadView        equ -222
_LVOWaitTOF         equ -270
_LVORethinkDisplay  equ -390

_LVOReadEClock      equ -60

gb_ActiView         equ 34

GFXMODE             equ $DFF1F4
BPLHPT              equ $DFF1EC
BPLHMOD             equ $DFF1E6

SRC4K_W             equ 3840
SRC4K_H             equ 2160
SRC4K_SIZE          equ SRC4K_W*SRC4K_H*4+128
SCR_BUF_SIZE        equ 1920*1080*4+128
NUM_FRAMES          equ 30

        section code,code
start:
        movem.l d2-d7/a2-a6,-(sp)

        move.l  4.w,a6
        lea     dosname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,dosbase
        beq     .exit

        lea     gfxname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,gfxbase
        beq     .close_dos

        lea     intname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,intbase
        beq     .close_gfx

        move.l  dosbase(pc),a6
        jsr     _LVOOutput(a6)
        move.l  d0,stdout

        lea     logname(pc),a0
        move.l  a0,d1
        move.l  #MODE_NEWFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,logfh

        ; Open timer.device for EClock
        move.l  4.w,a6
        lea     timername(pc),a0
        moveq   #0,d0
        lea     timerreq(pc),a1
        moveq   #0,d1
        jsr     _LVOOpenDevice(a6)
        tst.l   d0
        bne     .close_log
        move.l  timerreq+20(pc),timerbase

        move.l  timerbase(pc),a6
        lea     ec_now(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  d0,efreq

        ; --- Phase 1: PRM / ODS Instruction Check ---
        lea     msg_hdr(pc),a0
        bsr     log_str
        bsr     test_prm_instructions

        ; --- Phase 2: Allocate 4K source + 3x 1080p screen buffers ---
        move.l  4.w,a6
        move.l  #SRC4K_SIZE,d0
        move.l  #$10001,d1              ; MEMF_PUBLIC | MEMF_CLEAR
        jsr     _LVOAllocVec(a6)
        move.l  d0,mem_4k
        beq     .oom
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,ptr_4k

        lea     mem_bufs(pc),a2
        lea     ptr_bufs(pc),a3
        moveq   #2,d7
.al:    move.l  #SCR_BUF_SIZE,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,(a2)+
        beq     .oom
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,(a3)+
        dbra    d7,.al

        bsr     fill_4k_pattern

        ; Flush D-cache before DMA
        move.l  4.w,a6
        move.l  ptr_4k(pc),a0
        move.l  #SRC4K_W*SRC4K_H*4,d0
        moveq   #8,d1                   ; CACRF_ClearD
        jsr     _LVOCacheClearE(a6)

        ; Save old view and take SAGA display
        move.l  gfxbase(pc),a6
        move.l  gb_ActiView(a6),old_view
        sub.l   a1,a1
        jsr     _LVOLoadView(a6)
        jsr     _LVOWaitTOF(a6)
        jsr     _LVOWaitTOF(a6)

        ; Run all 12 modes
        lea     mode_table(pc),a4
.mloop:
        move.l  (a4),d0
        beq     .mdone
        bsr     bench_one_mode
        add.l   #20,a4                  ; 5 longs per entry
        bra.s   .mloop

.mdone:
        ; Restore OS display
        move.l  gfxbase(pc),a6
        move.l  old_view(pc),a1
        jsr     _LVOLoadView(a6)
        jsr     _LVOWaitTOF(a6)
        move.l  intbase(pc),a6
        jsr     _LVORethinkDisplay(a6)
        bra.s   .free_mem

.oom:
        lea     msg_oom(pc),a0
        bsr     log_str

.free_mem:
        move.l  4.w,a6
        lea     mem_bufs(pc),a2
        moveq   #2,d7
.fr:    move.l  (a2)+,d0
        beq.s   .frn
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.frn:   dbra    d7,.fr
        move.l  mem_4k(pc),d0
        beq.s   .close_timer
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)

.close_timer:
        move.l  4.w,a6
        lea     timerreq(pc),a1
        jsr     _LVOCloseDevice(a6)

.close_log:
        move.l  logfh(pc),d1
        beq.s   .close_int
        move.l  dosbase(pc),a6
        jsr     _LVOClose(a6)
.close_int:
        move.l  4.w,a6
        move.l  intbase(pc),a1
        jsr     _LVOCloseLibrary(a6)
.close_gfx:
        move.l  4.w,a6
        move.l  gfxbase(pc),a1
        jsr     _LVOCloseLibrary(a6)
.close_dos:
        move.l  4.w,a6
        move.l  dosbase(pc),a1
        jsr     _LVOCloseLibrary(a6)
.exit:
        movem.l (sp)+,d2-d7/a2-a6
        moveq   #0,d0
        rts

; ============================================================================
; Phase 1: PRM / ODS Instruction Checks (Apollo-bit, STOREM3, MOVE16.count)
; ============================================================================
test_prm_instructions:
        movem.l d2-d7/a2-a6,-(sp)

        ; 1) Apollo bit (ori #$800,sr)
        ori     #$800,sr
        lea     msg_apbit(pc),a0
        bsr     log_str

        ; 2) STOREM3 Mode 2 ($F81F 16-bit colorkey):
        ; src = $F81F, $1234, $F81F, $ABCD ; dst = $1111, $2222, $3333, $4444
        ; expected dst = $1111, $1234, $3333, $ABCD
        lea     sm3_src(pc),a0
        lea     sm3_dst(pc),a1
        move.w  #$1111,(a1)
        move.w  #$2222,2(a1)
        move.w  #$3333,4(a1)
        move.w  #$4444,6(a1)
        load    (a0),e2
        moveq   #2,d2
        storem3 e2,d2,(a1)
        cmp.w   #$1111,(a1)
        bne.s   .sm3_fail
        cmp.w   #$1234,2(a1)
        bne.s   .sm3_fail
        cmp.w   #$3333,4(a1)
        bne.s   .sm3_fail
        cmp.w   #$ABCD,6(a1)
        bne.s   .sm3_fail
        lea     msg_sm3_ok(pc),a0
        bsr     log_str
        bra.s   .chk_m16c
.sm3_fail:
        lea     msg_sm3_fail(pc),a0
        bsr     log_str

.chk_m16c:
        ; 3) MOVE16.count d1,(a0),(a1) ($04d0,$1411) - copy 13 bytes
        lea     m16c_src(pc),a0
        lea     m16c_dst(pc),a1
        moveq   #15,d0
.clr16: move.b  #$AA,(a1,d0.w)
        dbra    d0,.clr16
        moveq   #13,d1
        dc.w    $04d0,$1411             ; MOVE16.count d1,(a0),(a1)
        lea     m16c_src(pc),a0
        lea     m16c_dst(pc),a1
        moveq   #12,d0
.cm16:  cmpm.b  (a0)+,(a1)+
        bne.s   .m16c_fail
        dbra    d0,.cm16
        cmp.b   #$AA,(a1)
        bne.s   .m16c_fail
        lea     msg_m16c_ok(pc),a0
        bsr     log_str
        bra.s   .chk_m16w
.m16c_fail:
        lea     msg_m16c_fail(pc),a0
        bsr     log_str

.chk_m16w:
        ; 4) MOVE16.wm.count d1,(a0),(a1) ($0cd0,$1411) - copy 8 bytes with $F81F mask
        lea     sm3_src(pc),a0
        lea     m16c_dst(pc),a1
        move.w  #$1111,(a1)
        move.w  #$2222,2(a1)
        move.w  #$3333,4(a1)
        move.w  #$4444,6(a1)
        moveq   #8,d1
        dc.w    $0cd0,$1411             ; MOVE16.wm.count d1,(a0),(a1)
        cmp.w   #$1111,(a1)
        bne.s   .m16w_fail
        cmp.w   #$1234,2(a1)
        bne.s   .m16w_fail
        cmp.w   #$3333,4(a1)
        bne.s   .m16w_fail
        cmp.w   #$ABCD,6(a1)
        bne.s   .m16w_fail
        lea     msg_m16w_ok(pc),a0
        bsr     log_str
        bra.s   .prm_done
.m16w_fail:
        lea     msg_m16w_fail(pc),a0
        bsr     log_str

.prm_done:
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ============================================================================
; Fill 4K buffer with fast procedural pattern (avoiding $F81F)
; ============================================================================
fill_4k_pattern:
        movem.l d2-d5/a2,-(sp)
        move.l  ptr_4k(pc),a2
        move.l  #SRC4K_W*SRC4K_H-1,d2
        moveq   #0,d3
.fl:    add.l   #$01020304,d3
        move.l  d3,d4
        and.l   #$EFEFEFEF,d4           ; keep distinct from $F81F
        move.l  d4,(a2)+
        dbra.l  d2,.fl
        movem.l (sp)+,d2-d5/a2
        rts

; ============================================================================
; Bench one mode entry:
;   0(a4) = gfxmode (.l, low 16 used)
;   4(a4) = width (.l)
;   8(a4) = height (.l)
;  12(a4) = bpp (.l: 1,2,3,4)
;  16(a4) = name ptr (.l)
; ============================================================================
bench_one_mode:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  0(a4),d0
        move.w  d0,GFXMODE
        move.w  #0,BPLHMOD

        move.l  8(a4),d3                ; height
        move.l  4(a4),d2                ; width
        move.l  12(a4),d4               ; bpp
        mulu.l  d4,d2                   ; row_bytes = width * bpp
        move.l  d2,cur_rowbytes
        move.l  #SRC4K_W,d5
        mulu.l  d4,d5
        move.l  d5,cur_srcstride        ; src_stride = 3840 * bpp

        ; --- Run Method A: MOVE16 + MOVE16.count ---
        move.l  4.w,a6
        jsr     _LVOForbid(a6)
        bsr     read_ec_start
        bsr     run_frames_m16
        bsr     read_ec_end
        move.l  d0,t_m16
        move.l  4.w,a6
        jsr     _LVOPermit(a6)

        ; --- Run Method B: AMMX 2x load/store (BLT-045) ---
        move.l  4.w,a6
        jsr     _LVOForbid(a6)
        bsr     read_ec_start
        bsr     run_frames_ammx
        bsr     read_ec_end
        move.l  d0,t_ammx
        move.l  4.w,a6
        jsr     _LVOPermit(a6)

        ; Log result line:
        ; MODE;<name>;EFREQ=<efreq>;M16_TICKS=<t_m16>;AMMX_TICKS=<t_ammx>;BYTES=<rowbytes*h*30>
        lea     msg_mode(pc),a0
        bsr     log_str
        move.l  16(a4),a0
        bsr     log_str
        lea     msg_ef(pc),a0
        bsr     log_str
        move.l  efreq(pc),d0
        bsr     log_dec
        lea     msg_m16(pc),a0
        bsr     log_str
        move.l  t_m16(pc),d0
        bsr     log_dec
        lea     msg_ammx(pc),a0
        bsr     log_str
        move.l  t_ammx(pc),d0
        bsr     log_dec
        lea     msg_bytes(pc),a0
        bsr     log_str
        move.l  cur_rowbytes(pc),d0
        mulu.l  8(a4),d0
        mulu.l  #NUM_FRAMES,d0
        bsr     log_dec
        lea     msg_nl(pc),a0
        bsr     log_str

        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; run_frames_m16: 30 frames scrolling copy using MOVE16 + MOVE16.count
; ----------------------------------------------------------------------------
run_frames_m16:
        moveq   #0,d7                   ; frame = 0..NUM_FRAMES-1
        moveq   #0,d6                   ; buf_idx = 0..2
.floop:
        lea     ptr_bufs(pc),a2
        move.l  (a2,d6.l*4),a1          ; dst = ptr_bufs[buf_idx]
        move.l  a1,cur_dst

        ; Unaligned scrolling offset: cam_x = frame * 3 pixels, cam_y = frame * 2
        move.l  d7,d0
        mulu.l  #3,d0
        mulu.l  12(a4),d0               ; x_off_bytes
        move.l  d7,d1
        add.l   d1,d1
        mulu.l  cur_srcstride(pc),d1    ; y_off_bytes
        add.l   d1,d0
        move.l  ptr_4k(pc),a0
        add.l   d0,a0                   ; src

        move.l  cur_rowbytes(pc),d2
        move.l  d2,d3
        lsr.l   #4,d3                   ; blocks of 16 bytes
        subq.l  #1,d3
        move.l  d2,d1
        and.l   #15,d1                  ; tail bytes 0..15
        move.l  cur_srcstride(pc),d4
        sub.l   d2,d4                   ; src_mod = src_stride - row_bytes
        move.l  8(a4),d5
        subq.l  #1,d5                   ; y_cnt = height - 1

.row:   move.l  d3,d0
        bmi.s   .tail
.m16:   move16  (a0)+,(a1)+
        dbra.l  d0,.m16
.tail:  tst.l   d1
        beq.s   .next
        dc.w    $04d0,$1411             ; MOVE16.count d1,(a0),(a1)
        add.l   d1,a0
        add.l   d1,a1
.next:  add.l   d4,a0
        dbra.l  d5,.row

        move.l  cur_dst(pc),BPLHPT
        addq.l  #1,d6
        cmp.l   #3,d6
        blt.s   .nb
        moveq   #0,d6
.nb:    addq.l  #1,d7
        cmp.l   #NUM_FRAMES,d7
        blt     .floop
        rts

; ----------------------------------------------------------------------------
; run_frames_ammx: 30 frames scrolling copy using BLT-045 (2x load/store)
; ----------------------------------------------------------------------------
run_frames_ammx:
        moveq   #0,d7
        moveq   #0,d6
.floop:
        lea     ptr_bufs(pc),a2
        move.l  (a2,d6.l*4),a1
        move.l  a1,cur_dst

        move.l  d7,d0
        mulu.l  #3,d0
        mulu.l  12(a4),d0
        move.l  d7,d1
        add.l   d1,d1
        mulu.l  cur_srcstride(pc),d1
        add.l   d1,d0
        move.l  ptr_4k(pc),a0
        add.l   d0,a0

        move.l  cur_rowbytes(pc),d2
        move.l  d2,d3
        lsr.l   #4,d3                   ; 16-byte chunks (2x load + 2x store)
        subq.l  #1,d3
        move.l  d2,d1
        and.l   #15,d1                  ; tail bytes 0..15
        move.l  cur_srcstride(pc),d4
        sub.l   d2,d4
        move.l  8(a4),d5
        subq.l  #1,d5

.row:   move.l  d3,d0
        bmi.s   .tail
.q2:    load    (a0)+,e2
        load    (a0)+,e3
        store   e2,(a1)+
        store   e3,(a1)+
        dbra.l  d0,.q2
.tail:  tst.l   d1
        beq.s   .next
        dc.w    $04d0,$1411             ; MOVE16.count d1,(a0),(a1)
        add.l   d1,a0
        add.l   d1,a1
.next:  add.l   d4,a0
        dbra.l  d5,.row

        move.l  cur_dst(pc),BPLHPT
        addq.l  #1,d6
        cmp.l   #3,d6
        blt.s   .nb
        moveq   #0,d6
.nb:    addq.l  #1,d7
        cmp.l   #NUM_FRAMES,d7
        blt     .floop
        rts

; ============================================================================
; EClock & Logging Helpers
; ============================================================================
read_ec_start:
        move.l  timerbase(pc),a6
        lea     ec_now(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  ec_now+4(pc),ec_start
        rts

read_ec_end:
        move.l  timerbase(pc),a6
        lea     ec_now(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  ec_now+4(pc),d0
        sub.l   ec_start(pc),d0
        rts

log_str:
        movem.l d2-d3/a2/a6,-(sp)
        move.l  a0,d2
        moveq   #0,d3
.ln:    tst.b   (a0)+
        beq.s   .wr
        addq.l  #1,d3
        bra.s   .ln
.wr:    tst.l   d3
        beq.s   .ret
        move.l  dosbase(pc),a6
        move.l  stdout(pc),d1
        beq.s   .n1
        jsr     _LVOWrite(a6)
.n1:    move.l  logfh(pc),d1
        beq.s   .ret
        jsr     _LVOWrite(a6)
.ret:   movem.l (sp)+,d2-d3/a2/a6
        rts

log_dec:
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
.dp:    bsr     log_str
        movem.l (sp)+,d2-d3/a0-a1
        rts

; ============================================================================
; Data
; ============================================================================
dosname:    dc.b "dos.library",0
gfxname:    dc.b "graphics.library",0
intname:    dc.b "intuition.library",0
timername:  dc.b "timer.device",0
logname:    dc.b "RAM:modebench.log",0

msg_hdr:      dc.b "=== A6000 Core 12900 PRM & 4K ModeBench ===",10,0
msg_apbit:    dc.b "PRM;APOLLO_BIT;OK",10,0
msg_sm3_ok:   dc.b "PRM;STOREM3_16;PASS",10,0
msg_sm3_fail: dc.b "PRM;STOREM3_16;FAIL",10,0
msg_m16c_ok:  dc.b "PRM;MOVE16_COUNT;PASS",10,0
msg_m16c_fail:dc.b "PRM;MOVE16_COUNT;FAIL",10,0
msg_m16w_ok:  dc.b "PRM;MOVE16_WM_COUNT;PASS",10,0
msg_m16w_fail:dc.b "PRM;MOVE16_WM_COUNT;FAIL",10,0
msg_oom:      dc.b "ERROR;OUT_OF_MEMORY",10,0
msg_mode:     dc.b "MODE;",0
msg_ef:       dc.b ";EFREQ=",0
msg_m16:      dc.b ";M16_TICKS=",0
msg_ammx:     dc.b ";AMMX_TICKS=",0
msg_bytes:    dc.b ";BYTES=",0
msg_nl:       dc.b 10,0

n_640_8:    dc.b "640x480x8_60Hz",0
n_640_16:   dc.b "640x480x16_60Hz",0
n_640_24:   dc.b "640x480x24_60Hz",0
n_640_32:   dc.b "640x480x32_60Hz",0
n_1280_8:   dc.b "1280x720x8_50Hz",0
n_1280_16:  dc.b "1280x720x16_50Hz",0
n_1280_24:  dc.b "1280x720x24_50Hz",0
n_1280_32:  dc.b "1280x720x32_50Hz",0
n_1920_8:   dc.b "1920x1080x8_24Hz",0
n_1920_16:  dc.b "1920x1080x16_24Hz",0
n_1920_24:  dc.b "1920x1080x24_24Hz",0
n_1920_32:  dc.b "1920x1080x32_24Hz",0
        even

        cnop    0,8
mode_table:
        dc.l    $0501,640,480,1,n_640_8
        dc.l    $0502,640,480,2,n_640_16
        dc.l    $0504,640,480,3,n_640_24
        dc.l    $0505,640,480,4,n_640_32
        dc.l    $0A01,1280,720,1,n_1280_8
        dc.l    $0A02,1280,720,2,n_1280_16
        dc.l    $0A04,1280,720,3,n_1280_24
        dc.l    $0A05,1280,720,4,n_1280_32
        dc.l    $1101,1920,1080,1,n_1920_8
        dc.l    $1102,1920,1080,2,n_1920_16
        dc.l    $1104,1920,1080,3,n_1920_24
        dc.l    $1105,1920,1080,4,n_1920_32
        dc.l    0

sm3_src:    dc.w $F81F,$1234,$F81F,$ABCD
sm3_dst:    dc.w 0,0,0,0
m16c_src:   dc.b 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
m16c_dst:   ds.b 16

dosbase:      dc.l 0
gfxbase:      dc.l 0
intbase:      dc.l 0
timerbase:    dc.l 0
stdout:       dc.l 0
logfh:        dc.l 0
old_view:     dc.l 0
efreq:        dc.l 0
ec_now:       dc.l 0,0
ec_start:     dc.l 0
t_m16:        dc.l 0
t_ammx:       dc.l 0
mem_4k:       dc.l 0
ptr_4k:       dc.l 0
mem_bufs:     dc.l 0,0,0
ptr_bufs:     dc.l 0,0,0
cur_dst:      dc.l 0
cur_rowbytes: dc.l 0
cur_srcstride:dc.l 0
decbuf:       ds.b 16
timerreq:     ds.b 48
