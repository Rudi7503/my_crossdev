; ============================================================================
; tilemap24.s - 24-bit RGB888 16x16 Tilemap Engine with 2x2 Quadrant Streaming
;   Each 16x16x24 tile = 48 bytes/row = 3 x MOVE16 (16-byte aligned, 0 tail!)
;   Screen: 1280x720 = 80 x 45 tiles
;   2x2 BG: 2560x1440 = 160 x 90 tiles (BG_PITCH = 7680 bytes)
; ============================================================================

        xdef    _TileInit24
        xdef    _TileLoadBackdrop
        xdef    _TileLoadLevel1
        xdef    _TileLoadAnim1
        xdef    _TileAnimateLevel1
        xdef    LvlLoadErr
        xdef    _TileStreamLevel1
        xdef    _TileScroll24
        xdef    _TileIsSolid
        xdef    _TileDamage
        xref    Bg2xPtr
        xref    HasParallax
        xref    _ParallaxIsSolid

_LVOAllocVec equ -684
_LVOFreeVec  equ -690
_LVOOpen     equ -30
_LVOClose    equ -36
_LVORead     equ -42
_LVOSeek     equ -66
MODE_OLDFILE equ 1005
OFFSET_END   equ 1
OFFSET_BEGIN equ -1
LVL_BG_PITCH equ 2880*3                 ; 8640 bytes (1600px ring + 1280px wrap!)
LVL_BG_H     equ 960
RING_W       equ 1600
RING_BYTES   equ 1600*3                 ; 4800 bytes

SCR_TW      equ 80                      ; 1280 / 16
SCR_TH      equ 45                      ; 720 / 16
BG_PITCH    equ 2560*3                  ; 7680 bytes
TILE_BYTES  equ 16*48                   ; 768 bytes per 16x16x24 tile
QUAD_X_OFF  equ 80*48                   ; 3840 bytes
QUAD_Y_OFF  equ 45*16*BG_PITCH          ; 5,529,600 bytes

        section code,code

; ----------------------------------------------------------------------------
; _TileInit24 - Initialize tilemap state & draw initial 80x45 screen into 2x2 BG
;   a0 = TileSetPtr (array of 768-byte 16x16x24 tiles)
;   a1 = MapPtr (byte tile IDs, MapW bytes per row)
;   d0 = MapW (tiles), d1 = MapH (tiles)
; ----------------------------------------------------------------------------
_TileInit24:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  a0,TileSetPtr
        move.l  a1,MapPtr
        move.l  d0,MapW
        move.l  d1,MapH
        clr.l   OldTX
        clr.l   OldTY
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; _TileLoadLevel1 - Load modular RAM:level1_tiles.bin + RAM:level1_map.bin
;   a6 = DosBase
;   Returns d0 = 1 if loaded & rendered initial 2560x960 canvas, 0 otherwise
; ----------------------------------------------------------------------------
_TileLoadLevel1:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  a6,LvlDosBase
        clr.l   HasLevel1
        clr.l   LvlColLoaded
        move.l  #1,LvlLoadErr

        ; --- Load RAM:level1_tiles.bin ---
        lea     l1_tiles_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq     .l1_fail
        move.l  #2,LvlLoadErr
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_END,d3
        jsr     _LVOSeek(a6)
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_BEGIN,d3
        jsr     _LVOSeek(a6)
        move.l  d0,d5                   ; file size
        cmp.l   #64,d5
        blt     .l1_close_t

        move.l  #3,LvlLoadErr
        move.l  4.w,a6
        move.l  d5,d0
        add.l   #64,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,LvlTilesMem
        beq     .l1_close_t
        move.l  #4,LvlLoadErr
        move.l  LvlDosBase(pc),a6
        move.l  d4,d1
        move.l  d0,d2
        move.l  d5,d3
        jsr     _LVORead(a6)
        move.l  d4,d1
        move.l  d0,d6
        jsr     _LVOClose(a6)
        cmp.l   d5,d6
        bne     .l1_fail

        ; Parse T24M header (16 bytes): magic(4), ver(2), num_tiles(2), base(2), hero(2), data_bytes(4)
        move.l  LvlTilesMem(pc),a0
        moveq   #0,d0
        move.w  6(a0),d0                ; num_tiles
        move.l  d0,LvlNumTiles
        lea     16(a0),a1               ; tile entry table (16 bytes each)
        move.l  a1,LvlTileEntries
        lsl.l   #4,d0                   ; num_tiles * 16
        add.l   d0,a1
        move.l  a1,LvlTileData

        ; --- Load RAM:level1_map.bin ---
        move.l  #5,LvlLoadErr
        move.l  LvlDosBase(pc),a6
        lea     l1_map_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq     .l1_fail
        move.l  #6,LvlLoadErr
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_END,d3
        jsr     _LVOSeek(a6)
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_BEGIN,d3
        jsr     _LVOSeek(a6)
        move.l  d0,d5
        cmp.l   #32,d5
        blt     .l1_close_m

        move.l  #7,LvlLoadErr
        move.l  4.w,a6
        move.l  d5,d0
        add.l   #64,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,LvlMapMem
        beq     .l1_close_m
        move.l  #8,LvlLoadErr
        move.l  LvlDosBase(pc),a6
        move.l  d4,d1
        move.l  d0,d2
        move.l  d5,d3
        jsr     _LVORead(a6)
        move.l  d4,d1
        move.l  d0,d6
        jsr     _LVOClose(a6)
        cmp.l   d5,d6
        bne     .l1_fail
        move.l  #9,LvlLoadErr

        ; Parse M24L header (16 bytes): magic(4), ver(2), map_w(2), map_h(2), num_heroes(2), num_events(4)
        move.l  LvlMapMem(pc),a0
        moveq   #0,d0
        move.w  6(a0),d0
        move.l  d0,LvlMapW
        moveq   #0,d1
        move.w  8(a0),d1
        move.l  d1,LvlMapH
        moveq   #0,d2
        move.w  10(a0),d2
        move.l  d2,LvlNumHeroes
        lea     16(a0),a1
        move.l  a1,LvlBaseGrid
        mulu.l  d1,d0
        lsl.l   #1,d0                   ; map_w * map_h * 2 bytes
        add.l   d0,a1
        move.l  a1,LvlHeroList

        ; Render initial 5 columns (wx = 0, 320, 640, 960, 1280 -> 1600px ring!)
        moveq   #0,d0
        bsr     render_hero_col_320
        move.l  #320,d0
        bsr     render_hero_col_320
        move.l  #640,d0
        bsr     render_hero_col_320
        move.l  #960,d0
        bsr     render_hero_col_320
        move.l  #1280,d0
        bsr     render_hero_col_320

        move.l  #1,HasLevel1
        move.l  #1,HasBackdrop          ; disable legacy 16x16 _TileScroll24
        move.l  #4,LvlColLoaded
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

