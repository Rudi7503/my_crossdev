"""
extract_level_tiles.py - Modular Multi-Size Tile Extractor for V4_TileShooter
Extracts:
  - Base fill & transition tiles (16x16, 32x32, 64x64) from seamless Nano Banana 3 sectors
  - Hero architectural tiles (128x128 to 320x320) for cinema-grade depth
  - Destructible bio-pod tiles
  - Defeated Boss Wreck Hero tile (dimmed, broken, resting on background floor)
Outputs:
  - assets/level1_tiles.bin  (modular binary tile library)
  - assets/level1_map.bin    (1320 x 60 base grid = 21,120 x 960 px + hero placements + events)
  - scratch/level1_preview.png (panoramic preview across key zones incl. Boss Wreck!)
"""
import os
import struct
import numpy as np
from PIL import Image

ART_DIR = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33"
OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
PREVIEW = os.path.join(ART_DIR, "scratch", "level1_preview.png")
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(os.path.dirname(PREVIEW), exist_ok=True)

KEY = np.array([255, 0, 255], dtype=np.uint8)

# World dimensions: 21,120 x 960 px (1320 x 60 tiles of 16x16)
# At 2 px/frame @ 50 Hz = 100 px/s -> 211.2 s = ~3.5 minutes scrolling!
MAP_W = 1320
MAP_H = 60
WORLD_W = MAP_W * 16  # 21,120 px
WORLD_H = MAP_H * 16  # 960 px

# Tile flags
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
    """Create dimmed, broken, resting-on-floor dead boss wreck from real Nano Banana boss!"""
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

    # Rotate 72 degrees so the defeated boss lies diagonally broken on the cavern floor!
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

    # Dim & cool into background atmosphere (looks like a burnt-out relic!)
    gray = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]
    rgb[:, :, 0] = (rgb[:, :, 0] * 0.42 + gray * 0.22) * 0.58
    rgb[:, :, 1] = (rgb[:, :, 1] * 0.42 + gray * 0.26) * 0.62
    rgb[:, :, 2] = (rgb[:, :, 2] * 0.46 + gray * 0.30) * 0.68
    # Keep faint dying ember tint on formerly glowing orange core
    hot = (~bg) & (out[:, :, 0] > 210) & (out[:, :, 1] > 110) & (out[:, :, 2] < 100)
    rgb[hot, 0] = np.clip(rgb[hot, 0] + 85, 0, 255)
    rgb[hot, 1] = np.clip(rgb[hot, 1] + 28, 0, 255)

    res = np.clip(rgb, 0, 255).astype(np.uint8)
    res[bg] = KEY
    acc = (~bg) & (res[:, :, 0] == 255) & (res[:, :, 1] == 0) & (res[:, :, 2] == 255)
    res[acc, 1] = 4
    return res

def normalize_sectors(sectors):
    """Match overall brightness & contrast across all 3 sectors toward a common moody baseline."""
    ref = sectors[0].astype(np.float32)
    ref_mean = ref.mean(axis=(0, 1))
    ref_std = ref.std(axis=(0, 1)) + 1e-5
    out = [sectors[0]]
    for si in range(1, len(sectors)):
        s = sectors[si].astype(np.float32)
        s_mean = s.mean(axis=(0, 1))
        s_std = s.std(axis=(0, 1)) + 1e-5
        matched = (s - s_mean) * (ref_std / s_std) + ref_mean
        # Blend 75% matched + 25% original so sector character stays distinct without harsh exposure jumps
        blended = np.clip(0.75 * matched + 0.25 * s, 0, 255).astype(np.uint8)
        print(f"Sector {si} mean RGB before={np.round(s_mean,1)} -> after={np.round(blended.mean(axis=(0,1)),1)} (ref={np.round(ref_mean,1)})")
        out.append(blended)
    return out

