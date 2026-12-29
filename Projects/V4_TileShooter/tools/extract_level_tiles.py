"""
extract_level_tiles.py - Modular Multi-Size Tile Extractor for V4_TileShooter (v3 with Nano Banana Bridges!)
Features:
  - Uses ALL 5 cohesive Nano Banana 3 sector artworks (20 unique 320x960 columns)
  - Uses ALL 4 bespoke Nano Banana 3 bridge transition columns (0->3, 3->1, 1->4, 4->2)
    so EVERY sector change across the entire 21,120 x 960 px world is organically connected!
  - Generates assets/level1_anim.bin: ~10% screen coverage of subtle animated 32x32 tiles
    (4 frames each) designed for 3-phase staggered updates (1/3 per frame in _TileAnimateLevel1).
Outputs:
  - assets/level1_tiles.bin  (compact deduplicated tile library: 24 unique 320x960 cols)
  - assets/level1_map.bin    (1320 x 60 base grid + hero placements)
  - assets/level1_anim.bin   (animated 32x32 tile frames + world placements)
"""
import os
import struct
import numpy as np
from PIL import Image

ART_DIR = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33"
OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
PREVIEW = os.path.join(ART_DIR, "scratch", "level1_preview_v3.png")
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(os.path.dirname(PREVIEW), exist_ok=True)

KEY = np.array([255, 0, 255], dtype=np.uint8)

MAP_W = 1320
MAP_H = 60
WORLD_W = MAP_W * 16  # 21,120 px
WORLD_H = MAP_H * 16  # 960 px

FLAG_NONE = 0
FLAG_SOLID = 1
FLAG_DESTRUCTIBLE = 2
FLAG_COLORKEY = 4
FLAG_FLIPX = 8
FLAG_BLEND_L = 16


def is_magenta(rgb):
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    return (r > 155) & (b > 155) & (g < 105) & ((r - g) > 85) & ((b - g) > 85)


def load_sector(path, target_w=1280, target_h=960):
    img = Image.open(path).convert("RGB").resize((target_w, target_h), Image.LANCZOS)
    return np.array(img, dtype=np.uint8)


def make_wreck_tile(boss_path, target_w=320, target_h=224):
    img = Image.open(boss_path).convert("RGB")
    arr = np.array(img, dtype=np.uint8)
    mag = is_magenta(arr)
    fg = ~mag
    ys, xs = np.where(fg)
    sub = arr[ys.min():ys.max()+1, xs.min():xs.max()+1].copy()
    sub_mag = is_magenta(sub)

    rgba = np.zeros((sub.shape[0], sub.shape[1], 4), dtype=np.uint8)
    rgba[:, :, :3] = sub
    rgba[:, :, 3] = np.where(sub_mag, 0, 255).astype(np.uint8)

    pil = Image.fromarray(rgba, "RGBA").rotate(-68, expand=True, resample=Image.BICUBIC)
    pw, ph = pil.size
    scale = min((target_w - 8) / pw, (target_h - 8) / ph)
    nw, nh = max(1, int(round(pw * scale))), max(1, int(round(ph * scale)))
    pil = pil.resize((nw, nh), Image.LANCZOS)

    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    canvas.paste(pil, ((target_w - nw) // 2, target_h - nh))
    out = np.array(canvas, dtype=np.uint8)
    rgb = out[:, :, :3].astype(np.float32)
    alpha = out[:, :, 3]
    bg = alpha < 160

    gray = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]
    rgb[:, :, 0] = (rgb[:, :, 0] * 0.42 + gray * 0.22) * 0.58
    rgb[:, :, 1] = (rgb[:, :, 1] * 0.42 + gray * 0.26) * 0.62
    rgb[:, :, 2] = (rgb[:, :, 2] * 0.46 + gray * 0.30) * 0.68
    hot = (~bg) & (out[:, :, 0] > 210) & (out[:, :, 1] > 110) & (out[:, :, 2] < 100)
    rgb[hot, 0] = np.clip(rgb[hot, 0] + 85, 0, 255)
    rgb[hot, 1] = np.clip(rgb[hot, 1] + 28, 0, 255)

    res = np.clip(rgb, 0, 255).astype(np.uint8)
    res[bg] = KEY
    acc = (~bg) & (res[:, :, 0] == 255) & (res[:, :, 1] == 0) & (res[:, :, 2] == 255)
    res[acc, 1] = 4
    return res


def normalize_sectors(sectors):
    ref = sectors[0].astype(np.float32)
    ref_mean = ref.mean(axis=(0, 1))
    ref_std = ref.std(axis=(0, 1)) + 1e-5
    out = [sectors[0]]
    for si in range(1, len(sectors)):
        s = sectors[si].astype(np.float32)
        s_mean = s.mean(axis=(0, 1))
        s_std = s.std(axis=(0, 1)) + 1e-5
        matched = (s - s_mean) * (ref_std / s_std) + ref_mean
        blended = np.clip(0.80 * matched + 0.20 * s, 0, 255).astype(np.uint8)
        print(f"Sector {si} mean RGB before={np.round(s_mean,1)} -> after={np.round(blended.mean(axis=(0,1)),1)} (ref={np.round(ref_mean,1)})")
        out.append(blended)
    return out


def extract_bridge_col(bridge_path, left_col, right_col):
    """Extract the bespoke middle 320x960 column from a Nano Banana bridge artwork and feather 20px edges."""
    img = load_sector(bridge_path, 1280, 960).astype(np.float32)
    mid = img[:, 480:800].copy()
    # Gentle 20px color-continuity feather at both outer edges so pixel boundaries match 100%!
    cf = 20
    t = (0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, cf, dtype=np.float32)))[None, :, None]
    l_ref = left_col[:, -cf:].astype(np.float32)
    r_ref = right_col[:, :cf].astype(np.float32)
    mid[:, :cf] = l_ref * (1.0 - t) + mid[:, :cf] * t
    mid[:, -cf:] = mid[:, -cf:] * (1.0 - t) + r_ref * t
    return np.clip(mid, 0, 255).astype(np.uint8)


