r"""
export_stage2_full_prx2.py - Stitch Stage 2's 4 matched Nano Banana scenes into ONE
continuous PRX2 panoramic map with 192px smooth cosine crossfades & PRX2 tile animations:
  Zone 1 (Tech-Bunker) -> 192px crossfade -> Zone 2 (Hybrid) -> 192px crossfade
  -> Zone 3 (Organic Hive) -> 192px crossfade -> Boss Arena (Fixed Xenomorph Boss)

Also saves assets/stage2_panorama_preview.jpg (quick visual check of the full progression).
"""
import os
import struct
import numpy as np
from PIL import Image

PROJ = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter"
ART = r"C:\Users\Papa\.gemini\antigravity\brain\341025c7-003c-4728-a9e8-f3e519e92689"

ZONES = [
    ("z1_tech",    os.path.join(ART, "stage2_zone1_clean_corridor_1798480298268.jpg")),
    ("z2_hybrid",  os.path.join(ART, "stage2_zone2_hybrid_corridor_1798480301838.jpg")),
    ("z3_organic", os.path.join(ART, "stage2_zone3_hive_corridor_1798480307070.jpg")),
    ("z4_boss",    os.path.join(ART, "stage2_boss_arena_clean_1798467324217.jpg")),
]

OUT_PRX = os.path.join(PROJ, "assets", "parallax2.bin")
OUT_PAN = os.path.join(PROJ, "assets", "stage2_panorama_preview.jpg")
OUT_BOSS_JPG = os.path.join(PROJ, "assets", "stage2_boss_arena.jpg")

TILE = 16
PANEL_W = 1280
PANEL_H = 720
XFADE = 192  # 12 tiles smooth cosine crossfade between every zone!


def align16(b):
    rem = len(b) & 15
    return b if rem == 0 else b + b"\x00" * (16 - rem)


def stitch_zones(imgs, xfade=XFADE):
    """Smoothly stitch N (720x1280x3) float32 panels with cosine crossfades."""
    n = len(imgs)
    total_w = n * PANEL_W - (n - 1) * xfade
    assert total_w % TILE == 0, f"total_w={total_w} must be multiple of {TILE}"
    out = np.zeros((PANEL_H, total_w, 3), dtype=np.float32)

    t = np.linspace(0.0, 1.0, xfade, dtype=np.float32)
    w_in = 0.5 * (1.0 - np.cos(np.pi * t))[None, :, None]   # 0 -> 1
    w_out = 1.0 - w_in                                        # 1 -> 0

    cur_x = 0
    for i, img in enumerate(imgs):
        if i == 0:
            out[:, :PANEL_W, :] = img
            cur_x = PANEL_W
        else:
            xs = cur_x - xfade
            out[:, xs:cur_x, :] = out[:, xs:cur_x, :] * w_out + img[:, :xfade, :] * w_in
            out[:, cur_x:xs + PANEL_W, :] = img[:, xfade:, :]
            cur_x = xs + PANEL_W

    # Guarantee zero accidental #FF00FF inside opaque panoramic map
    u8 = np.clip(np.rint(out), 0, 255).astype(np.uint8)
    k = (u8[:, :, 0] == 255) & (u8[:, :, 1] == 0) & (u8[:, :, 2] == 255)
    u8[k] = (254, 0, 254)
    return u8


def make_smoke_frames(tile_u8, density, dir_sign, n_frames, strength):
    """Create smooth billowing/drifting steam frames using a seamless 2D wave inside the tile.
    - dir_sign: -1 = rising from floor vents, +1 = venting downward from ceiling
    - n_frames: 12 for thick foreground steam (loop12), 8 for medium/bg mist (pingpong14)
    - strength: modulates amplitude based on density & foreground/background depth
    """
    base = tile_u8.astype(np.float32)
    r, g, b = base[:, :, 0], base[:, :, 1], base[:, :, 2]
    lum = (r + g + b) / 3.0
    sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
    # Only affect cool/neutral steam & mist pixels (never touch warm amber egg-sacs or dark steel!)
    steam_mask = np.clip((lum - 92.0) / 70.0, 0.0, 1.0) * np.clip((48.0 - sat) / 28.0, 0.0, 1.0)
    steam_mask *= np.clip((b - r + 14.0) / 24.0, 0.0, 1.0)

    yy, xx = np.mgrid[0:TILE, 0:TILE].astype(np.float32)
    steam_tint = np.array([205.0, 224.0, 236.0], dtype=np.float32)
    frames = []
    for i in range(n_frames):
        phase = (2.0 * np.pi * i) / float(n_frames)
        # Seamless scrolling wispy wave + gentle curl
        w1 = np.sin((yy * 0.42) - dir_sign * phase + 0.55 * np.sin(xx * 0.35 + phase * 0.5))
        w2 = 0.5 * np.cos((yy * 0.25) - dir_sign * phase * 2.0 + xx * 0.28)
        wave = (w1 + w2) / 1.5  # -1..+1
        delta = steam_mask * wave * strength * density
        # Blend softly toward cool bright steam or slightly thinner mist
        fr = base + delta[:, :, None] * (steam_tint[None, None, :] - base * 0.35) * 0.55
        u8 = np.clip(np.rint(fr), 0, 255).astype(np.uint8)
        k = (u8[:, :, 0] == 255) & (u8[:, :, 1] == 0) & (u8[:, :, 2] == 255)
        u8[k] = (254, 0, 254)
        frames.append(u8)
    return frames


