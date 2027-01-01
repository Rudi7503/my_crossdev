; ============================================================================
; spritebench.s - A6000 Core 12900 Full-Frame Matrix:
;   Resolutions: 640x480 ($05xx), 1280x720 ($0Axx), 1920x1080 ($11xx)
;   Depths:      16-bit ($xx02), 24-bit ($xx04), 32-bit ($xx05)
;   Each mode measures 30 frames of:
;     4K Background MOVE16 Copy + 100 x (32x32) Sprites (Key/STOREM3 & PMULA)
; ============================================================================

_LVOForbid          equ -132
_LVOPermit          equ -138
_LVOOpenLibrary     equ -552
_LVOCloseLibrary    equ -414
_LVOAllocVec        equ -684
_LVOFreeVec         equ -690
_LVOOpenDevice      equ -444
_LVOCloseDevice     equ -450
_LVOOutput          equ -60
_LVOWrite           equ -48
_LVOLoadView        equ -222
_LVOWaitTOF         equ -270
_LVORethinkDisplay  equ -390
_LVOReadEClock      equ -60
gb_ActiView         equ 34

GFXMODE             equ $DFF1F4
BPLHPT              equ $DFF1EC
BPLHMOD             equ $DFF1E6

SRC4K_W             equ 3840
SRC4K_SIZE          equ SRC4K_W*1200*4+128
SCR_BUF_SIZE        equ 1920*1080*4+128
NUM_FRAMES          equ 30
NUM_SPRITES         equ 100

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

        move.l  4.w,a6
        lea     timername(pc),a0
        moveq   #0,d0
        lea     timerreq(pc),a1
        moveq   #0,d1
        jsr     _LVOOpenDevice(a6)
        tst.l   d0
        bne     .close_int
        move.l  timerreq+20(pc),timerbase

        move.l  timerbase(pc),a6
        lea     ec_now(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  d0,efreq

        ; Allocate 4K slice, 3x 1080p screen buffers, 32x32x4 sprite buffer
        move.l  4.w,a6
        move.l  #SRC4K_SIZE,d0
        move.l  #$10001,d1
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

        move.l  #32*32*4+128,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,mem_spr
        beq     .oom
        add.l   #63,d0
        and.l   #~63,d0
        move.l  d0,ptr_spr

        move.l  ptr_spr(pc),a0
        move.l  #32*32-1,d0
.fs:    move.l  #$804080C0,(a0)+
        dbra    d0,.fs

        lea     msg_hdr(pc),a0
        bsr     print_str

        move.l  gfxbase(pc),a6
        move.l  gb_ActiView(a6),old_view
        sub.l   a1,a1
        jsr     _LVOLoadView(a6)
        jsr     _LVOWaitTOF(a6)

        ; Loop over resolutions: 640x480 ($0500), 1280x720 ($0A00), 1920x1080 ($1100)
        lea     res_table(pc),a5
.rloop:
        move.l  (a5),d0
        beq     .done_all
        move.l  d0,cur_res_hi
        move.l  4(a5),cur_w
        move.l  8(a5),cur_h
        move.l  12(a5),cur_rname

        ; 16-bit ($xx02)
        move.l  cur_res_hi(pc),d0
        or.w    #$0002,d0
        move.w  d0,GFXMODE
        move.w  #0,BPLHMOD
        bsr     bench_16_storem3
        bsr     bench_16_pmula

        ; 24-bit ($xx04)
        move.l  cur_res_hi(pc),d0
        or.w    #$0004,d0
        move.w  d0,GFXMODE
        move.w  #0,BPLHMOD
        bsr     bench_24_key
        bsr     bench_24_pmula

        ; 32-bit ($xx05)
        move.l  cur_res_hi(pc),d0
        or.w    #$0005,d0
        move.w  d0,GFXMODE
        move.w  #0,BPLHMOD
        bsr     bench_32_storem3
        bsr     bench_32_pmula

        add.l   #16,a5
        bra     .rloop

.done_all:
        move.l  gfxbase(pc),a6
        move.l  old_view(pc),a1
        jsr     _LVOLoadView(a6)
        jsr     _LVOWaitTOF(a6)
        move.l  intbase(pc),a6
        jsr     _LVORethinkDisplay(a6)
        bra.s   .free

.oom:   lea     msg_oom(pc),a0
        bsr     print_str

.free:  move.l  4.w,a6
        move.l  mem_spr(pc),d0
        beq.s   .f1
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.f1:    lea     mem_bufs(pc),a2
        moveq   #2,d7
.f2:    move.l  (a2)+,d0
        beq.s   .f3
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.f3:    dbra    d7,.f2
        move.l  mem_4k(pc),d0
        beq.s   .ct
        move.l  d0,a1
        jsr     _LVOFreeVec(a6)
.ct:    lea     timerreq(pc),a1
        jsr     _LVOCloseDevice(a6)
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
.exit:  movem.l (sp)+,d2-d7/a2-a6
        moveq   #0,d0
        rts

; ============================================================================
; Shared Background MOVE16 Copy: a1 = dst, d2 = bpp (2,3,4), d7 = frame
; ============================================================================
copy_bg:
        movem.l d0-d5/a0-a1,-(sp)
        move.l  d7,d0
        mulu.l  #3,d0
        mulu.l  d2,d0
        move.l  ptr_4k(pc),a0
        add.l   d0,a0
        move.l  cur_w(pc),d3
        mulu.l  d2,d3                   ; row_bytes
        move.l  #SRC4K_W,d4
        mulu.l  d2,d4
        sub.l   d3,d4                   ; src_mod
        lsr.l   #4,d3
        subq.l  #1,d3                   ; 16B blocks - 1 (all widths div by 16)
        move.l  cur_h(pc),d5
        subq.l  #1,d5
.r:     move.l  d3,d0
.m:     move16  (a0)+,(a1)+
        dbra.l  d0,.m
        add.l   d4,a0
        dbra.l  d5,.r
        movem.l (sp)+,d0-d5/a0-a1
        rts

; Compute sprite start offset & line stride for bpp in d2 -> a3=spr_off, d1=line_mod
setup_spr_geom:
        move.l  cur_w(pc),d0
        mulu.l  d2,d0                   ; pitch = cur_w * bpp
        move.l  d0,d1
        mulu.l  #100,d1                 ; y=100
        move.l  #100,d3
        mulu.l  d2,d3                   ; x=100
        add.l   d3,d1
        move.l  d1,cur_sproff
        move.l  #32,d3
        mulu.l  d2,d3
        sub.l   d3,d0                   ; line_mod = pitch - 32*bpp
        move.l  d0,cur_sprmod
        rts

; ============================================================================
; 16-bit STOREM3 (Mode 2, $F81F)
; ============================================================================
bench_16_storem3:
        moveq   #2,d2
        bsr     setup_spr_geom
        move.l  4.w,a6
        jsr     _LVOForbid(a6)
        bsr     ec_begin
        moveq   #0,d7
        moveq   #0,d6
.fl:    lea     ptr_bufs(pc),a2
        move.l  (a2,d6.l*4),a4
        move.l  a4,a1
        moveq   #2,d2
        bsr     copy_bg

        move.l  cur_sproff(pc),d0
        lea     (a4,d0.l),a2
        move.l  cur_sprmod(pc),d1
        moveq   #NUM_SPRITES-1,d5
        moveq   #2,d2
.sp:    move.l  ptr_spr(pc),a0
        move.l  a2,a1
        moveq   #31,d3
.sy:    load    (a0)+,e0
        load    (a0)+,e1
        load    (a0)+,e2
        load    (a0)+,e3
        storem3 e0,d2,(a1)+
        storem3 e1,d2,(a1)+
        storem3 e2,d2,(a1)+
        storem3 e3,d2,(a1)+
        load    (a0)+,e0
        load    (a0)+,e1
        load    (a0)+,e2
        load    (a0)+,e3
        storem3 e0,d2,(a1)+
        storem3 e1,d2,(a1)+
        storem3 e2,d2,(a1)+
        storem3 e3,d2,(a1)+
        add.l   d1,a1
        dbra    d3,.sy
        dbra    d5,.sp

        move.l  a4,BPLHPT
        addq.l  #1,d6
        cmp.l   #3,d6
        blt.s   .nb
        moveq   #0,d6
.nb:    addq.l  #1,d7
        cmp.l   #NUM_FRAMES,d7
        blt     .fl
        bsr     ec_finish
        move.l  4.w,a6
        jsr     _LVOPermit(a6)
        lea     m_16_sm3(pc),a0
        bra     log_line

; ============================================================================
; 16-bit PMULA
; ============================================================================
bench_16_pmula:
        moveq   #2,d2
        bsr     setup_spr_geom
        move.l  4.w,a6
        jsr     _LVOForbid(a6)
        bsr     ec_begin
        moveq   #0,d7
        moveq   #0,d6
.fl:    lea     ptr_bufs(pc),a2
        move.l  (a2,d6.l*4),a4
        move.l  a4,a1
        moveq   #2,d2
        bsr     copy_bg

        move.l  cur_sproff(pc),d0
        lea     (a4,d0.l),a2
        move.l  cur_sprmod(pc),d1
        moveq   #NUM_SPRITES-1,d5
.sp:    move.l  ptr_spr(pc),a0
        move.l  a2,a1
        moveq   #31,d3
.sy:    moveq   #7,d4
.sx:    load    (a1),e2
        unpack1632 e2,e4:e5
        pmula   (a0)+,e4,e4
        pmula   (a0)+,e5,e5
        pack3216 e4,e5,e2
        store   e2,(a1)+
        dbra    d4,.sx
        add.l   d1,a1
        dbra    d3,.sy
        dbra    d5,.sp

        move.l  a4,BPLHPT
        addq.l  #1,d6
        cmp.l   #3,d6
        blt.s   .nb
        moveq   #0,d6
.nb:    addq.l  #1,d7
        cmp.l   #NUM_FRAMES,d7
        blt     .fl
        bsr     ec_finish
        move.l  4.w,a6
        jsr     _LVOPermit(a6)
        lea     m_16_pmu(pc),a0
        bra     log_line

; ============================================================================
; 24-bit VPERM Color-Key
; ============================================================================
bench_24_key:
        moveq   #3,d2
        bsr     setup_spr_geom
        move.l  4.w,a6
        jsr     _LVOForbid(a6)
        bsr     ec_begin
        lea     key24_q(pc),a0
        load    (a0),e14
        lea     zero_q(pc),a0
        load    (a0),e15
        moveq   #0,d7
        moveq   #0,d6
.fl:    lea     ptr_bufs(pc),a2
        move.l  (a2,d6.l*4),a4
        move.l  a4,a1
        moveq   #3,d2
        bsr     copy_bg

        move.l  cur_sproff(pc),d0
        lea     (a4,d0.l),a2
        move.l  cur_sprmod(pc),d1
        moveq   #NUM_SPRITES-1,d5
.sp:    move.l  ptr_spr(pc),a0
        move.l  a2,a1
        moveq   #31,d3
.sy:    moveq   #3,d4
.sx:    load    (a0)+,e0
        load    (a0)+,e1
        load    (a0)+,e2
        vperm   #$80128345,e0,e15,e6
        vperm   #$067809AB,e0,e1,e7
        vperm   #$04560789,e1,e2,e8
        vperm   #$82348567,e2,e15,e9
        pcmpeqw e14,e6,e10
        pcmpeqw e14,e7,e11
        vperm   #$23016745,e10,e10,e12
        vperm   #$23016745,e11,e11,e13
        pand    e12,e10,e10
        pand    e13,e11,e11
        store   e0,(a1)+
        store   e1,(a1)+
        store   e2,(a1)+
        dbra    d4,.sx
        add.l   d1,a1
        dbra    d3,.sy
        dbra    d5,.sp

        move.l  a4,BPLHPT
        addq.l  #1,d6
        cmp.l   #3,d6
        blt.s   .nb
        moveq   #0,d6
.nb:    addq.l  #1,d7
        cmp.l   #NUM_FRAMES,d7
        blt     .fl
        bsr     ec_finish
        move.l  4.w,a6
        jsr     _LVOPermit(a6)
        lea     m_24_key(pc),a0
        bra     log_line

; ============================================================================
; 24-bit VPERM + PMULA
; ============================================================================
bench_24_pmula:
        moveq   #3,d2
        bsr     setup_spr_geom
        move.l  4.w,a6
        jsr     _LVOForbid(a6)
        bsr     ec_begin
        lea     zero_q(pc),a0
        load    (a0),e15
        moveq   #0,d7
        moveq   #0,d6
.fl:    lea     ptr_bufs(pc),a2
        move.l  (a2,d6.l*4),a4
        move.l  a4,a1
        moveq   #3,d2
        bsr     copy_bg

        move.l  cur_sproff(pc),d0
        lea     (a4,d0.l),a2
        move.l  cur_sprmod(pc),d1
        moveq   #NUM_SPRITES-1,d5
.sp:    move.l  ptr_spr(pc),a0
        move.l  a2,a1
        moveq   #31,d3
.sy:    moveq   #3,d4
.sx:    load    (a0)+,e6
        load    (a0)+,e7
        load    (a0)+,e8
        load    (a0)+,e9
        load    (a1),e3
        load    8(a1),e4
        load    16(a1),e5
        vperm   #$80128345,e3,e15,e10
        vperm   #$067809AB,e3,e4,e11
        vperm   #$04560789,e4,e5,e12
        vperm   #$82348567,e5,e15,e13
        pmula   e6,e10,e10
        pmula   e7,e11,e11
        pmula   e8,e12,e12
        pmula   e9,e13,e13
        vperm   #$1235679A,e10,e11,e3
        vperm   #$35679ABD,e11,e12,e4
        vperm   #$679ABDEF,e12,e13,e5
        store   e3,(a1)+
        store   e4,(a1)+
        store   e5,(a1)+
        dbra    d4,.sx
        add.l   d1,a1
        dbra    d3,.sy
        dbra    d5,.sp

        move.l  a4,BPLHPT
        addq.l  #1,d6
        cmp.l   #3,d6
        blt.s   .nb
        moveq   #0,d6
.nb:    addq.l  #1,d7
        cmp.l   #NUM_FRAMES,d7
        blt     .fl
        bsr     ec_finish
        move.l  4.w,a6
        jsr     _LVOPermit(a6)
        lea     m_24_pmu(pc),a0
        bra     log_line

; ============================================================================
; 32-bit STOREM3 (Mode 0, MSB=1)
; ============================================================================
bench_32_storem3:
        moveq   #4,d2
        bsr     setup_spr_geom
        move.l  4.w,a6
        jsr     _LVOForbid(a6)
        bsr     ec_begin
        moveq   #0,d7
        moveq   #0,d6
.fl:    lea     ptr_bufs(pc),a2
        move.l  (a2,d6.l*4),a4
        move.l  a4,a1
        moveq   #4,d2
        bsr     copy_bg

        move.l  cur_sproff(pc),d0
        lea     (a4,d0.l),a2
        move.l  cur_sprmod(pc),d1
        moveq   #NUM_SPRITES-1,d5
        moveq   #0,d2
.sp:    move.l  ptr_spr(pc),a0
        move.l  a2,a1
        moveq   #31,d3
.sy:    moveq   #3,d4
.sx:    load    (a0)+,e0
        load    (a0)+,e1
        load    (a0)+,e2
        load    (a0)+,e3
        storem3 e0,d2,(a1)+
        storem3 e1,d2,(a1)+
        storem3 e2,d2,(a1)+
        storem3 e3,d2,(a1)+
        dbra    d4,.sx
        add.l   d1,a1
        dbra    d3,.sy
        dbra    d5,.sp

        move.l  a4,BPLHPT
        addq.l  #1,d6
        cmp.l   #3,d6
        blt.s   .nb
        moveq   #0,d6
.nb:    addq.l  #1,d7
        cmp.l   #NUM_FRAMES,d7
        blt     .fl
        bsr     ec_finish
        move.l  4.w,a6
        jsr     _LVOPermit(a6)
        lea     m_32_sm3(pc),a0
        bra     log_line

; ============================================================================
; 32-bit PMULA (native Memory-VEA)
; ============================================================================
bench_32_pmula:
        moveq   #4,d2
        bsr     setup_spr_geom
        move.l  4.w,a6
        jsr     _LVOForbid(a6)
        bsr     ec_begin
        moveq   #0,d7
        moveq   #0,d6
.fl:    lea     ptr_bufs(pc),a2
        move.l  (a2,d6.l*4),a4
        move.l  a4,a1
        moveq   #4,d2
        bsr     copy_bg

        move.l  cur_sproff(pc),d0
        lea     (a4,d0.l),a2
        move.l  cur_sprmod(pc),d1
        moveq   #NUM_SPRITES-1,d5
.sp:    move.l  ptr_spr(pc),a0
        move.l  a2,a1
        moveq   #31,d3
.sy:    moveq   #3,d4
.sx:    load    (a1),e1
        load    8(a1),e4
        load    16(a1),e7
        load    24(a1),e10
        pmula   (a0)+,e1,e2
        pmula   (a0)+,e4,e5
        pmula   (a0)+,e7,e8
        pmula   (a0)+,e10,e11
        store   e2,(a1)+
        store   e5,(a1)+
        store   e8,(a1)+
        store   e11,(a1)+
        dbra    d4,.sx
        add.l   d1,a1
        dbra    d3,.sy
        dbra    d5,.sp

        move.l  a4,BPLHPT
        addq.l  #1,d6
        cmp.l   #3,d6
        blt.s   .nb
        moveq   #0,d6
.nb:    addq.l  #1,d7
        cmp.l   #NUM_FRAMES,d7
        blt     .fl
        bsr     ec_finish
        move.l  4.w,a6
        jsr     _LVOPermit(a6)
        lea     m_32_pmu(pc),a0
        bra     log_line

; ============================================================================
; Helpers
; ============================================================================
ec_begin:
        move.l  timerbase(pc),a6
        lea     ec_now(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  ec_now+4(pc),ec_start
        rts

ec_finish:
        move.l  timerbase(pc),a6
        lea     ec_now(pc),a0
        jsr     _LVOReadEClock(a6)
        move.l  ec_now+4(pc),d0
        sub.l   ec_start(pc),d0
        move.l  d0,t_res
        rts

log_line:
        move.l  a0,-(sp)
        move.l  cur_rname(pc),a0
        bsr     print_str
        move.l  (sp)+,a0
        bsr     print_str
        lea     m_ticks(pc),a0
        bsr     print_str
        move.l  t_res(pc),d0
        bsr     print_dec
        lea     m_nl(pc),a0
        bra     print_str

print_str:
        movem.l d2-d3/a6,-(sp)
        move.l  a0,d2
        moveq   #0,d3
.l:     tst.b   (a0)+
        beq.s   .w
        addq.l  #1,d3
        bra.s   .l
.w:     move.l  dosbase(pc),a6
        move.l  stdout(pc),d1
        jsr     _LVOWrite(a6)
        movem.l (sp)+,d2-d3/a6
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
gfxname:    dc.b "graphics.library",0
intname:    dc.b "intuition.library",0
timername:  dc.b "timer.device",0
msg_hdr:    dc.b "=== A6000 Core 12900 Full-Frame Matrix (4K BG + 100x 32x32 Sprites, 30 Frames) ===",10,0
msg_oom:    dc.b "OOM",10,0
rn_640:     dc.b "640x480;",0
rn_1280:    dc.b "1280x720;",0
rn_1920:    dc.b "1920x1080;",0
m_16_sm3:   dc.b "16b_STOREM3  ",0
m_16_pmu:   dc.b "16b_PMULA    ",0
m_24_key:   dc.b "24b_VPERM_KEY",0
m_24_pmu:   dc.b "24b_VPERM_PMU",0
m_32_sm3:   dc.b "32b_STOREM3  ",0
m_32_pmu:   dc.b "32b_PMULA    ",0
m_ticks:    dc.b ";TICKS=",0
m_nl:       dc.b 10,0
        even

        cnop    0,8
res_table:
        dc.l    $0500,640,480,rn_640
        dc.l    $0A00,1280,720,rn_1280
        dc.l    $1100,1920,1080,rn_1920
        dc.l    0

zero_q:     dc.l 0,0
key24_q:    dc.l $00FF00FF,$00FF00FF
dosbase:    dc.l 0
gfxbase:    dc.l 0
intbase:    dc.l 0
timerbase:  dc.l 0
stdout:     dc.l 0
old_view:   dc.l 0
efreq:      dc.l 0
ec_now:     dc.l 0,0
ec_start:   dc.l 0
t_res:      dc.l 0
mem_4k:     dc.l 0
ptr_4k:     dc.l 0
mem_spr:    dc.l 0
ptr_spr:    dc.l 0
mem_bufs:   dc.l 0,0,0
ptr_bufs:   dc.l 0,0,0
cur_res_hi: dc.l 0
cur_w:      dc.l 0
cur_h:      dc.l 0
cur_rname:  dc.l 0
cur_sproff: dc.l 0
cur_sprmod: dc.l 0
decbuf:     ds.b 16
timerreq:   ds.b 48