def make_biopod(sec0):
    bp = sec0[64:128, 320:384].copy().astype(np.float32)
    yy, xx = np.mgrid[0:64, 0:64].astype(np.float32)
    dx = (xx - 31.5) / 26.0
    dy = (yy - 31.5) / 24.0
    ang = np.arctan2(dy, dx)
    rad = np.sqrt(dx * dx + dy * dy) / (1.0 + 0.08 * np.sin(ang * 5.0))
    inside = rad <= 1.0
    rim = inside & (rad > 0.80)
    glow = np.exp(-(rad * rad) * 2.2)
    bp[:, :, 0] = np.clip(bp[:, :, 0] * 0.55 + 225.0 * glow, 0, 255)
    bp[:, :, 1] = np.clip(bp[:, :, 1] * 0.45 + 145.0 * (glow ** 1.35), 0, 255)
    bp[:, :, 2] = np.clip(bp[:, :, 2] * 0.35 + 45.0 * (glow ** 2.4), 0, 255)
    bp[rim, 0] = np.clip(bp[rim, 0] * 0.45 + 28.0, 0, 255)
    bp[rim, 1] = np.clip(bp[rim, 1] * 0.38 + 16.0, 0, 255)
    bp[rim, 2] = np.clip(bp[rim, 2] * 0.38 + 14.0, 0, 255)
    bp_u8 = bp.astype(np.uint8)
    bp_u8[~inside] = KEY
    acc = inside & (bp_u8[:, :, 0] == 255) & (bp_u8[:, :, 1] == 0) & (bp_u8[:, :, 2] == 255)
    bp_u8[acc, 1] = 4
    return bp_u8


