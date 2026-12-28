r"""
export_stage2_bin.py - Build PRX2 parallax2.bin + boss2_preview.png for Stage 2 ("Biomech Bunker")
Uses exact PRX2 binary format compatible with Apollo A6000 (parallax24.s) and tools/prx2_inspector.html.
"""
import os
import struct
import numpy as np
from PIL import Image

PROJ = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter"
ART = r"C:\Users\Papa\.gemini\antigravity\brain\341025c7-003c-4728-a9e8-f3e519e92689"

SRC_L0    = os.path.join(ART, "shmup_biomech_reactor_bg_1798464403354.jpg")
SRC_ARENA = os.path.join(ART, "rtype_boss_arena_bg_1798463899795.jpg")
SRC_CEIL  = os.path.join(ART, "biomech_ceiling_sprite_1798464399441.jpg")
SRC_FLR   = os.path.join(ART, "biomech_floor_sprite_1798464398960.jpg")
SRC_PIL   = os.path.join(ART, "raw_pillar_s2_1798462152474.jpg")
SRC_BOSS  = os.path.join(ART, "xenomorph_wall_boss_1798466152328.jpg")

OUT_PRX   = os.path.join(PROJ, "assets", "parallax2.bin")
OUT_BOSS  = os.path.join(PROJ, "assets", "boss2_preview.png")
OUT_ARENA = os.path.join(PROJ, "assets", "stage2_boss_arena.jpg")

TILE = 16
KEY = np.array([255, 0, 255], dtype=np.uint8)


def align16(b):
    rem = len(b) & 15
    return b if rem == 0 else b + b"\x00" * (16 - rem)


def clean_magenta(rgb_u8, strict=False):
    """Snap JPEG-compressed magenta background & thin magenta fringe pixels to exact #FF00FF."""
    arr = rgb_u8.astype(np.int16)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    # Primary magenta detector (JPEG compression causes slight drift from 255,0,255)
    mask = (r > 175) & (g < 95) & (b > 175) & ((r - g) > 90) & ((b - g) > 90)
    out = rgb_u8.copy()
    out[mask] = KEY
    if not strict:
        # Remove subtle anti-aliased pink edge fringe bordering exact #FF00FF (JPEG bleed)
        dist_k = np.abs(r - 255) + g + np.abs(b - 255)
        fringe = (dist_k < 260) & (r > g + 22) & (b > g + 22)
        out[fringe] = KEY
        # Despill remaining 1px neighbors touching key: clamp R/B excess over G-tinted shadow
        km = is_key_mask(out)
        touch = np.zeros_like(km)
        touch[1:, :] |= km[:-1, :]
        touch[:-1, :] |= km[1:, :]
        touch[:, 1:] |= km[:, :-1]
        touch[:, :-1] |= km[:, 1:]
        near = touch & (~km)
        if near.any():
            rr, gg, bb = out[:, :, 0].astype(np.int16), out[:, :, 1].astype(np.int16), out[:, :, 2].astype(np.int16)
            pink = near & (rr > gg + 15) & (bb > gg + 15)
            out[pink] = KEY
    return out


def is_key_mask(arr):
    return (arr[:, :, 0] == 255) & (arr[:, :, 1] == 0) & (arr[:, :, 2] == 255)