def smooth_column_seams(seq_cols, seq_secs, blend_w=80):
    """
    100% razor-sharp seam smoothing:
      - Inside the SAME sector (consecutive columns from one artwork): ZERO blur!
      - ONLY at sector-change boundaries: pure smooth exposure/color ramp (no smeared blur bars!)
        plus a subtle 8px edge crossfade.
    """
    n = len(seq_cols)
    cols = [c.astype(np.float32).copy() for c in seq_cols]
    half = blend_w // 2
    ramp_l = (0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, blend_w, dtype=np.float32)))[None, :, None]
    ramp_r = 1.0 - ramp_l

    deltas_before = []
    deltas_after = []
    for i in range(1, n):
        left = cols[i - 1]
        right = cols[i]
        # Skip columns that are naturally adjacent in the original sector artwork!
        if seq_secs[i] == seq_secs[i - 1]:
            continue
        db = float(np.abs(left[:, -1, :].mean(axis=1) - right[:, 0, :].mean(axis=1)).mean())
        deltas_before.append(db)

        # Pure luminance/color exposure ramp (preserves 100% sharp pixel detail!)
        l_mean = left[:, -half:, :].mean(axis=(0, 1), keepdims=True)
        r_mean = right[:, :half, :].mean(axis=(0, 1), keepdims=True)
        target = 0.5 * (l_mean + r_mean)
        left[:, -blend_w:, :] = np.clip(left[:, -blend_w:, :] + (target - l_mean) * ramp_l, 0, 255)
        right[:, :blend_w, :] = np.clip(right[:, :blend_w, :] + (target - r_mean) * ramp_r, 0, 255)

        # Tiny 12px edge fade to shared vertical profile (no wide blurry band!)
        cf = 12
        tc_l = (0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, cf, dtype=np.float32)))[None, :, None]
        tc_r = 1.0 - tc_l
        seam_mid = 0.5 * (left[:, -1:, :] + right[:, :1, :])
        left[:, -cf:, :] = left[:, -cf:, :] * (1.0 - tc_l) + seam_mid * tc_l
        right[:, :cf, :] = right[:, :cf, :] * (1.0 - tc_r) + seam_mid * tc_r

        da = float(np.abs(left[:, -1, :].mean(axis=1) - right[:, 0, :].mean(axis=1)).mean())
        deltas_after.append(da)

    if deltas_before:
        print(f"Sector-transition seam delta: BEFORE = {np.mean(deltas_before):.2f} -> AFTER = {np.mean(deltas_after):.2f} ({len(deltas_before)} sector joins smoothed, intra-sector kept 100% sharp!)")
    return [np.clip(c, 0, 255).astype(np.uint8) for c in cols]