def build_anim_frames_32(base_patch, kind, seed):
    yy, xx = np.mgrid[0:32, 0:32].astype(np.float32)
    dx = (xx - 15.5) / 14.0
    dy = (yy - 15.5) / 14.0
    r2 = dx * dx + dy * dy
    rad_mask = np.exp(-r2 * 2.4)
    core_mask = np.exp(-r2 * 7.5)
    frames = []
    base = base_patch.astype(np.float32)
    phases = [0.0, 0.55, 1.0, 0.45]
    for fi in range(4):
        p = phases[(fi + seed) & 3]
        f = base.copy()
        if kind == 0:
            f[:, :, 0] += rad_mask * (45.0 * p + 12.0)
            f[:, :, 1] += rad_mask * (22.0 * p + 4.0)
            f[:, :, 2] += rad_mask * (4.0 * p)
        elif kind == 1:
            shift_y = (fi * 6) % 32
            w = np.exp(-(((yy - shift_y) % 32 - 16.0) / 8.0) ** 2) * np.exp(-dx * dx * 1.8)
            f[:, :, 0] += w * 18.0
            f[:, :, 1] += w * 32.0
            f[:, :, 2] += w * 38.0
        elif kind == 2:
            on = 1.0 if ((fi + seed) & 3) in (0, 1) else 0.15
            f[:, :, 0] += core_mask * (135.0 * on) + rad_mask * (28.0 * on)
            f[:, :, 1] += core_mask * (48.0 * on) + rad_mask * (8.0 * on)
            f[:, :, 2] += core_mask * (12.0 * on)
        else:
            sp = 1.0 if ((fi + seed) & 3) == 2 else (0.35 if ((fi + seed) & 3) == 1 else 0.08)
            f[:, :, 0] += core_mask * (55.0 * sp)
            f[:, :, 1] += core_mask * (115.0 * sp) + rad_mask * (20.0 * sp)
            f[:, :, 2] += core_mask * (165.0 * sp) + rad_mask * (32.0 * sp)
        frames.append(np.clip(f, 0, 255).astype(np.uint8))
    return frames


