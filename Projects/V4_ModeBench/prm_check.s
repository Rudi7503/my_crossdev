; prm_check.s - Quick safe CLI check for Core 12900 PRM/ODS instructions
_LVOOpenLibrary   equ -552
_LVOCloseLibrary  equ -414
_LVOOutput        equ -60
_LVOWrite         equ -48

        section code,code
start:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  4.w,a6
        lea     dosname(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,dosbase
        beq     .exit
        move.l  d0,a6
        jsr     _LVOOutput(a6)
        move.l  d0,stdout

        ; 1) Apollo bit
        ori     #$800,sr
        lea     msg_ap(pc),a0
        bsr     print_str

        ; 2) STOREM3 Mode 2 ($F81F 16-bit colorkey)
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
        bne.s   .sm3f
        cmp.w   #$1234,2(a1)
        bne.s   .sm3f
        cmp.w   #$3333,4(a1)
        bne.s   .sm3f
        cmp.w   #$ABCD,6(a1)
        bne.s   .sm3f
        lea     msg_sm3_ok(pc),a0
        bsr     print_str
        bra.s   .c16
.sm3f:  lea     msg_sm3_fail(pc),a0
        bsr     print_str

        ; 3) MOVE16.count ($04d0,$1411)
.c16:   lea     m16_src(pc),a0
        lea     m16_dst(pc),a1
        moveq   #15,d0
.z1:    move.b  #$AA,(a1,d0.w)
        dbra    d0,.z1
        moveq   #13,d1
        dc.w    $04d0,$1411
        lea     m16_src(pc),a0
        lea     m16_dst(pc),a1
        moveq   #12,d0
.z2:    cmpm.b  (a0)+,(a1)+
        bne.s   .m16f
        dbra    d0,.z2
        cmp.b   #$AA,(a1)
        bne.s   .m16f
        lea     msg_m16_ok(pc),a0
        bsr     print_str
        bra.s   .c16w
.m16f:  lea     msg_m16_fail(pc),a0
        bsr     print_str

        ; 4) MOVE16.wm.count ($0cd0,$1411)
.c16w:  lea     sm3_src(pc),a0
        lea     m16_dst(pc),a1
        move.w  #$1111,(a1)
        move.w  #$2222,2(a1)
        move.w  #$3333,4(a1)
        move.w  #$4444,6(a1)
        moveq   #8,d1
        dc.w    $0cd0,$1411
        cmp.w   #$1111,(a1)
        bne.s   .m16wf
        cmp.w   #$1234,2(a1)
        bne.s   .m16wf
        cmp.w   #$3333,4(a1)
        bne.s   .m16wf
        cmp.w   #$ABCD,6(a1)
        bne.s   .m16wf
        lea     msg_m16w_ok(pc),a0
        bsr     print_str
        bra.s   .done
.m16wf: lea     msg_m16w_fail(pc),a0
        bsr     print_str

.done:  move.l  4.w,a6
        move.l  dosbase(pc),a1
        jsr     _LVOCloseLibrary(a6)
.exit:  movem.l (sp)+,d2-d7/a2-a6
        moveq   #0,d0
        rts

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

dosname:      dc.b "dos.library",0
msg_ap:       dc.b "PRM;APOLLO_BIT;OK",10,0
msg_sm3_ok:   dc.b "PRM;STOREM3_16;PASS",10,0
msg_sm3_fail: dc.b "PRM;STOREM3_16;FAIL",10,0
msg_m16_ok:   dc.b "PRM;MOVE16_COUNT;PASS",10,0
msg_m16_fail: dc.b "PRM;MOVE16_COUNT;FAIL",10,0
msg_m16w_ok:  dc.b "PRM;MOVE16_WM_COUNT;PASS",10,0
msg_m16w_fail:dc.b "PRM;MOVE16_WM_COUNT;FAIL",10,0
        even
        cnop    0,8
sm3_src:  dc.w $F81F,$1234,$F81F,$ABCD
sm3_dst:  dc.w 0,0,0,0
m16_src:  dc.b 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
m16_dst:  ds.b 16
dosbase:  dc.l 0
stdout:   dc.l 0