def extract_and_build(sector_paths, boss_wreck_img):
    """
    Build modular binary files:
      level1_tiles.bin:
        Header (16 bytes, big-endian >4sHHHHI):
          magic='T24M', version=1, num_tiles, base_count, hero_count, total_data_bytes
        Tile entries (num_tiles * 16 bytes, >HHHHI H2x):
          w, h, flags, pad, data_offset, pad2
        Raw RGB888 pixel payloads (8-byte aligned)
      level1_map.bin:
        Header (16 bytes, big-endian >4sHHHH I):
          magic='M24L', version=1, map_w, map_h, num_heroes, num_events
        Base grid: map_w * map_h uint16 tile IDs (big-endian)
        Hero placements: num_heroes * 12 bytes (>IIHH: world_x, world_y, tile_id, flags)
    """
    raw_sectors = [load_sector(p, 1280, 960) for p in sector_paths]
    sectors = normalize_sectors(raw_sectors)
    tiles = []  # list of (w, h, flags, rgb_array)

    # 1) Small seamless 16x16 base fill tiles (64 tiles = 8x8 patch from sector 0 center)
    base_patch = sectors[0][352:480, 320:448]  # 128x128 industrial steel cavern
    for ty in range(8):
        for tx in range(8):
            t = base_patch[ty*16:(ty+1)*16, tx*16:(tx+1)*16].copy()
            tiles.append((16, 16, FLAG_NONE, t))
    base_count = len(tiles)  # 64

    # 2) Ceiling & Floor girder/biomech 64x64 transition tiles (from each sector)
    for si, sec in enumerate(sectors):
        for x0 in [0, 320, 640, 960]:
            tiles.append((64, 64, FLAG_SOLID, sec[0:64, x0:x0+64].copy()))         # top girders
            tiles.append((64, 64, FLAG_SOLID, sec[896:960, x0:x0+64].copy()))     # bottom floor

    # 3) Large cinema-grade Hero tiles (256x256 and 320x320) from sectors!
    hero_ids = []
    for si, sec in enumerate(sectors):
        for (x0, y0, tw, th) in [
            (0, 160, 320, 320),
            (320, 200, 320, 320),
            (640, 180, 320, 320),
            (960, 200, 320, 320),
            (160, 520, 256, 256),
            (720, 520, 256, 256),
            (0, 0, 320, 160),
            (480, 0, 320, 160),
            (960, 0, 320, 160),
            (0, 768, 320, 192),
            (480, 768, 320, 192),
            (960, 768, 320, 192),
        ]:
            tile_arr = sec[y0:y0+th, x0:x0+tw].copy()
            tid = len(tiles)
            tiles.append((tw, th, FLAG_NONE, tile_arr))
            hero_ids.append((tid, tw, th))

    # 4) Destructible Bio-Pod 64x64 tile (organic rounded alien pod with exact #FF00FF colorkey!)
    bp = sectors[0][64:128, 320:384].copy().astype(np.float32)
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
    # Dark organic chitin border
    bp[rim, 0] = np.clip(bp[rim, 0] * 0.45 + 28.0, 0, 255)
    bp[rim, 1] = np.clip(bp[rim, 1] * 0.38 + 16.0, 0, 255)
    bp[rim, 2] = np.clip(bp[rim, 2] * 0.38 + 14.0, 0, 255)
    bp_u8 = bp.astype(np.uint8)
    bp_u8[~inside] = KEY
    acc = inside & (bp_u8[:, :, 0] == 255) & (bp_u8[:, :, 1] == 0) & (bp_u8[:, :, 2] == 255)
    bp_u8[acc, 1] = 4
    biopod_tid = len(tiles)
    tiles.append((64, 64, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY, bp_u8))

    # 5) Defeated Boss Wreck Hero Tile (320x224, colorkey)
    wreck_tid = len(tiles)
    tiles.append((boss_wreck_img.shape[1], boss_wreck_img.shape[0], FLAG_COLORKEY, boss_wreck_img))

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
        f.write(struct.pack(">4sHHHHI", b"T24M", 1, len(tiles), base_count, len(hero_ids), cur))
        for i, (w, h, flags, _) in enumerate(tiles):
            f.write(struct.pack(">HHHHIHH", w, h, flags, 0, offsets[i], 0, 0))
        for p in payloads:
            f.write(p)
    print(f"Wrote level1_tiles.bin: {len(tiles)} tiles, {cur} payload bytes ({os.path.getsize(tiles_path)} bytes total)")

    # --- Build 1320 x 60 base grid + FULL-HEIGHT cohesive Hero columns (21,120 x 960 px) ---
    base_grid = np.zeros((MAP_H, MAP_W), dtype=np.uint16)
    for y in range(MAP_H):
        for x in range(MAP_W):
            base_grid[y, x] = (x & 7) + ((y & 7) << 3)

    # --- Deduplicated Tile Library (~11.3 MB vs 61.1 MB = 5.4x smaller, 100% lossless!) ---
    # Keep ONLY:
    #   - 64 base 16x16 fill tiles (49 KB)
    #   - 1 organic 64x64 Bio-Pod (12 KB, FLAG_COLORKEY)
    #   - 1 defeated 320x224 Boss Wreck (215 KB, FLAG_COLORKEY)
    #   - 12 unique brightness-normalized 320x960 sector columns (3 sectors x 4 cols = 11.06 MB)
    # Mirroring & sector-boundary crossfade happen on-the-fly in tilemap24.s (FLAG_FLIPX | FLAG_BLEND_L)!
    tiles = tiles[:base_count]
    biopod_tid = len(tiles)
    tiles.append((64, 64, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY, bp_u8))
    wreck_tid = len(tiles)
    tiles.append((boss_wreck_img.shape[1], boss_wreck_img.shape[0], FLAG_COLORKEY, boss_wreck_img))

    col_tids = []  # col_tids[sec_i * 4 + c_idx] = tile_id (320x960)
    for si, sec in enumerate(sectors):
        for c_idx in range(4):
            cx = c_idx * 320
            col_arr = sec[:, cx:cx+320].copy()
            tid = len(tiles)
            tiles.append((320, 960, FLAG_NONE, col_arr))
            col_tids.append(tid)

    # Place all 66 columns (21,120 x 960 px) using ONLY the 12 unique column tiles + FLAG_FLIPX!
    heroes = []  # (world_x, world_y, tid, flags)
    prev_grp = None
    for ci in range(66):
        wx = ci * 320
        if ci < 22:
            sec_i = 0 if (ci // 4) % 2 == 0 else 1
        elif ci < 44:
            sec_i = 1 if (ci // 4) % 2 == 0 else 2
        else:
            sec_i = 2 if ci < 56 else 0
        sub = ci % 8
        c_idx = sub if sub < 4 else (7 - sub)
        tid = col_tids[sec_i * 4 + c_idx]
        fl = FLAG_NONE
        if sub >= 4:
            fl |= FLAG_FLIPX
        grp = (sec_i, ci // 4)
        if prev_grp is not None and grp != prev_grp:
            fl |= FLAG_BLEND_L  # live 32px cosine seam crossfade inside tilemap24.s!
        prev_grp = grp
        heroes.append((wx, 0, tid, fl))

        if ci % 4 == 2 and ci < 44:
            heroes.append((wx + 128, 160, biopod_tid, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY))
            heroes.append((wx + 128, 704, biopod_tid, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY))

    # Place DEFEATED BOSS WRECK ~2.5 screens after Boss Arena (wx = 17280)!
    heroes.append((17280, WORLD_H - 192 - 210 + 18, wreck_tid, FLAG_COLORKEY))

    # Write compact deduplicated level1_tiles.bin (~11.3 MB!)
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
        f.write(struct.pack(">4sHHHHI", b"T24M", 1, len(tiles), base_count, len(col_tids), cur))
        for i, (w, h, flags, _) in enumerate(tiles):
            f.write(struct.pack(">HHHHIHH", w, h, flags, 0, offsets[i], 0, 0))
        for p in payloads:
            f.write(p)
    print(f"Wrote COMPACT deduplicated level1_tiles.bin: {len(tiles)} tiles, {cur} payload bytes ({os.path.getsize(tiles_path)/1048576:.2f} MiB total!)")

    map_path = os.path.join(OUT_DIR, "level1_map.bin")
    with open(map_path, "wb") as f:
        f.write(struct.pack(">4sHHHHI", b"M24L", 1, MAP_W, MAP_H, len(heroes), 0))
        f.write(base_grid.astype(">u2").tobytes())
        for (wx, wy, tid, fl) in heroes:
            f.write(struct.pack(">IIHH", wx, wy, tid, fl))
    print(f"Wrote level1_map.bin: {MAP_W}x{MAP_H} grid + {len(heroes)} hero placements ({os.path.getsize(map_path)} bytes total)")

    # --- Render panoramic preview strip of the Boss Wreck zone (17000..18280) ---
    prev = Image.new("RGB", (1280, 480), (16, 22, 30))
    canvas = np.zeros((WORLD_H, 1280, 3), dtype=np.uint8)
    vx0 = 16960
    # Paint base 16x16 grid in view
    for ty in range(MAP_H):
        for tx in range(vx0 // 16, (vx0 + 1280) // 16):
            tid = int(base_grid[ty, tx])
            canvas[ty*16:(ty+1)*16, (tx*16-vx0):(tx*16-vx0+16)] = tiles[tid][3]
    # Composite hero tiles in view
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
        sub = arr[sy0:sy1, sx0:sx1]
        if tfl & FLAG_COLORKEY:
            m = ~((sub[:, :, 0] == 255) & (sub[:, :, 1] == 0) & (sub[:, :, 2] == 255))
            roi = canvas[dy0:dy1, dx0:dx1]
            roi[m] = sub[m]
        else:
            canvas[dy0:dy1, dx0:dx1] = sub
    prev = Image.fromarray(canvas).resize((1280, 480), Image.LANCZOS)
    prev.save(PREVIEW)
    print(f"Saved Boss Wreck preview to {PREVIEW}")

if __name__ == "__main__":
    # All 3 cohesive Nano Banana 3 Level-1 sector artworks
    paths = [
        os.path.join(ART_DIR, "rtype_biomechanical_backdrop_1798307187871.jpg"),
        os.path.join(ART_DIR, "biomechanical_sector_bg_ortho_1798321005806.jpg"),
        os.path.join(ART_DIR, "boss_chamber_approach_bg_v2_1798321072442.jpg"),
    ]
    print("Using sectors:", paths)
    boss_src = os.path.join(ART_DIR, "biomechanical_boss_sprite_centered_1798307253456.jpg")
    wreck = make_wreck_tile(boss_src)
    extract_and_build(paths, wreck)