def extract_and_build(sector_paths, bridge_paths, boss_wreck_img):
    raw_sectors = [load_sector(p, 1280, 960) for p in sector_paths]
    sectors = normalize_sectors(raw_sectors)
    tiles = []

    # 1) 64 base 16x16 tiles
    base_patch = sectors[0][352:480, 320:448]
    for ty in range(8):
        for tx in range(8):
            tiles.append((16, 16, FLAG_NONE, base_patch[ty*16:(ty+1)*16, tx*16:(tx+1)*16].copy()))
    base_count = len(tiles)

    # 2) Organic Bio-Pod (64x64, colorkey)
    bp_u8 = make_biopod(sectors[0])
    biopod_tid = len(tiles)
    tiles.append((64, 64, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY, bp_u8))

    # 3) Defeated Boss Wreck (320x224, colorkey)
    wreck_tid = len(tiles)
    tiles.append((boss_wreck_img.shape[1], boss_wreck_img.shape[0], FLAG_COLORKEY, boss_wreck_img))

    # 4) 20 unique brightness-normalized 320x960 columns (5 sectors x 4 cols)
    col_tids = []
    col_arrays = []
    for si, sec in enumerate(sectors):
        for c_idx in range(4):
            cx = c_idx * 320
            col_arr = sec[:, cx:cx+320].copy()
            tid = len(tiles)
            tiles.append((320, 960, FLAG_NONE, col_arr))
            col_tids.append(tid)
            col_arrays.append(col_arr)

    # 5) 4 bespoke Nano Banana 320x960 Bridge columns!
    bridge_defs = [
        ("0_to_3", 0, 3),
        ("3_to_1", 3, 1),
        ("1_to_4", 1, 4),
        ("4_to_2", 4, 2),
    ]
    bridge_tids = {}
    for key, sa, sb in bridge_defs:
        left_col = col_arrays[sa * 4 + 3]
        right_col = col_arrays[sb * 4 + 0]
        bcol = extract_bridge_col(bridge_paths[key], left_col, right_col)
        tid = len(tiles)
        tiles.append((320, 960, FLAG_NONE, bcol))
        bridge_tids[key] = tid
        col_arrays.append(bcol)

    # 6) Build SEAMLESS 66-column Level 1 sequence: EVERY sector transition uses its bespoke Nano Banana bridge!
    #    Cycle: 0(0..3) -> B(0->3) -> 3(0..3) -> B(3->1) -> 1(0..3) -> B(1->4) -> 4(0..3) -> B(4->2) -> 2(0..3)
    def sec_block(s):
        return [(col_tids[s*4 + c], FLAG_NONE) for c in range(4)]

    cycle = (
        sec_block(0) + [(bridge_tids["0_to_3"], FLAG_NONE)]
        + sec_block(3) + [(bridge_tids["3_to_1"], FLAG_NONE)]
        + sec_block(1) + [(bridge_tids["1_to_4"], FLAG_NONE)]
        + sec_block(4) + [(bridge_tids["4_to_2"], FLAG_NONE)]
        + sec_block(2)
    )
    # 24 cols per cycle; repeat with soft crossfade only on the 2->0 loop wrap!
    plan = []
    while len(plan) < 66:
        if plan:
            # Wrap from end of sector 2 back to start of sector 0 with 64px crossfade
            first_tid, _ = cycle[0]
            plan.append((first_tid, FLAG_BLEND_L))
            for item in cycle[1:]:
                if len(plan) < 66:
                    plan.append(item)
        else:
            for item in cycle:
                if len(plan) < 66:
                    plan.append(item)

    # 7) Generate ONLY true glowing amber/orange bio-nodes & lamps (no random steel/fog!)
    anim_tiles_data = []
    anim_spots_per_col = {}
    for idx_u, tid in enumerate(col_tids):
        col_arr = tiles[tid][3]
        scored = []
        for gy in range(1, 21):       # skip extreme top/bottom frame edges
            for gx in range(1, 9):    # x = 32..288
                lx, ly = gx * 32, gy * 32
                patch = col_arr[ly:ly+32, lx:lx+32].astype(np.float32)
                mean = patch.mean(axis=(0, 1))
                # Strict check: must contain a REAL bright warm glowing bio-node or lamp!
                warm_px = (patch[:, :, 0] > 140) & ((patch[:, :, 0] - patch[:, :, 2]) > 55) & (patch[:, :, 0] > patch[:, :, 1] + 15)
                warm_count = int(warm_px.sum())
                if warm_count < 28 or float(patch[:, :, 0].max()) < 185.0:
                    continue
                score = float(warm_count) + float(mean[0] - mean[2]) * 2.0
                scored.append((score, lx, ly))
        scored.sort(reverse=True)
        picked = []
        for (sc, lx, ly) in scored:
            if len(picked) >= 6:      # max 6 true bio-nodes/lamps per 320px column!
                break
            if any(abs(lx - px) < 64 and abs(ly - py) < 64 for (_, _, px, py) in picked):
                continue
            picked.append((0, (lx + ly + idx_u) & 3, lx, ly))  # kind 0 = gentle organic amber pulse only!
        spots = []
        for (kind, seed, lx, ly) in picked:
            patch = col_arr[ly:ly+32, lx:lx+32]
            fr = build_anim_frames_32(patch, kind, seed)
            atid = len(anim_tiles_data)
            anim_tiles_data.append(b"".join(x.tobytes() for x in fr))
            spots.append((lx, ly, atid, seed))
        anim_spots_per_col[tid] = spots

    heroes = []
    anim_placements = []
    for ci, (tid, fl) in enumerate(plan):
        wx = ci * 320
        heroes.append((wx, 0, tid, fl))
        if tid in anim_spots_per_col:
            for (lx, ly, atid, seed) in anim_spots_per_col[tid]:
                anim_placements.append((wx + lx, ly, atid, seed))
        if ci % 5 == 2 and ci < 48:
            heroes.append((wx + 128, 160, biopod_tid, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY))
            heroes.append((wx + 128, 704, biopod_tid, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY))

    # Defeated Boss Wreck ~2.5 screens after Boss Arena
    heroes.append((17280, WORLD_H - 192 - 210 + 18, wreck_tid, FLAG_COLORKEY))

    # --- Write assets/level1_tiles.bin ---
    payloads = []
    offsets = []
    cur = 0
    for (w, h, flags, arr) in tiles:
        offsets.append(cur)
        raw = arr.tobytes()
        pad = (8 - (len(raw) % 8)) % 8
        raw_p = raw + b"\x00" * pad
        payloads.append(raw_p)
        cur += len(raw_p)

    tiles_path = os.path.join(OUT_DIR, "level1_tiles.bin")
    with open(tiles_path, "wb") as f:
        f.write(struct.pack(">4sHHHHI", b"T24M", 1, len(tiles), base_count, len(col_tids) + 4, cur))
        for i, (w, h, flags, _) in enumerate(tiles):
            f.write(struct.pack(">HHHHIHH", w, h, flags, 0, offsets[i], 0, 0))
        for p in payloads:
            f.write(p)
    print(f"Wrote level1_tiles.bin: {len(tiles)} tiles (20 cols + 4 Nano Banana bridges!), {os.path.getsize(tiles_path)/1048576:.2f} MiB")

    # --- Write assets/level1_map.bin ---
    base_grid = np.zeros((MAP_H, MAP_W), dtype=np.uint16)
    for y in range(MAP_H):
        for x in range(MAP_W):
            base_grid[y, x] = (x & 7) + ((y & 7) << 3)
    map_path = os.path.join(OUT_DIR, "level1_map.bin")
    with open(map_path, "wb") as f:
        f.write(struct.pack(">4sHHHHI", b"M24L", 1, MAP_W, MAP_H, len(heroes), 0))
        f.write(base_grid.astype(">u2").tobytes())
        for (wx, wy, tid, fl) in heroes:
            f.write(struct.pack(">IIHH", wx, wy, tid, fl))
    print(f"Wrote level1_map.bin: {MAP_W}x{MAP_H}, {len(heroes)} heroes ({os.path.getsize(map_path)} bytes)")

    # --- Write assets/level1_anim.bin ---
    anim_placements.sort(key=lambda t: t[0])
    anim_path = os.path.join(OUT_DIR, "level1_anim.bin")
    with open(anim_path, "wb") as f:
        f.write(struct.pack(">4sHHHHI", b"ANM1", 1, len(anim_tiles_data), len(anim_placements), 12288, 0))
        for (wx, wy, atid, seed) in anim_placements:
            f.write(struct.pack(">IIHH", wx, wy, atid, seed))
        for blob in anim_tiles_data:
            f.write(blob)
    print(f"Wrote level1_anim.bin: {len(anim_tiles_data)} anim tiles, {len(anim_placements)} placements ({os.path.getsize(anim_path)/1048576:.2f} MiB)")

    # --- Render panoramic preview strip across col 3 -> Bridge 0->3 -> col 5 (x=960..2240) ---
    vx0 = 960
    canvas = np.zeros((WORLD_H, 1280, 3), dtype=np.uint8)
    for (wx, wy, tid, fl) in heroes:
        tw, th, tfl, arr = tiles[tid]
        if wx + tw <= vx0 or wx >= vx0 + 1280:
            continue
        dx0 = max(0, wx - vx0)
        dx1 = min(1280, wx + tw - vx0)
        sx0 = dx0 - (wx - vx0)
        sx1 = sx0 + (dx1 - dx0)
        dy0 = max(0, wy)
        dy1 = min(WORLD_H, wy + th)
        sy0 = dy0 - wy
        sy1 = sy0 + (dy1 - dy0)
        sub_c = arr[sy0:sy1, sx0:sx1]
        if tfl & FLAG_COLORKEY:
            m = ~((sub_c[:, :, 0] == 255) & (sub_c[:, :, 1] == 0) & (sub_c[:, :, 2] == 255))
            roi = canvas[dy0:dy1, dx0:dx1]
            roi[m] = sub_c[m]
        else:
            canvas[dy0:dy1, dx0:dx1] = sub_c
    Image.fromarray(canvas).save(PREVIEW)
    print(f"Saved preview to {PREVIEW}")