def smooth_wrap_seam(img, width=64):
    out = img.astype(np.float32).copy()
    h, w, _ = out.shape
    span = min(width, w // 4)
    key = is_key_mask(img)
    t = np.linspace(0.0, 1.0, span, dtype=np.float32)
    weight = 0.5 * (1.0 + np.cos(np.pi * t))
    valid_edge = (~key[:, 0]) & (~key[:, -1])
    delta = np.zeros((h, 3), dtype=np.float32)
    delta[valid_edge] = out[valid_edge, 0] - out[valid_edge, -1]
    for i in range(span):
        wi = 0.5 * weight[i]
        ml = ~key[:, i]
        out[ml, i] -= wi * delta[ml]
        rx = w - 1 - i
        mr = ~key[:, rx]
        out[mr, rx] += wi * delta[mr]
    out = np.clip(np.rint(out), 0, 255).astype(np.uint8)
    out[key] = KEY
    return out


def build_layer0():
    # Tile 2x horizontally (each 1280x464) for rich 2560x464 seamless backdrop
    im = Image.open(SRC_L0).convert("RGB")
    half = im.resize((1280, 464), Image.LANCZOS)
    arr_a = np.array(half, dtype=np.uint8)
    arr_b = np.fliplr(arr_a).copy()  # mirrored second half -> naturally seamless join!
    full = np.concatenate([arr_a, arr_b], axis=1)  # 2560 x 464
    # Ensure zero accidental #FF00FF inside opaque layer0
    k = is_key_mask(full)
    full[k] = (254, 0, 254)
    return smooth_wrap_seam(full, width=64)


def build_ceil():
    im = Image.open(SRC_CEIL).convert("RGB")
    arr = clean_magenta(np.array(im, dtype=np.uint8))
    # Find bottom row of steel ceiling (lowest row with non-magenta pixels)
    non_k = (~is_key_mask(arr)).any(axis=1)
    y_bot = int(np.where(non_k)[0].max()) + 1
    crop = arr[:y_bot, :, :]
    # Fit cleanly into top ~148 px of a 1920x224 strip (remaining rows = #FF00FF)
    target_h = 152
    c_im = Image.fromarray(crop).resize((1920, target_h), Image.NEAREST)
    c_arr = clean_magenta(np.array(c_im, dtype=np.uint8))
    canvas = np.full((224, 1920, 3), KEY, dtype=np.uint8)
    canvas[:target_h, :, :] = c_arr
    # Also ensure outer rows >= target_h are pure #FF00FF
    return smooth_wrap_seam(canvas, width=64)


def build_floor():
    im = Image.open(SRC_FLR).convert("RGB")
    arr = clean_magenta(np.array(im, dtype=np.uint8))
    non_k = (~is_key_mask(arr)).any(axis=1)
    y_top = int(np.where(non_k)[0].min())
    crop = arr[y_top:, :, :]
    # Place flush at bottom of 208px strip (y=476..683 -> bottom 148px visible deck, top 60px #FF00FF)
    target_h = 156
    f_im = Image.fromarray(crop).resize((1920, target_h), Image.NEAREST)
    f_arr = clean_magenta(np.array(f_im, dtype=np.uint8))
    canvas = np.full((208, 1920, 3), KEY, dtype=np.uint8)
    canvas[208 - target_h:, :, :] = f_arr
    return smooth_wrap_seam(canvas, width=64)


def build_pillars():
    im = Image.open(SRC_PIL).convert("RGB")
    arr = clean_magenta(np.array(im, dtype=np.uint8))
    non_k = (~is_key_mask(arr)).any(axis=0)
    x0, x1 = int(np.where(non_k)[0].min()), int(np.where(non_k)[0].max()) + 1
    col_crop = arr[:, x0:x1, :]
    # Scale column to fit cleanly inside 256x464 pillar sprite
    p_w = min(208, 176)
    p_im = Image.fromarray(col_crop).resize((p_w, 464), Image.NEAREST)
    p_arr = clean_magenta(np.array(p_im, dtype=np.uint8))
    x_off = (256 - p_w) // 2

    def make_var(variant):
        c = np.full((464, 256, 3), KEY, dtype=np.uint8)
        v = p_arr.copy()
        if variant == 1:
            v = np.flipud(v)
        elif variant == 2:
            v = np.fliplr(v)
        c[:, x_off:x_off + p_w, :] = v
        return c

    return make_var(0), make_var(1), make_var(2)


def export_boss_arena(l0_arr, ce_arr, fl_arr):
    # Composite cohesive 1280x720 Boss Arena with natural atmospheric blending & steam plumes
    canvas = np.zeros((720, 1280, 3), dtype=np.float32)
    # Deep reactor backdrop spanning full corridor
    canvas[112:576, :, :] = l0_arr[:, :1280, :].astype(np.float32)
    canvas[:112, :, :] = l0_arr[:112, :1280, :].astype(np.float32)
    canvas[576:, :, :] = l0_arr[464-144:, :1280, :].astype(np.float32)

    # Natural vignette + warm amber bounce on the right side near the bio-wall
    yy, xx = np.mgrid[0:720, 0:1280].astype(np.float32)
    right_glow = np.clip((xx - 680.0) / 600.0, 0.0, 1.0) ** 1.6
    canvas[:, :, 0] += right_glow * 24.0
    canvas[:, :, 1] += right_glow * 10.0
    canvas[:, :, 2] -= right_glow * 8.0

    # Soft ambient occlusion shadow behind the wall-boss for natural depth
    boss_occ = np.exp(-(((xx - 980.0) / 220.0) ** 2 + ((yy - 360.0) / 220.0) ** 2))
    canvas *= (1.0 - 0.32 * boss_occ[:, :, None])

    # Fixed Xenomorph wall-boss fused cleanly into the right side
    im_b = Image.open(SRC_BOSS).convert("RGB").resize((540, 540), Image.LANCZOS)
    b_arr = clean_magenta(np.array(im_b, dtype=np.uint8))
    b_key = is_key_mask(b_arr)
    bx0, by0 = 1280 - 540, 96
    roi = canvas[by0:by0+540, bx0:bx0+540]
    b_f = b_arr.astype(np.float32)
    # Blend boss shadow tones slightly toward cool teal/warm amber lighting
    b_f[:, :, 0] *= 1.06
    b_f[:, :, 1] *= 0.99
    b_f[:, :, 2] *= 0.93
    roi[~b_key] = b_f[~b_key]

    # Overlay glowing Giger ceiling & floor strips with soft drop shadow onto backdrop
    ck = is_key_mask(ce_arr[:, :1280])
    c_shadow = (~ck).astype(np.float32)
    for dy in range(1, 20):
        sh = np.zeros_like(canvas[:224, :, 0])
        sh[dy:, :] = c_shadow[:-dy, :]
        canvas[:224, :, :] *= (1.0 - 0.022 * sh[:, :, None])
    canvas[:224, :, :][~ck] = ce_arr[:, :1280][~ck].astype(np.float32)

    fk = is_key_mask(fl_arr[:, :1280])
    f_shadow = (~fk).astype(np.float32)
    for dy in range(1, 18):
        sh = np.zeros_like(canvas[476:684, :, 0])
        sh[:-dy, :] = f_shadow[dy:, :]
        canvas[476:684, :, :] *= (1.0 - 0.022 * sh[:, :, None])
    canvas[476:684, :, :][~fk] = fl_arr[:, :1280][~fk].astype(np.float32)

    # Subtle layered atmospheric steam/smoke plumes (vents at ceiling & floor)
    rng = np.random.default_rng(42)
    smoke = np.zeros((720, 1280), dtype=np.float32)
    plumes = [
        (330, 210, 48, 120, 0.24), (365, 290, 62, 110, 0.16),
        (735, 195, 52, 115, 0.22), (245, 505, 85, 78, 0.26),
        (610, 520, 130, 65, 0.18), (890, 525, 110, 72, 0.20),
    ]
    for px, py, rx, ry, amp in plumes:
        g = np.exp(-(((xx - px) / rx) ** 2 + ((yy - py) / ry) ** 2))
        smoke += g * amp
    # Light soft grain modulation so steam looks wispy rather than flat ovals
    grain = np.array(Image.fromarray((rng.random((90, 160)) * 255).astype(np.uint8)).resize((1280, 720), Image.BICUBIC), dtype=np.float32) / 255.0
    smoke = np.clip(smoke * (0.55 + 0.9 * grain), 0.0, 0.42)
    steam_rgb = np.array([185.0, 210.0, 222.0], dtype=np.float32)
    canvas = canvas * (1.0 - smoke[:, :, None]) + steam_rgb[None, None, :] * smoke[:, :, None]

    # Subtle dark HUD band at y=684..719
    canvas[684:, :, :] *= 0.35
    out_u8 = np.clip(np.rint(canvas), 0, 255).astype(np.uint8)
    Image.fromarray(out_u8, mode="RGB").save(OUT_ARENA, format="JPEG", quality=92, optimize=True)
    print(f"Wrote {OUT_ARENA} (1280x720 natural Giger Boss Arena w/ smoke, {os.path.getsize(OUT_ARENA)//1024} KB)")


def export_boss_preview():
    im = Image.open(SRC_BOSS).convert("RGB")
    # Scale to height 464px (matching VIS_Y0=112..575 arena corridor!)
    arr = clean_magenta(np.array(im, dtype=np.uint8))
    im_clean = Image.fromarray(arr).resize((464, 464), Image.NEAREST)
    arr_s = clean_magenta(np.array(im_clean, dtype=np.uint8))
    k = is_key_mask(arr_s)
    rgba = np.zeros((464, 464, 4), dtype=np.uint8)
    rgba[:, :, :3] = arr_s
    rgba[:, :, 3] = np.where(k, 0, 255).astype(np.uint8)
    Image.fromarray(rgba, mode="RGBA").save(OUT_BOSS)
    print(f"Wrote {OUT_BOSS} (464x464 RGBA, transparent={(k.sum())/(464*464)*100:.1f}%)")


def build_pulse_frames(tile_u8, n_frames=8, boost_rgb=(0, 36, 48)):
    """Create smooth pingpong14 pulsing frames for glowing cyan/blue indicator tiles."""
    k = is_key_mask(tile_u8)
    base = tile_u8.astype(np.float32)
    frames = []
    for i in range(n_frames):
        s = i / float(n_frames - 1)  # 0.0 -> 1.0
        # Only modulate bright pixels (glowing LEDs/panels)
        lum = base.mean(axis=2, keepdims=True)
        glow_mask = np.clip((lum - 85.0) / 90.0, 0.0, 1.0)
        fr = base + glow_mask * (np.array(boost_rgb, dtype=np.float32) * (s - 0.35))
        fr_u8 = np.clip(np.rint(fr), 0, 255).astype(np.uint8)
        fr_u8[k] = KEY
        frames.append(fr_u8)
    return frames


def main():
    print("=== export_stage2_bin.py (Stage 2 Biomech Bunker PRX2) ===")
    l0 = build_layer0()
    ce = build_ceil()
    fl = build_floor()
    p0, p1, p2 = build_pillars()
    export_boss_arena(l0, ce, fl)
    export_boss_preview()

    layers = [
        ("layer0", l0, 160, 29),
        ("ceil",   ce, 120, 14),
        ("floor",  fl, 120, 13),
        ("pillar_0", p0, 16, 29),
        ("pillar_1", p1, 16, 29),
        ("pillar_2", p2, 16, 29),
    ]

    op_list, op_dict = [], {}
    ck_list, ck_dict = [], {}

    def register_tile(t):
        km = is_key_mask(t)
        nk = int(km.sum())
        if nk == TILE * TILE:
            return ("zero", 0)
        rb = t.tobytes()
        if nk == 0:
            idx = op_dict.get(rb)
            if idx is None:
                idx = len(op_list)
                op_dict[rb] = idx
                op_list.append(rb)
            return ("op", idx)
        else:
            idx = ck_dict.get(rb)
            if idx is None:
                idx = len(ck_list)
                ck_dict[rb] = idx
                ck_list.append(rb)
            return ("ck", idx)

    def resolve_id(ref, num_op):
        kind, idx = ref
        if kind == "zero": return 0
        if kind == "op": return 1 + idx
        return 1 + num_op + idx

    map_refs = {}
    map_base = {}
    anim_entries = []
    cur_off = 0

    for lname, img, cols, rows in layers:
        refs = []
        map_base[lname] = (cur_off, cols)
        for ty in range(rows):
            for tx in range(cols):
                t = img[ty*TILE:(ty+1)*TILE, tx*TILE:(tx+1)*TILE]
                refs.append(register_tile(t))
                # Detect glowing amber-orange egg-sac tiles in ceil/floor -> smooth pulse animation!
                if lname in ("ceil", "floor"):
                    km = is_key_mask(t)
                    if (~km).any():
                        r, g, b = t[:,:,0].astype(int), t[:,:,1].astype(int), t[:,:,2].astype(int)
                        amber_px = ((r > 180) & (g > 100) & (r > b + 75) & (~km)).sum()
                        if amber_px >= 6:
                            f_u8 = build_pulse_frames(t, 8, (58, 32, 6))
                            f_refs = [register_tile(fr) for fr in f_u8]
                            slot_off = cur_off + (ty * cols + tx) * 2
                            anim_entries.append((slot_off, (tx + ty) % 3, 0, 5, (tx * 3) % 14, f_refs))
                # Detect distant warm amber furnace & cyan status glow tiles in layer0!
                elif lname == "layer0":
                    r, g, b = t[:,:,0].astype(int), t[:,:,1].astype(int), t[:,:,2].astype(int)
                    warm_px = ((r > 165) & (g > 90) & (r > b + 70)).sum()
                    if warm_px >= 6:
                        f_u8 = build_pulse_frames(t, 8, (48, 24, 4))
                        f_refs = [register_tile(fr) for fr in f_u8]
                        slot_off = cur_off + (ty * cols + tx) * 2
                        anim_entries.append((slot_off, (tx + ty) % 3, 0, 6, (tx * 5) % 14, f_refs))
        map_refs[lname] = refs
        cur_off += rows * cols * 2

    num_op = len(op_list)
    num_ck = len(ck_list)
    total_tiles = 1 + num_op + num_ck
    assert total_tiles < 65536, f"Too many tiles: {total_tiles}"

    maps_buf = bytearray()
    for lname, _, _, _ in layers:
        for ref in map_refs[lname]:
            maps_buf += struct.pack(">H", resolve_id(ref, num_op))
    maps_bytes = align16(bytes(maps_buf))

    anims_buf = bytearray()
    for slot_off, sph, mode, cad, ph, f_refs in anim_entries:
        fids = [resolve_id(r, num_op) for r in f_refs]
        while len(fids) < 12:
            fids.append(fids[0])
        anims_buf += struct.pack(">IBBBB12H", slot_off, sph, mode, cad, ph, *fids)
    anims_bytes = align16(bytes(anims_buf))

    tiles_buf = bytearray(768)
    for b in op_list: tiles_buf += b
    for b in ck_list: tiles_buf += b

    off_maps = 64
    off_anims = off_maps + len(maps_bytes)
    off_tiles = off_anims + len(anims_bytes)
    header = struct.pack(
        ">4s12H3I24x",
        b"PRX2",
        total_tiles, num_op,
        160, 29,
        120, 14,
        120, 13,
        16, 29,
        3, len(anim_entries),
        off_maps, off_anims, off_tiles,
    )
    with open(OUT_PRX, "wb") as f:
        f.write(header)
        f.write(maps_bytes)
        f.write(anims_bytes)
        f.write(tiles_buf)

    sz = os.path.getsize(OUT_PRX)
    print(f"Wrote {OUT_PRX}: {sz/1048576:.2f} MiB ({sz:,} bytes)")
    print(f"  TotalTiles: {total_tiles} (slot 0 + {num_op} opaque + {num_ck} colorkey)")
    print(f"  Anims:      {len(anim_entries)} pulsing cyan/blue indicator tiles")


if __name__ == "__main__":
    main()