.l1_close_m:
        move.l  LvlDosBase(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
        bra.s   .l1_fail
.l1_close_t:
        move.l  LvlDosBase(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
.l1_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; _TileStreamLevel1 - Stream upcoming 320px column into rolling 2560x960 canvas
;   d0 = cam_x (pixels, 0..21120)
; ----------------------------------------------------------------------------
_TileStreamLevel1:
        tst.l   HasLevel1(pc)
        beq.s   .st_done
        ; Load col N once cam_x >= (N-4)*320 into 1600px ring:
        ; target slot (N*320)%1600 is COMPLETELY off the left edge AND off-screen right!
        add.l   #1280,d0
        moveq   #0,d1
        divu.l  #320,d1:d0              ; d0 = target col (4 for cam_x=0..319, 5 at cam_x=320!)
        cmp.l   LvlColLoaded(pc),d0
        ble.s   .st_done
        cmp.l   #66,d0
        bge.s   .st_done
        move.l  d0,LvlColLoaded
        mulu.l  #320,d0                 ; wx = col * 320
        bsr     render_hero_col_320
.st_done:
        rts

; ----------------------------------------------------------------------------
; render_hero_col_320 - Render all Hero tiles matching world column d0=wx
;   into Bg2xPtr at BOTH (wx % 1280) and (wx % 1280) + 1280 (seamless wrap!)
; ----------------------------------------------------------------------------
render_hero_col_320:
        movem.l d2-d7/a2-a5,-(sp)
        move.l  d0,d6                   ; d6 = target wx
        move.l  d0,d7
        add.l   #320,d7                 ; d7 = wx + 320
        move.l  LvlHeroList(pc),a2
        move.l  LvlNumHeroes(pc),d5
        beq     .rh_done
        subq.l  #1,d5
.rh_lp: move.l  (a2),d0                 ; hero world_x
        cmp.l   d6,d0
        blt.s   .rh_nxt
        cmp.l   d7,d0
        bge.s   .rh_nxt
        ; Found hero tile in this 320px column!
        move.l  4(a2),d1                ; hero world_y
        moveq   #0,d2
        move.w  8(a2),d2                ; tile_id
        move.w  10(a2),d3               ; flags
        bsr     blit_tile_to_bg
.rh_nxt:add.l   #12,a2
        dbra    d5,.rh_lp
.rh_done:
        movem.l (sp)+,d2-d7/a2-a5
        rts

; blit_tile_to_bg: d0=wx, d1=wy, d2=tile_id, d3=placement_flags
;   placement_flags: bit 2 = COLORKEY, bit 3 = FLIPX, bit 4 = BLEND_L, bit 5 = FLIPY
blit_tile_to_bg:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  d3,PlacementFlags
        ; Lookup entry: w(2), h(2), flags(2), pad(2), data_offset(4), pad(4)
        move.l  LvlTileEntries(pc),a0
        lsl.l   #4,d2
        add.l   d2,a0
        moveq   #0,d4
        move.w  (a0),d4                 ; tw (px)
        moveq   #0,d5
        move.w  2(a0),d5                ; th (px)
        move.w  PlacementFlags(pc),d3   ; restore placement flags (4-byte aligned SP!)
        or.w    4(a0),d3                ; combine with tile flags
        move.l  8(a0),d2                ; data offset
        move.l  LvlTileData(pc),a3
        add.l   d2,a3                   ; src RGB888 ptr
        ; Source row stride (negative if FLAG_FLIPY = bit 5!)
        move.l  d4,d7
        mulu.l  #3,d7                   ; positive row_bytes
        move.l  d7,SrcRowStep
        btst    #5,d3
        beq.s   .no_flipy
        ; Start at last row and step backward (-row_bytes)!
        move.l  d5,d2
        subq.l  #1,d2
        mulu.l  d7,d2
        add.l   d2,a3
        neg.l   SrcRowStep
.no_flipy:

        ; local_x = wx % 1600 (5-column seamless ring buffer!)
        moveq   #0,d6
        divu.l  #RING_W,d6:d0           ; d6 = local_x (0..1599)
        mulu.l  #3,d6                   ; x byte offset (0..4797)
        mulu.l  #LVL_BG_PITCH,d1        ; y byte offset
        move.l  Bg2xPtr,a4
        add.l   d1,a4
        add.l   d6,a4                   ; dst ptr copy 1 (+0..+4799)

        ; Draw colorkey ($FF00FF), blend-left (FLAG_BLEND_L), flipped (FLAG_FLIPX), or fast opaque!
        btst    #2,d3
        bne     .bt_key
        btst    #4,d3
        bne     .bt_blend
        btst    #3,d3
        bne.s   .bt_flip

        ; Fast opaque copy (tw*3 bytes per row into copy 1, and copy 2 at +4800 if local_x < 1280!)
        move.l  d4,d7
        mulu.l  #3,d7                   ; row_bytes
        lsr.l   #2,d7                   ; longwords per row
        subq.l  #1,d7
        subq.l  #1,d5
.bo_row:move.l  a4,a1
        move.l  a4,a2
        cmp.l   #3840,d6
        bge.s   .bo_noc2
        add.l   #RING_BYTES,a2
        move.l  d7,d0
.bo_px2:move.l  (a3)+,d1
        move.l  d1,(a1)+
        move.l  d1,(a2)+
        dbra    d0,.bo_px2
        bra.s   .bo_nxt
.bo_noc2:
        move.l  d7,d0
.bo_px1:move.l  (a3)+,(a1)+
        dbra    d0,.bo_px1
.bo_nxt:
        move.l  SrcRowStep(pc),d0
        btst    #5,d3
        beq.s   .bo_fwd
        ; For FLAG_FLIPY: undo +row_bytes advance, then step -row_bytes!
        move.l  d4,d1
        mulu.l  #3,d1
        sub.l   d1,a3
        sub.l   d1,a3
.bo_fwd:
        add.l   #LVL_BG_PITCH,a4
        dbra    d5,.bo_row
        bra     .bt_done

.bt_flip:
        ; On-the-fly horizontally mirrored opaque copy (zero extra RAM for flipped tiles!)
        move.l  d4,d7
        mulu.l  #3,d7                   ; row_bytes (src stride)
        subq.l  #1,d4                   ; tw - 1
        subq.l  #1,d5                   ; th - 1
.bf_row:move.l  a3,a0
        add.l   d7,a0                   ; end of source row
        move.l  a4,a1
        move.l  a4,a2
        add.l   #RING_BYTES,a2
        move.l  d4,d0
.bf_px: subq.l  #3,a0
        move.b  (a0),(a1)+
        move.b  1(a0),(a1)+
        move.b  2(a0),(a1)+
        cmp.l   #3840,d6
        bge.s   .bf_nc2
        move.b  (a0),(a2)+
        move.b  1(a0),(a2)+
        move.b  2(a0),(a2)+
.bf_nc2:
        dbra    d0,.bf_px
        add.l   SrcRowStep(pc),a3
        add.l   #LVL_BG_PITCH,a4
        dbra    d5,.bf_row
        bra     .bt_done

.bt_blend:
        ; 64px smooth crossfade on left edge (FLAG_BLEND_L=16) against real left neighbor
        ; pixels (from local_x - 1..local_x - 64 in ring buffer), then fast copy of rest!
        ; Works for both normal and flipped columns (bit 3 checked inside).
        move.l  d4,d7
        mulu.l  #3,d7                   ; row_bytes (src stride)
        move.l  d3,BlendFlags           ; save flags
        subq.l  #1,d5                   ; th - 1
.bl_row:
        move.l  a3,a0                   ; src row ptr
        btst    #3,BlendFlags+3
        beq.s   .bl_n1
        add.l   d7,a0                   ; start from end of row if flipped
.bl_n1: move.l  a4,a1                   ; dst copy 1
        move.l  a4,a2
        add.l   #RING_BYTES,a2                ; dst copy 2
        ; Compute left-neighbor edge pointer in copy 1 (wrap at 0 -> +RING_BYTES)
        move.l  a4,a5
        subq.l  #3,a5
        move.l  a5,d0
        sub.l   Bg2xPtr,d0
        move.l  d6,d0                   ; x byte offset (0..4799)
        tst.l   d0
        bne.s   .bl_left_ok
        add.l   #RING_BYTES,a5
.bl_left_ok:
        ; First 64 pixels: linear crossfade (alpha = x, 0..63 -> >> 6)
        moveq   #0,d0                   ; x = 0..63
.bl_cf:
        ; Fetch new pixel -> d1(R), d2(G), d3(B)
        btst    #3,BlendFlags+3
        beq.s   .bl_src_n
        subq.l  #3,a0
        moveq   #0,d1
        move.b  (a0),d1
        moveq   #0,d2
        move.b  1(a0),d2
        moveq   #0,d3
        move.b  2(a0),d3
        bra.s   .bl_mix
.bl_src_n:
        moveq   #0,d1
        move.b  (a0)+,d1
        moveq   #0,d2
        move.b  (a0)+,d2
        moveq   #0,d3
        move.b  (a0)+,d3
.bl_mix:
        ; inv = 64 - x
        moveq   #64,d4
        sub.l   d0,d4
        ; R = (old_R * inv + new_R * x) >> 6
        moveq   #0,d6
        move.b  (a5),d6
        mulu.w  d4,d6
        mulu.w  d0,d1
        add.l   d6,d1
        lsr.l   #6,d1
        move.b  d1,(a1)+
        move.b  d1,(a2)+
        ; G
        moveq   #0,d6
        move.b  1(a5),d6
        mulu.w  d4,d6
        mulu.w  d0,d2
        add.l   d6,d2
        lsr.l   #6,d2
        move.b  d2,(a1)+
        move.b  d2,(a2)+
        ; B
        moveq   #0,d6
        move.b  2(a5),d6
        mulu.w  d4,d6
        mulu.w  d0,d3
        add.l   d6,d3
        lsr.l   #6,d3
        move.b  d3,(a1)+
        move.b  d3,(a2)+
        ; Step left-neighbor ptr left slightly (mirrored seam fade)
        addq.l  #1,d0
        cmp.l   #64,d0
        blt.s   .bl_cf
        ; Remaining 256 pixels (320 - 64 = 256 px = 768 bytes = 192 longs)
        btst    #3,BlendFlags+3
        bne.s   .bl_rest_f
        move.l  #192-1,d0
.bl_ro: move.l  (a0)+,d1
        move.l  d1,(a1)+
        move.l  d1,(a2)+
        dbra    d0,.bl_ro
        bra.s   .bl_rnxt
.bl_rest_f:
        move.l  #256-1,d0
.bl_rf: subq.l  #3,a0
        move.b  (a0),(a1)+
        move.b  1(a0),(a1)+
        move.b  2(a0),(a1)+
        move.b  (a0),(a2)+
        move.b  1(a0),(a2)+
        move.b  2(a0),(a2)+
        dbra    d0,.bl_rf
.bl_rnxt:
        add.l   d7,a3
        add.l   #LVL_BG_PITCH,a4
        dbra    d5,.bl_row
        bra     .bt_done

.bt_key:
        ; Colorkey ($FF00FF) copy for Boss Wreck tile!
        subq.l  #1,d4
        subq.l  #1,d5
.bk_row:move.l  a4,a1
        move.l  a4,a2
        add.l   #RING_BYTES,a2
        move.l  d4,d0
.bk_px: move.b  (a3)+,d1                ; R
        move.b  (a3)+,d2                ; G
        move.b  (a3)+,d6                ; B
        cmp.b   #$FF,d1
        bne.s   .bk_put
        tst.b   d2
        bne.s   .bk_put
        cmp.b   #$FF,d6
        beq.s   .bk_skip
.bk_put:move.b  d1,(a1)
        move.b  d2,1(a1)
        move.b  d6,2(a1)
        move.b  d1,(a2)
        move.b  d2,1(a2)
        move.b  d6,2(a2)
.bk_skip:
        addq.l  #3,a1
        addq.l  #3,a2
        dbra    d0,.bk_px
        add.l   #LVL_BG_PITCH,a4
        dbra    d5,.bk_row

.bt_done:
        movem.l (sp)+,d0-d7/a0-a5
        rts

LvlDosBase:     dc.l 0
LvlTilesMem:    dc.l 0
LvlTileEntries: dc.l 0
LvlTileData:    dc.l 0
LvlNumTiles:    dc.l 0
LvlMapMem:      dc.l 0
LvlBaseGrid:    dc.l 0
LvlHeroList:    dc.l 0
LvlMapW:        dc.l 0
LvlMapH:        dc.l 0
LvlNumHeroes:   dc.l 0
LvlColLoaded:   dc.l 0
HasLevel1:      dc.l 0
LvlLoadErr:     dc.l 0
PlacementFlags: dc.w 0
        even
BlendFlags:     dc.l 0
SrcRowStep:     dc.l 0
LvlAnimMem:     dc.l 0
LvlAnimList:    dc.l 0
LvlAnimData:    dc.l 0
LvlAnimCount:   dc.l 0
l1_tiles_name:  dc.b "RAM:level1_tiles.bin",0
l1_map_name:    dc.b "RAM:level1_map.bin",0
l1_anim_name:   dc.b "RAM:level1_anim.bin",0
        even

; ----------------------------------------------------------------------------
; _TileLoadAnim1 - Load optional RAM:level1_anim.bin (ANM1 staggered 32x32 anims)
;   a6 = DosBase
; ----------------------------------------------------------------------------
_TileLoadAnim1:
        movem.l d2-d7/a2-a6,-(sp)
        clr.l   LvlAnimCount
        clr.l   LvlAnimMem
        move.l  a6,LvlDosBase
        lea     l1_anim_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq.s   .an_fail
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_END,d3
        jsr     _LVOSeek(a6)
        move.l  d4,d1
        moveq   #0,d2
        moveq   #OFFSET_BEGIN,d3
        jsr     _LVOSeek(a6)
        move.l  d0,d5
        cmp.l   #32,d5
        blt.s   .an_close
        move.l  4.w,a6
        move.l  d5,d0
        add.l   #64,d0
        move.l  #$10001,d1
        jsr     _LVOAllocVec(a6)
        move.l  d0,LvlAnimMem
        beq.s   .an_close
        move.l  LvlDosBase(pc),a6
        move.l  d4,d1
        move.l  d0,d2
        move.l  d5,d3
        jsr     _LVORead(a6)
        move.l  d4,d1
        move.l  d0,d6
        jsr     _LVOClose(a6)
        cmp.l   d5,d6
        bne.s   .an_fail
        ; Parse ANM1 header (16 bytes): magic(4), ver(2), num_tiles(2), num_placements(2), tile_bytes(2), res(4)
        move.l  LvlAnimMem(pc),a0
        moveq   #0,d0
        move.w  8(a0),d0                ; num_placements
        move.l  d0,LvlAnimCount
        lea     16(a0),a1
        move.l  a1,LvlAnimList
        mulu.l  #12,d0
        add.l   d0,a1
        move.l  a1,LvlAnimData
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts
.an_close:
        move.l  LvlDosBase(pc),a6
        move.l  d4,d1
        jsr     _LVOClose(a6)
.an_fail:
        moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a6
        rts

; ----------------------------------------------------------------------------
; _TileAnimateLevel1 - 3-phase staggered background animation (~10% tiles, 1/3 per frame!)
;   d0 = cam_x (pixels), d1 = FrameCount
; ----------------------------------------------------------------------------
_TileAnimateLevel1:
        movem.l d2-d7/a2-a5,-(sp)
        move.l  LvlAnimCount(pc),d7
        beq     .ta_done
        tst.l   HasLevel1(pc)
        beq     .ta_done
        move.l  d0,d5                   ; d5 = cam_x
        move.l  d0,d6
        add.l   #1280,d6                ; d6 = cam_x + 1280
        ; Also clamp strictly to already-streamed columns so anim tiles NEVER bleed
        ; ahead into an old ring-buffer slot before _TileStreamLevel1 loads it!
        move.l  LvlColLoaded(pc),d0
        addq.l  #1,d0
        mulu.l  #320,d0
        cmp.l   d0,d6
        ble.s   .ta_lim_ok
        move.l  d0,d6
.ta_lim_ok:
        ; phase = FrameCount % 3 (updates EXACTLY 1/3 of visible anim tiles per frame!)
        move.l  d1,d2
        moveq   #0,d3
        divu.l  #3,d3:d2                ; d3 = phase (0, 1, 2)
        move.l  d3,a5                   ; save phase in a5
        ; anim_frame = (FrameCount >> 3) & 3 (~6 Hz smooth pulse!)
        lsr.l   #3,d1
        and.l   #3,d1
        mulu.l  #3072,d1                ; frame byte offset (32*32*3 = 3072)
        move.l  LvlAnimList(pc),a0
        moveq   #0,d4                   ; spot index
        subq.l  #1,d7
.ta_lp:
        move.l  (a0),d0                 ; world_x
        cmp.l   d6,d0
        bge     .ta_done                ; sorted by world_x -> early exit!
        add.l   #32,d0
        cmp.l   d5,d0
        ble.s   .ta_nxt
        sub.l   #32,d0
        ; Check staggered 1/3 phase: (idx % 3) == phase
        move.l  d4,d2
        moveq   #0,d3
        divu.l  #3,d3:d2
        cmp.l   a5,d3
        bne.s   .ta_nxt
        ; Source patch ptr = LvlAnimData + anim_tid * 12288 + frame_off
        moveq   #0,d2
        move.w  8(a0),d2                ; anim_tid
        mulu.l  #12288,d2
        add.l   d1,d2
        move.l  LvlAnimData(pc),a3
        add.l   d2,a3
        ; Dst ptr = Bg2xPtr + wy*8640 + (wx % 1600)*3 (copy 2 at +4800 if local_x < 1280!)
        moveq   #0,d2
        divu.l  #RING_W,d2:d0           ; d2 = local_x (0..1599)
        mulu.l  #3,d2
        move.l  4(a0),d3                ; wy
        mulu.l  #LVL_BG_PITCH,d3
        move.l  Bg2xPtr,a4
        add.l   d3,a4
        add.l   d2,a4
        ; Blit 32x32x3 (96 bytes = 24 longs per row!)
        movem.l d4-d7/a0,-(sp)
        moveq   #31,d5
        cmp.l   #3840,d2
        bge.s   .ta_row1
.ta_row:move.l  a4,a1
        move.l  a4,a2
        add.l   #RING_BYTES,a2
        moveq   #23,d6
.ta_lw: move.l  (a3)+,d0
        move.l  d0,(a1)+
        move.l  d0,(a2)+
        dbra    d6,.ta_lw
        add.l   #LVL_BG_PITCH,a4
        dbra    d5,.ta_row
        bra.s   .ta_rdone
.ta_row1:
        move.l  a4,a1
        moveq   #23,d6
.ta_lw1:move.l  (a3)+,(a1)+
        dbra    d6,.ta_lw1
        add.l   #LVL_BG_PITCH,a4
        dbra    d5,.ta_row1
.ta_rdone:
        movem.l (sp)+,d4-d7/a0
.ta_nxt:
        add.l   #12,a0
        addq.l  #1,d4
        dbra    d7,.ta_lp
.ta_done:
        movem.l (sp)+,d2-d7/a2-a5
        rts

; ----------------------------------------------------------------------------
; _TileLoadBackdrop - Load RAM:backdrop.raw (2560x720x3 [orig|flip]) into
;   3840x720 Bg2xPtr ([orig|flip|orig] -> mathematically 0-seam scroll!)
;   a6 = DosBase
;   Returns d0 = 1 if loaded, 0 if not found
; ----------------------------------------------------------------------------
_TileLoadBackdrop:
        movem.l d2-d7/a2-a5,-(sp)
        clr.l   HasBackdrop
        lea     bg_name(pc),a0
        move.l  a0,d1
        move.l  #MODE_OLDFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4                   ; FH
        beq     .fail

        move.l  Bg2xPtr,a2              ; 3840*3 = 11520 bytes per row
        moveq   #0,d5                   ; row 0..719
.row:   move.l  d4,d1
        move.l  a2,d2                   ; read 7680 bytes ([orig | flip]) into +0..+7679
        move.l  #7680,d3
        jsr     _LVORead(a6)
        cmp.l   #7680,d0
        bne.s   .close_fail

        ; Mirror-repeat orig (3840 bytes) into +7680..+11519 using MOVE16
        move.l  a2,a0                   ; src = orig (+0)
        move.l  a2,a1
        add.l   #7680,a1                ; dst = orig copy 2 (+7680)
        move.l  #240-1,d6
.cp:    move16  (a0)+,(a1)+
        dbra    d6,.cp

        add.l   #11520,a2
        addq.l  #1,d5
        cmp.l   #720,d5
        blt.s   .row

        move.l  d4,d1
        jsr     _LVOClose(a6)
        move.l  #1,HasBackdrop
        moveq   #1,d0
        movem.l (sp)+,d2-d7/a2-a5
        rts
.close_fail:
        move.l  d4,d1
        jsr     _LVOClose(a6)
.fail:  moveq   #0,d0
        movem.l (sp)+,d2-d7/a2-a5
        rts

; ----------------------------------------------------------------------------
; _TileScroll24 - Stream newly exposed edge tiles when camera crosses 16px grid
;   d0 = cam_x (pixels), d1 = cam_y (pixels)
; ----------------------------------------------------------------------------
_TileScroll24:
        tst.l   HasBackdrop(pc)
        beq.s   .do_scroll
        rts
.do_scroll:
        movem.l d2-d7/a2-a3,-(sp)
        lsr.l   #4,d0                   ; new_tx
        lsr.l   #4,d1                   ; new_ty
        move.l  d0,d4                   ; save new_tx
        move.l  d1,d5                   ; save new_ty

        ; Horizontal scroll?
        move.l  OldTX(pc),d6
        cmp.l   d6,d4
        beq.s   .chk_y
        bgt.s   .right
        ; Scrolled left: draw column new_tx
        move.l  d4,d2
        bra.s   .col
.right: ; Scrolled right: draw column new_tx + 79
        move.l  d4,d2
        add.l   #SCR_TW-1,d2
.col:   moveq   #SCR_TH-1,d7
        move.l  d5,d3
.cl:    move.l  d2,d0
        move.l  d3,d1
        bsr     draw_tile_2x2
        addq.l  #1,d3
        dbra    d7,.cl
        move.l  d4,OldTX

.chk_y:
        move.l  OldTY(pc),d6
        cmp.l   d6,d5
        beq.s   .done
        bgt.s   .down
        ; Scrolled up: draw row new_ty
        move.l  d5,d3
        bra.s   .row
.down:  ; Scrolled down: draw row new_ty + 44
        move.l  d5,d3
        add.l   #SCR_TH-1,d3
.row:   moveq   #SCR_TW-1,d7
        move.l  d4,d2
.rl:    move.l  d2,d0
        move.l  d3,d1
        bsr     draw_tile_2x2
        addq.l  #1,d2
        dbra    d7,.rl
        move.l  d5,OldTY

.done:  movem.l (sp)+,d2-d7/a2-a3
        rts

; ----------------------------------------------------------------------------
; draw_tile_2x2 - Draw tile at map (d0=map_tx, d1=map_ty) into all 4 quadrants
;   Uses 3 x MOVE16 per row (48 bytes = 16 px @ 24-bit, 16-byte aligned!)
; ----------------------------------------------------------------------------
draw_tile_2x2:
        movem.l d0-d5/a0-a3,-(sp)
        ; Clamp/wrap map coords
        move.l  MapW(pc),d4
        moveq   #0,d2
        divu.l  d4,d2:d0                ; d2 = map_tx % MapW
        move.l  MapH(pc),d4
        moveq   #0,d3
        divu.l  d4,d3:d1                ; d3 = map_ty % MapH
        move.l  d3,d1                   ; save wrapped map_ty in d1!

        ; Lookup tile ID in MapPtr[d3 * MapW + d2]
        mulu.l  MapW(pc),d3
        add.l   d2,d3
        move.l  MapPtr(pc),a0
        moveq   #0,d4
        move.b  (a0,d3.l),d4
        mulu.l  #TILE_BYTES,d4
        move.l  TileSetPtr(pc),a0
        add.l   d4,a0                   ; a0 = tile pixel data (768 bytes)

        ; Compute quadrant 0 coords: qx = (map_tx%MapW) % 80, qy = (map_ty%MapH) % 45
        move.l  d2,d0
        move.l  #SCR_TW,d4
        moveq   #0,d2
        divu.l  d4,d2:d0                ; d2 = qx (0..79)
        move.l  #SCR_TH,d4
        moveq   #0,d3
        divu.l  d4,d3:d1                ; d3 = qy (0..44)

        mulu.l  #48,d2                  ; x_bytes = qx * 48
        mulu.l  #16*BG_PITCH,d3         ; y_bytes = qy * 16 * 7680
        add.l   d2,d3
        move.l  Bg2xPtr,a1
        add.l   d3,a1                   ; Q0 (top-left)
        lea     QUAD_X_OFF(a1),a2       ; Q1 (top-right)
        move.l  a1,a3
        add.l   #QUAD_Y_OFF,a3          ; Q2 (bottom-left)
        ; Q3 = QUAD_X_OFF(a3)

        move.l  #BG_PITCH-48,d4
        moveq   #15,d5
.row:
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        move16  (a0)+,(a1)+
        sub.l   #48,a0
        move16  (a0)+,(a2)+
        move16  (a0)+,(a2)+
        move16  (a0)+,(a2)+
        sub.l   #48,a0
        move16  (a0)+,(a3)+
        move16  (a0)+,(a3)+
        move16  (a0)+,(a3)+
        sub.l   #48,a0
        add.l   #QUAD_X_OFF-48,a3
        move16  (a0)+,(a3)+
        move16  (a0)+,(a3)+
        move16  (a0)+,(a3)+
        sub.l   #QUAD_X_OFF,a3
        add.l   d4,a1
        add.l   d4,a2
        add.l   d4,a3
        dbra    d5,.row

        movem.l (sp)+,d0-d5/a0-a3
        rts

; ----------------------------------------------------------------------------
; _TileIsSolid - Check if world pixel (d0=x, d1=y) hits a solid tile (ID >= 4)
;   Returns d0 = 1 if solid, 0 if passable
; ----------------------------------------------------------------------------
_TileIsSolid:
        tst.l   HasParallax(pc)
        beq.s   .tis_old
        bra     _ParallaxIsSolid
.tis_old:
        movem.l d2-d3/a0,-(sp)
        tst.l   d0
        blt.s   .free
        tst.l   d1
        blt.s   .free
        lsr.l   #4,d0                   ; tx = x >> 4
        lsr.l   #4,d1                   ; ty = y >> 4
        moveq   #0,d2
        divu.l  MapW(pc),d2:d0          ; d2 = tx % MapW
        moveq   #0,d3
        divu.l  MapH(pc),d3:d1          ; d3 = ty % MapH
        mulu.l  MapW(pc),d3
        add.l   d2,d3
        move.l  MapPtr(pc),a0
        move.b  (a0,d3.l),d4
        cmp.b   #32,d4
        blo.s   .free
        cmp.b   #55,d4
        bhi.s   .free
.solid: moveq   #1,d0
        movem.l (sp)+,d2-d3/a0
        rts
.free:  moveq   #0,d0
        movem.l (sp)+,d2-d3/a0
        rts

; ----------------------------------------------------------------------------
; _TileDamage - Destroy tile at world pixel (d0=x, d1=y) if destructible (4..5)
;   Updates MapPtr to 0 and redraws all 4 quadrants in 2x2 BG immediately!
;   Returns d0 = 1 if tile was destroyed, 0 otherwise
; ----------------------------------------------------------------------------
_TileDamage:
        movem.l d2-d5/a0,-(sp)
        tst.l   d0
        blt.s   .no
        tst.l   d1
        blt.s   .no
        lsr.l   #4,d0                   ; tx
        lsr.l   #4,d1                   ; ty
        moveq   #0,d2
        divu.l  MapW(pc),d2:d0          ; d2 = tx % MapW
        moveq   #0,d3
        divu.l  MapH(pc),d3:d1          ; d3 = ty % MapH
        mulu.l  MapW(pc),d3
        add.l   d2,d3
        move.l  MapPtr(pc),a0
        move.b  (a0,d3.l),d4
        cmp.b   #52,d4
        blo.s   .no
        cmp.b   #55,d4
        bhi.s   .no
        ; Destructible bio-pod (52..55)! Reveal seamless cavern tile (tx&7) + ((ty&3)<<3)
        movem.l d0-d1,-(sp)
        move.l  d3,d1
        sub.l   d2,d1
        moveq   #0,d5
        divu.l  MapW(pc),d5:d1          ; d1 = ty % MapH
        move.l  d2,d4
        and.l   #7,d4
        move.l  d1,d5
        and.l   #3,d5
        lsl.l   #3,d5
        add.l   d5,d4
        move.b  d4,(a0,d3.l)
        tst.l   HasBackdrop(pc)
        bne.s   .skip_redraw
        move.l  d2,d0
        bsr     draw_tile_2x2
.skip_redraw:
        movem.l (sp)+,d0-d1
        addq.l  #1,TilesBroken
        moveq   #1,d0
        movem.l (sp)+,d2-d5/a0
        rts
.no:    moveq   #0,d0
        movem.l (sp)+,d2-d5/a0
        rts

        xdef    TilesBroken
TilesBroken: dc.l 0
HasBackdrop: dc.l 0
bg_name:     dc.b "RAM:backdrop.raw",0
        even

TileSetPtr: dc.l 0
MapPtr:     dc.l 0
MapW:       dc.l 0
MapH:       dc.l 0
OldTX:      dc.l 0
OldTY:      dc.l 0