if __name__ == "__main__":
    paths = [
        os.path.join(ART_DIR, "rtype_biomechanical_backdrop_1798307187871.jpg"),
        os.path.join(ART_DIR, "biomechanical_sector_bg_ortho_1798321005806.jpg"),
        os.path.join(ART_DIR, "boss_chamber_approach_bg_v2_1798321072442.jpg"),
        os.path.join(ART_DIR, "biomechanical_sector_bg_1798320990119.jpg"),
        os.path.join(ART_DIR, "boss_chamber_approach_bg_1798321042735.jpg"),
    ]
    bridge_paths = {
        "0_to_3": os.path.join(ART_DIR, "bridge_seamless_0_to_3_1798347454023.jpg"),
        "3_to_1": os.path.join(ART_DIR, "bridge_3_to_1_edited_1798347456631.jpg"),
        "1_to_4": os.path.join(ART_DIR, "bridge_1_to_4_seamless_v2_1798347520547.jpg"),
        "4_to_2": os.path.join(ART_DIR, "bridge_4_to_2_seamless_1798347452244.jpg"),
    }
    boss_src = os.path.join(ART_DIR, "biomechanical_boss_sprite_centered_1798307253456.jpg")
    wreck = make_wreck_tile(boss_src)
    extract_and_build(paths, bridge_paths, wreck)
