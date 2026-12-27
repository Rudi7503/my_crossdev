"""
extract_level_tiles_modular.py - 3-Layer Modular Strip + Stamp Tileset Builder for V4_TileShooter!
Cuts Level 1 from 21.36 MiB down to ~5.5 MiB (~74% reduction!) while keeping cinema-grade detail
and increasing visual variety via free layer recombination (Ceiling + Midwall + Floor + Stamps + FLIPX/FLIPY).

Layers (320px wide, 960px tall total):
  - Ceiling Strip : 320 x 160 (y = 0)
  - Midwall Strip : 320 x 608 (y = 160)
  - Floor Strip   : 320 x 192 (y = 768)
  - ColorKey Stamps: Bio-Pod (64x64), Boss Wreck (320x224)

Outputs (same binary format T24M/M24L/ANM1, drop-in replacement!):
  - assets/level1_tiles.bin  (~5.5 MiB!)
  - assets/level1_map.bin    (1320x60 + Z-sorted strip & stamp placements)
  - assets/level1_anim.bin   (strict glowing amber bio-nodes only)
"""
import os
import struct
import numpy as np
from PIL import Image

ART_DIR = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33"
OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
PREVIEW = os.path.join(ART_DIR, "scratch", "level1_modular_preview.png")

MAP_W, MAP_H = 1320, 60
WORLD_W, WORLD_H = MAP_W * 16, MAP_H * 16
KEY = np.array([255, 0, 255], dtype=np.uint8)

FLAG_NONE = 0
FLAG_SOLID = 1
FLAG_DESTRUCTIBLE = 2
FLAG_COLORKEY = 4
FLAG_FLIPX = 8
FLAG_BLEND_L = 16
FLAG_FLIPY = 32

CEIL_H = 160
MID_Y, MID_H = 160, 608
FLOOR_Y, FLOOR_H = 768, 192


def is_magenta(rgb):
    r, g, b = rgb[:, :, 0].astype(np.int16), rgb[:, :, 1].astype(np.int16), rgb[:, :, 2].astype(np.int16)
    return (r > 155) & (b > 155) & (g < 105) & ((r - g) > 85) & ((b - g) > 85)


def load_sector(path):
    return np.array(Image.open(path).convert("RGB").resize((1280, 960), Image.LANCZOS), dtype=np.uint8)


def normalize_sectors(sectors):
    ref = sectors[0].astype(np.float32)
    rm, rs = ref.mean((0, 1)), ref.std((0, 1)) + 1e-5
    out = [sectors[0]]
    for s in sectors[1:]:
        sf = s.astype(np.float32)
        sm, ss = sf.mean((0, 1)), sf.std((0, 1)) + 1e-5
        m = (sf - sm) * (rs / ss) + rm
        out.append(np.clip(0.80 * m + 0.20 * sf, 0, 255).astype(np.uint8))
    return out


def make_biopod(sec0):
    bp = sec0[64:128, 320:384].copy().astype(np.float32)
    yy, xx = np.mgrid[0:64, 0:64].astype(np.float32)
    dx, dy = (xx - 31.5) / 26.0, (yy - 31.5) / 24.0
    rad = np.sqrt(dx * dx + dy * dy) / (1.0 + 0.08 * np.sin(np.arctan2(dy, dx) * 5.0))
    inside = rad <= 1.0
    rim = inside & (rad > 0.80)
    glow = np.exp(-(rad * rad) * 2.2)
    bp[:, :, 0] = np.clip(bp[:, :, 0] * 0.55 + 225.0 * glow, 0, 255)
    bp[:, :, 1] = np.clip(bp[:, :, 1] * 0.45 + 145.0 * (glow ** 1.35), 0, 255)
    bp[:, :, 2] = np.clip(bp[:, :, 2] * 0.35 + 45.0 * (glow ** 2.4), 0, 255)
    bp[rim, 0] = np.clip(bp[rim, 0] * 0.45 + 28.0, 0, 255)
    bp[rim, 1] = np.clip(bp[rim, 1] * 0.38 + 16.0, 0, 255)
    bp[rim, 2] = np.clip(bp[rim, 2] * 0.38 + 14.0, 0, 255)
    u = bp.astype(np.uint8)
    u[~inside] = KEY
    acc = inside & (u[:, :, 0] == 255) & (u[:, :, 1] == 0) & (u[:, :, 2] == 255)
    u[acc, 1] = 4
    return u