def make_pulse_frames(tile_u8, boost_rgb, n_frames=8, lum_lo=90.0, lum_hi=90.0):
    base = tile_u8.astype(np.float32)
    lum = base.mean(axis=2, keepdims=True)
    mask = np.clip((lum - lum_lo) / lum_hi, 0.0, 1.0)
    boost = np.array(boost_rgb, dtype=np.float32)
    frames = []
    for i in range(n_frames):
        s = i / float(n_frames - 1)  # 0..1
        fr = base + mask * (boost * (s - 0.35))
        u8 = np.clip(np.rint(fr), 0, 255).astype(np.uint8)
        k = (u8[:, :, 0] == 255) & (u8[:, :, 1] == 0) & (u8[:, :, 2] == 255)
        u8[k] = (254, 0, 254)
        frames.append(u8)
    return frames


def main():
    print("=== export_stage2_full_prx2.py (4-Stage Tech -> Hybrid -> Organic -> Boss) ===")
    panels = []
    for name, path in ZONES:
        im = Image.open(path).convert("RGB").resize((PANEL_W, PANEL_H), Image.LANCZOS)
        panels.append(np.array(im, dtype=np.float32))
        print(f"  Loaded {name}: {os.path.basename(path)}")

    # Save crisp 1280x720 Boss Arena JPEG as well
    Image.fromarray(np.clip(np.rint(panels[-1]), 0, 255).astype(np.uint8)).save(
        OUT_BOSS_JPG, format="JPEG", quality=93, optimize=True
    )

    pano = stitch_zones(panels, xfade=XFADE)
    H, W, _ = pano.shape
    cols, rows = W // TILE, H // TILE
    print(f"  Stitched panorama: {W}x{H} ({cols}x{rows} tiles, {cols*rows} slots, XFADE={XFADE}px)")

    # Save compact visual overview JPEG of the full progression
    Image.fromarray(pano).resize((W // 2, H // 2), Image.LANCZOS).save(
        OUT_PAN, format="JPEG", quality=88, optimize=True
    )
    print(f"  Wrote overview: {OUT_PAN} ({os.path.getsize(OUT_PAN)//1024} KB)")

    # Register exact 16x16 opaque tiles (fast path!) + subtle animations
    # Use light rounding/quantization ONLY on duplicate search if needed, keeping crisp original pixels
    op_list = []
    op_dict = {}
    def register_tile(t):
        rb = t.tobytes()
        idx = op_dict.get(rb)
        if idx is None:
            idx = len(op_list)
            op_dict[rb] = idx
            op_list.append(rb)
        return 1 + idx  # 1-based opaque ID

    map_ids = []
    anim_entries = []
    n_cyan = n_amber = 0
    n_smoke_fg = n_smoke_mid = n_smoke_bg = 0
    MAX_SMOKE_ANIMS = 260  # Hard cap for A6000 50 Hz budget (staggered 1/3 per frame!)

    # Collect candidate smoke tiles with (priority_score, slot_off, tx, ty, t, density, tier)
    smoke_candidates = []

    for ty in range(rows):
        for tx in range(cols):
            t = pano[ty*TILE:(ty+1)*TILE, tx*TILE:(tx+1)*TILE]
            tid = register_tile(t)
            map_ids.append(tid)

            # Classify tile for living PRX2 animations
            r = t[:, :, 0].astype(np.int16)
            g = t[:, :, 1].astype(np.int16)
            b = t[:, :, 2].astype(np.int16)
            slot_off = (ty * cols + tx) * 2

            # 1) Glowing cyan/blue tech LEDs (Zone 1 & Zone 2)
            cyan_px = ((b > 145) & (g > 115) & (b > r + 40)).sum()
            if cyan_px >= 6:
                frs = make_pulse_frames(t, (10, 58, 86), 8, 95.0, 90.0)
                fids = [register_tile(fr) for fr in frs]
                anim_entries.append((slot_off, (tx + ty) % 3, 0, 5, (tx * 3) % 14, fids))
                n_cyan += 1
                continue

            # 2) Glowing amber-orange egg-sacs & chest/furnace cores (Zone 2, Zone 3, Boss Arena)
            amber_px = ((r > 185) & (g > 105) & (r > b + 75)).sum()
            if amber_px >= 10:
                frs = make_pulse_frames(t, (52, 28, 4), 8, 95.0, 95.0)
                fids = [register_tile(fr) for fr in frs]
                anim_entries.append((slot_off, (tx + ty) % 3, 0, 6, (tx * 5 + ty) % 14, fids))
                n_amber += 1
                continue

            # 3) Density- & depth-ranked smoke/steam/mist candidate scoring
            lum = (r + g + b) / 3.0
            sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
            is_cool = (b >= r - 6) & (sat < 44)
            thick_px = int(((lum > 142) & is_cool).sum())
            mid_px   = int(((lum > 112) & is_cool).sum())
            if mid_px < 48:
                continue
            # Foreground plumes sit near ceiling vents (ty=5..15) or floor grates (ty=28..40)
            is_fg_band = (5 <= ty <= 15) or (28 <= ty <= 40)
            density = min(1.0, (thick_px * 1.4 + (mid_px - thick_px) * 0.5) / 180.0)
            if thick_px >= 64 and is_fg_band:
                tier = "fg"      # Thick foreground plume -> 12-frame loop12, fast cadence!
                score = 300.0 + thick_px + density * 100.0
            elif mid_px >= 110 or (thick_px >= 32 and is_fg_band):
                tier = "mid"     # Medium billowing smoke -> 8-frame pingpong14, medium cadence
                score = 150.0 + mid_px * 0.5 + thick_px
            else:
                tier = "bg"      # Thin deep background mist -> 8-frame slow shimmer, every other tile
                if ((tx + ty) % 2) != 0:
                    continue
                score = mid_px * 0.4 + thick_px
            smoke_candidates.append((score, slot_off, tx, ty, t, density, tier))

    # Pick highest-priority smoke tiles within the A6000 time budget
    smoke_candidates.sort(key=lambda x: -x[0])
    for score, slot_off, tx, ty, t, density, tier in smoke_candidates[:MAX_SMOKE_ANIMS]:
        dir_sign = 1.0 if ty < 22 else -1.0  # ceiling vents DOWN, floor grates rise UP!
        if tier == "fg":
            # Thick foreground smoke: 12 frames (loop12, mode=1), fastest smooth cadence!
            frs = make_smoke_frames(t, max(0.75, density), dir_sign, n_frames=12, strength=0.68)
            fids = [register_tile(fr) for fr in frs]
            anim_entries.append((slot_off, (tx + ty) % 3, 1, 3, (tx * 3 + ty) % 12, fids))
            n_smoke_fg += 1
        elif tier == "mid":
            # Medium smoke: 8 unique frames (pingpong14, mode=0), medium cadence
            frs = make_smoke_frames(t, max(0.45, density), dir_sign, n_frames=8, strength=0.45)
            fids = [register_tile(fr) for fr in frs]
            anim_entries.append((slot_off, (tx + ty) % 3, 0, 5, (tx * 5 + ty) % 14, fids))
            n_smoke_mid += 1
        else:
            # Thin background haze: 8 unique frames (pingpong14, mode=0), slow calm cadence
            frs = make_smoke_frames(t, max(0.25, density), dir_sign, n_frames=8, strength=0.28)
            fids = [register_tile(fr) for fr in frs]
            anim_entries.append((slot_off, (tx + ty) % 3, 0, 9, (tx * 2 + ty * 3) % 14, fids))
            n_smoke_bg += 1

    num_op = len(op_list)
    total_tiles = 1 + num_op
    assert total_tiles < 65536, f"Too many tiles: {total_tiles}"

    maps_bytes = align16(struct.pack(f">{len(map_ids)}H", *map_ids))
    anims_buf = bytearray()
    for slot_off, sph, mode, cad, ph, fids in anim_entries:
        while len(fids) < 12:
            fids.append(fids[0])
        anims_buf += struct.pack(">IBBBB12H", slot_off, sph, mode, cad, ph, *fids)
    anims_bytes = align16(bytes(anims_buf))

    tiles_buf = bytearray(768)  # slot 0 = empty skip
    for b in op_list:
        tiles_buf += b

    off_maps = 64
    off_anims = off_maps + len(maps_bytes)
    off_tiles = off_anims + len(anims_bytes)

    header = struct.pack(
        ">4s12H3I24x",
        b"PRX2",
        total_tiles, num_op,
        cols, rows,   # full 284x45 continuous panorama in layer0!
        0, 0,         # no separate ceil
        0, 0,         # no separate floor
        0, 0,         # no separate pillars
        0, len(anim_entries),
        off_maps, off_anims, off_tiles,
    )
    with open(OUT_PRX, "wb") as f:
        f.write(header)
        f.write(maps_bytes)
        f.write(anims_bytes)
        f.write(tiles_buf)

    sz = os.path.getsize(OUT_PRX)
    per_frame = (len(anim_entries) + 2) // 3
    print(f"Wrote {OUT_PRX}: {sz/1048576:.2f} MiB ({sz:,} bytes)")
    print(f"  TotalTiles: {total_tiles} (100% opaque fast path!)")
    print(f"  Anims:      {len(anim_entries)} total (~{per_frame} checks/frame @ 3-phase stagger!)")
    print(f"              cyan_led={n_cyan}, amber_egg={n_amber}")
    print(f"              smoke_fg(12f,cad=3)={n_smoke_fg}, smoke_mid(8f,cad=5)={n_smoke_mid}, smoke_bg(8f,cad=9)={n_smoke_bg}")
    print(f"              candidates_found={len(smoke_candidates)}, budget_cap={MAX_SMOKE_ANIMS}")


if __name__ == "__main__":
    main()