def make_wreck(boss_path, target_w=320, target_h=224):
    arr = np.array(Image.open(boss_path).convert("RGB"), dtype=np.uint8)
    ys, xs = np.where(~is_magenta(arr))
    sub = arr[ys.min():ys.max()+1, xs.min():xs.max()+1].copy()
    sub_mag = is_magenta(sub)
    rgba = np.zeros((sub.shape[0], sub.shape[1], 4), dtype=np.uint8)
    rgba[:, :, :3] = sub
    rgba[:, :, 3] = np.where(sub_mag, 0, 255).astype(np.uint8)
    pil = Image.fromarray(rgba, "RGBA").rotate(-68, expand=True, resample=Image.BICUBIC)
    sc = min((target_w - 8) / pil.size[0], (target_h - 8) / pil.size[1])
    nw, nh = max(1, int(round(pil.size[0] * sc))), max(1, int(round(pil.size[1] * sc)))
    pil = pil.resize((nw, nh), Image.LANCZOS)
    c = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    c.paste(pil, ((target_w - nw) // 2, target_h - nh))
    out = np.array(c, dtype=np.uint8)
    rgb = out[:, :, :3].astype(np.float32)
    bg = out[:, :, 3] < 160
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


def build_anim_frames_32(base_patch, seed):
    yy, xx = np.mgrid[0:32, 0:32].astype(np.float32)
    dx, dy = (xx - 15.5) / 14.0, (yy - 15.5) / 14.0
    rad = np.exp(-(dx * dx + dy * dy) * 2.4)
    phases = [0.0, 0.55, 1.0, 0.45]
    base = base_patch.astype(np.float32)
    out = []
    for fi in range(4):
        p = phases[(fi + seed) & 3]
        f = base.copy()
        f[:, :, 0] += rad * (45.0 * p + 12.0)
        f[:, :, 1] += rad * (22.0 * p + 4.0)
        f[:, :, 2] += rad * (4.0 * p)
        out.append(np.clip(f, 0, 255).astype(np.uint8))
    return out


def main():
    sec_paths = [
        os.path.join(ART_DIR, "rtype_biomechanical_backdrop_1798307187871.jpg"),
        os.path.join(ART_DIR, "biomechanical_sector_bg_ortho_1798321005806.jpg"),
        os.path.join(ART_DIR, "boss_chamber_approach_bg_v2_1798321072442.jpg"),
        os.path.join(ART_DIR, "biomechanical_sector_bg_1798320990119.jpg"),
        os.path.join(ART_DIR, "boss_chamber_approach_bg_1798321042735.jpg"),
    ]
    sectors = normalize_sectors([load_sector(p) for p in sec_paths])
    tiles = []

    # 1) Base 64 16x16 tiles (49 KB)
    bp = sectors[0][352:480, 320:448]
    for ty in range(8):
        for tx in range(8):
            tiles.append((16, 16, FLAG_NONE, bp[ty*16:(ty+1)*16, tx*16:(tx+1)*16].copy()))
    base_count = len(tiles)

    # 2) Stamps: Bio-Pod (64x64) + Boss Wreck (320x224)
    biopod_tid = len(tiles)
    tiles.append((64, 64, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY, make_biopod(sectors[0])))
    wreck_tid = len(tiles)
    tiles.append((320, 224, FLAG_COLORKEY, make_wreck(os.path.join(ART_DIR, "biomechanical_boss_sprite_centered_1798307253456.jpg"))))

    # Make every horizontal strip SEAMLESS by softly mirroring/blending 24px into a dark steel pillar edge
    def make_pillar_seamless(strip, blend_w=28, dark_factor=0.55):
        s = strip.astype(np.float32).copy()
        w = s.shape[1]
        t = (0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, blend_w, dtype=np.float32)))[None, :, None]
        edge = 0.5 * (s[:, 0:1, :] + s[:, -1:, :]) * dark_factor
        s[:, :blend_w, :] = edge * (1.0 - t) + s[:, :blend_w, :] * t
        s[:, -blend_w:, :] = s[:, -blend_w:, :] * (1.0 - t) + edge * t
        return np.clip(s, 0, 255).astype(np.uint8)

    # 3) MODULAR REUSABLE STRIPS (~5.3 MiB total vs 21.36 MiB = ~75% smaller!)
    #    - 3 Ceiling strips (320x160), 3 Floor strips (320x192) -> dark steel pillar edge seams!
    #    - 7 Midwall strips (320x608) -> matched luminance + dark pillar joins = 0 harsh contrast jumps!
    ceil_picks = [(0, 1), (3, 1), (4, 2)]
    mid_picks = [(0, 0), (0, 2), (3, 1), (1, 1), (4, 0), (4, 3), (2, 2)]
    floor_picks = [(0, 1), (3, 2), (2, 1)]

    ceil_tids = []
    for s, c in ceil_picks:
        arr = make_pillar_seamless(sectors[s][0:CEIL_H, c*320:(c+1)*320], blend_w=20, dark_factor=0.65)
        ceil_tids.append(len(tiles))
        tiles.append((320, CEIL_H, FLAG_NONE, arr))

    mid_tids = []
    for s, c in mid_picks:
        arr = make_pillar_seamless(sectors[s][MID_Y:MID_Y+MID_H, c*320:(c+1)*320], blend_w=32, dark_factor=0.45)
        mid_tids.append(len(tiles))
        tiles.append((320, MID_H, FLAG_NONE, arr))

    floor_tids = []
    for s, c in floor_picks:
        arr = make_pillar_seamless(sectors[s][FLOOR_Y:FLOOR_Y+FLOOR_H, c*320:(c+1)*320], blend_w=20, dark_factor=0.65)
        floor_tids.append(len(tiles))
        tiles.append((320, FLOOR_H, FLAG_NONE, arr))

    # 4) Build richly varied 66-column Level 1 by freely recombining strips + FLIPX/FLIPY!
    heroes = []
    for ci in range(66):
        wx = ci * 320
        ct = ceil_tids[(ci // 2) % len(ceil_tids)]
        mt = mid_tids[(ci * 2 + (ci // 3)) % len(mid_tids)]
        ft = floor_tids[((ci + 1) // 2) % len(floor_tids)]

        cfl = FLAG_FLIPX if (ci & 1) else FLAG_NONE
        mfl = FLAG_FLIPX if ((ci // 3) & 1) else FLAG_NONE
        ffl = FLAG_FLIPX if ((ci + 1) & 1) else FLAG_NONE
        # Reuse a floor strip upside-down as ceiling accent occasionally with FLAG_FLIPY!
        if ci % 9 == 5:
            ct = floor_tids[ci % len(floor_tids)]
            cfl |= FLAG_FLIPY

        # Z-order: opaque strips FIRST, colorkey stamps LAST!
        heroes.append((wx, 0, ct, cfl))
        heroes.append((wx, MID_Y, mt, mfl))
        heroes.append((wx, FLOOR_Y, ft, ffl))

        if ci % 5 == 2 and ci < 48:
            heroes.append((wx + 128, 160, biopod_tid, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY))
            heroes.append((wx + 128, 704, biopod_tid, FLAG_SOLID | FLAG_DESTRUCTIBLE | FLAG_COLORKEY))

    # Defeated Boss Wreck stamp
    heroes.append((17280, WORLD_H - 192 - 210 + 18, wreck_tid, FLAG_COLORKEY))

    # 5) Strict glowing bio-node animations on midwall strips (tiny ~250 KB file!)
    anim_tiles_data = []
    anim_spots_per_mid = {}
    for idx_u, tid in enumerate(mid_tids):
        arr = tiles[tid][3]
        scored = []
        for gy in range(0, 17):
            for gx in range(1, 9):
                lx, ly = gx * 32, gy * 32
                patch = arr[ly:ly+32, lx:lx+32].astype(np.float32)
                warm_px = (patch[:, :, 0] > 140) & ((patch[:, :, 0] - patch[:, :, 2]) > 55) & (patch[:, :, 0] > patch[:, :, 1] + 15)
                wc = int(warm_px.sum())
                if wc < 28 or float(patch[:, :, 0].max()) < 185.0:
                    continue
                scored.append((float(wc), lx, ly))
        scored.sort(reverse=True)
        picked = []
        for (_, lx, ly) in scored:
            if len(picked) >= 5:
                break
            if any(abs(lx - px) < 64 and abs(ly - py) < 64 for (_, px, py) in picked):
                continue
            picked.append(((lx + ly + idx_u) & 3, lx, ly))
        spots = []
        for (seed, lx, ly) in picked:
            fr = build_anim_frames_32(arr[ly:ly+32, lx:lx+32], seed)
            atid = len(anim_tiles_data)
            anim_tiles_data.append(b"".join(x.tobytes() for x in fr))
            spots.append((lx, MID_Y + ly, atid, seed))
        anim_spots_per_mid[tid] = spots

    anim_placements = []
    for (wx, wy, tid, fl) in heroes:
        if wy == MID_Y and tid in anim_spots_per_mid and not (fl & FLAG_FLIPX):
            for (lx, ly, atid, seed) in anim_spots_per_mid[tid]:
                anim_placements.append((wx + lx, ly, atid, seed))

    # --- Write assets/level1_tiles.bin ---
    payloads, offsets, cur = [], [], 0
    for (_, _, _, arr) in tiles:
        offsets.append(cur)
        raw = arr.tobytes()
        pad = (8 - (len(raw) % 8)) % 8
        raw_p = raw + b"\x00" * pad
        payloads.append(raw_p)
        cur += len(raw_p)

    tiles_path = os.path.join(OUT_DIR, "level1_tiles.bin")
    with open(tiles_path, "wb") as f:
        f.write(struct.pack(">4sHHHHI", b"T24M", 1, len(tiles), base_count, len(ceil_tids)+len(mid_tids)+len(floor_tids), cur))
        for i, (w, h, flags, _) in enumerate(tiles):
            f.write(struct.pack(">HHHHIHH", w, h, flags, 0, offsets[i], 0, 0))
        for p in payloads:
            f.write(p)
    print(f"MODULAR level1_tiles.bin: {len(tiles)} tiles (3 ceil + 7 mid + 3 floor + stamps!), {os.path.getsize(tiles_path)/1048576:.2f} MiB!!")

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
    print(f"MODULAR level1_map.bin: {len(heroes)} Z-sorted placements ({os.path.getsize(map_path)} bytes)")

    # --- Write assets/level1_anim.bin ---
    anim_placements.sort(key=lambda t: t[0])
    anim_path = os.path.join(OUT_DIR, "level1_anim.bin")
    with open(anim_path, "wb") as f:
        f.write(struct.pack(">4sHHHHI", b"ANM1", 1, len(anim_tiles_data), len(anim_placements), 12288, 0))
        for (wx, wy, atid, seed) in anim_placements:
            f.write(struct.pack(">IIHH", wx, wy, atid, seed))
        for blob in anim_tiles_data:
            f.write(blob)
    print(f"MODULAR level1_anim.bin: {len(anim_tiles_data)} anim tiles, {len(anim_placements)} placements ({os.path.getsize(anim_path)/1048576:.2f} MiB)")

    # --- Render panoramic preview (cols 0..3 -> 1280x960) ---
    canvas = np.zeros((WORLD_H, 1280, 3), dtype=np.uint8)
    for (wx, wy, tid, fl) in heroes:
        if wx >= 1280:
            continue
        tw, th, tfl, arr = tiles[tid]
        sub = arr
        if fl & FLAG_FLIPY:
            sub = sub[::-1, :, :]
        if fl & FLAG_FLIPX:
            sub = sub[:, ::-1, :]
        dx1 = min(1280, wx + tw)
        sub_c = sub[:, :dx1-wx]
        if tfl & FLAG_COLORKEY:
            m = ~((sub_c[:, :, 0] == 255) & (sub_c[:, :, 1] == 0) & (sub_c[:, :, 2] == 255))
            roi = canvas[wy:wy+th, wx:dx1]
            roi[m] = sub_c[m]
        else:
            canvas[wy:wy+th, wx:dx1] = sub_c
    Image.fromarray(canvas).save(PREVIEW)
    print(f"Saved preview: {PREVIEW}")


if __name__ == "__main__":
    main()
