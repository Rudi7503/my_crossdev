r"""
pack_level3_assets.py (v2) - Sharp Level 3 assets directly from the user's images:
  - Gut tunnel wall : media_1798574943794_6bc3ca04.jpg (dripping slime + crashed starships!)
  - Rear hero ship  : media_1798574950330_02344ae1.jpg (pure black background cutout!)

  Outputs:
    assets/level3_gut_tex.raw     : 256x256x4 (0RGB8888, 262,144 B) rich bio-gut wall
    assets/level3_gut_preview.png : tiled texture + simulated 1/8-sector tunnel frame
    assets/level3_lut_640.bin     : 640x360 x 2B (u, v) sharp circular polar LUT (460,800 B)
    assets/level3_ship8.raw       : 8 x 160x160x3 RGB888 (#FF00FF colorkey) crisp hero fighter
    assets/level3_ship_preview.png: 4x2 grid preview of all 8 ship rotations
"""
import os
import numpy as np
from PIL import Image, ImageEnhance

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(PROJ, "assets")

SRC_WALL = os.environ.get("TILE_SRC_WALL", os.path.join(os.path.dirname(__file__), "inputs", "src_wall.jpg"))
SRC_SHIP = os.environ.get("TILE_SRC_SHIP", os.path.join(os.path.dirname(__file__), "inputs", "src_ship.jpg"))


def tile_blend(a, axis):
    n = a.shape[axis]
    w = 0.5 * (1.0 - np.cos(2.0 * np.pi * np.arange(n, dtype=np.float32) / n))
    shifted = np.roll(a, n // 2, axis=axis)
    w3 = w[:, None, None] if axis == 0 else w[None, :, None]
    return a * w3 + shifted * (1.0 - w3)


def make_seamless_gut_texture():
    im = Image.open(SRC_WALL).convert("RGB")
    W, H = im.size

    # Use rich right wall (fused wrecked starships + dripping green slime!) & left fleshy ribs
    right_crop = im.crop((int(W * 0.56), int(H * 0.05), int(W * 0.98), int(H * 0.72))).resize((256, 256), Image.LANCZOS)
    left_crop  = im.crop((int(W * 0.03), int(H * 0.04), int(W * 0.44), int(H * 0.74))).resize((256, 256), Image.LANCZOS)

    r_arr = np.asarray(right_crop, dtype=np.float32)
    l_arr = np.asarray(left_crop, dtype=np.float32)

    xx = np.linspace(0.0, 1.0, 256, dtype=np.float32)[None, :, None]
    w_lr = 0.5 * (1.0 - np.cos(2.0 * np.pi * xx))
    base = l_arr * (1.0 - w_lr) + r_arr * w_lr

    tex = tile_blend(base, 0)
    tex = tile_blend(tex, 1)

    # Strong gamma lift + slight saturation & contrast so dripping slime & wrecks stay readable
    # even at 12.5% ambient darkness (>>3) and POP at 50% headlight / 100% 1/8 flash!
    tex_n = np.clip(tex / 255.0, 0.0, 1.0)
    tex = np.clip((tex_n ** 0.58) * 255.0, 0, 255).astype(np.uint8)
    pil_t = Image.fromarray(tex)
    pil_t = ImageEnhance.Color(pil_t).enhance(1.28)
    pil_t = ImageEnhance.Contrast(pil_t).enhance(1.22)
    tex = np.asarray(pil_t, dtype=np.uint8)

    xrgb = np.zeros((256, 256, 4), dtype=np.uint8)
    xrgb[:, :, 1] = tex[:, :, 0]
    xrgb[:, :, 2] = tex[:, :, 1]
    xrgb[:, :, 3] = tex[:, :, 2]
    out_raw = os.path.join(ASSETS, "level3_gut_tex.raw")
    xrgb.tofile(out_raw)

    # Preview 1/8 sector flash (sector 6 = bottom-left, sector 2 = top!)
    pw, ph = 640, 360
    py, px = np.mgrid[0:ph, 0:pw].astype(np.float32)
    nx = (px - pw * 0.5) / (ph * 0.5)
    ny = (py - ph * 0.5) / (ph * 0.5)
    r = np.sqrt(nx * nx + ny * ny)
    ang = (np.arctan2(ny, nx) + np.pi) / (2.0 * np.pi)
    u = (np.floor(ang * 256.0).astype(np.int32)) & 255
    v = (np.floor((22.0 / (r + 0.09)) * 3.5).astype(np.int32)) & 255
    sec8 = u >> 5  # 8 sectors (0..7, each 45 deg!)
    sample = tex[v, u].astype(np.float32)
    lit = np.full((ph, pw), 0.14, dtype=np.float32)
    lit = np.where(sec8 == 6, 0.50, lit)   # headlight cone
    lit = np.where(sec8 == 2, 1.00, lit)   # 1/8 target flash!
    tun = np.clip(sample * lit[:, :, None], 0, 255).astype(np.uint8)
    prev = Image.fromarray(tun)
    prev.save(os.path.join(ASSETS, "level3_gut_preview.png"))
    print(f"Wrote {out_raw}: {os.path.getsize(out_raw):,} bytes")


def make_polar_lut_640():
    W, H = 640, 360
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    nx = (xx - W * 0.5) / (H * 0.5)
    ny = (yy - H * 0.5) / (H * 0.5)
    r = np.sqrt(nx * nx + ny * ny)
    ang = (np.arctan2(ny, nx) + np.pi) / (2.0 * np.pi)
    u = (np.floor(ang * 256.0).astype(np.uint16)) & 255
    v = (np.floor((22.0 / (r + 0.09)) * 3.5).astype(np.uint16)) & 255
    lut = np.empty((H, W, 2), dtype=np.uint8)
    lut[:, :, 0] = u.astype(np.uint8)
    lut[:, :, 1] = v.astype(np.uint8)
    out_lut = os.path.join(ASSETS, "level3_lut_640.bin")
    lut.tofile(out_lut)
    print(f"Wrote {out_lut}: {os.path.getsize(out_lut):,} bytes (640x360 x 2B u,v)")


def make_real_ship_8():
    im = Image.open(SRC_SHIP).convert("RGB")
    arr = np.asarray(im, dtype=np.uint8)
    lum = arr.max(axis=2)
    ys, xs = np.where(lum > 24)
    x0, x1 = max(0, int(xs.min()) - 6), min(arr.shape[1], int(xs.max()) + 6)
    y0, y1 = max(0, int(ys.min()) - 6), min(arr.shape[0], int(ys.max()) + 6)
    crop = im.crop((x0, y0, x1, y1))

    cw, ch = crop.size
    side = max(cw, ch) + 12
    sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    c_arr = np.asarray(crop, dtype=np.uint8)
    alpha = np.where(c_arr.max(axis=2) > 18, 255, 0).astype(np.uint8)
    sq.paste(Image.fromarray(np.dstack([c_arr, alpha])), ((side - cw) // 2, (side - ch) // 2))

    OUT_SZ = 160
    frames = []
    for k in range(8):
        sector_deg = (k + 0.5) * 45.0 - 180.0
        rot_deg = -(sector_deg - 90.0)
        rot = sq.rotate(rot_deg, resample=Image.BICUBIC).resize((OUT_SZ, OUT_SZ), Image.LANCZOS)
        ra = np.asarray(rot, dtype=np.uint8)
        rgb = np.empty((OUT_SZ, OUT_SZ, 3), dtype=np.uint8)
        rgb[:, :, 0] = 255
        rgb[:, :, 1] = 0
        rgb[:, :, 2] = 255
        mask = ra[:, :, 3] > 120
        rgb[mask] = ra[mask, :3]
        bad = (rgb[:, :, 0] == 255) & (rgb[:, :, 1] == 0) & (rgb[:, :, 2] == 255) & mask
        rgb[bad, 1] = 1
        frames.append(rgb)

    out_raw = os.path.join(ASSETS, "level3_ship8.raw")
    with open(out_raw, "wb") as f:
        for fr in frames:
            f.write(fr.tobytes())

    prev = Image.new("RGB", (OUT_SZ * 4, OUT_SZ * 2), (10, 10, 14))
    for i, fr in enumerate(frames):
        p = fr.copy()
        m = (p[:, :, 0] == 255) & (p[:, :, 1] == 0) & (p[:, :, 2] == 255)
        p[m] = [10, 10, 14]
        prev.paste(Image.fromarray(p), ((i % 4) * OUT_SZ, (i // 4) * OUT_SZ))
    prev.save(os.path.join(ASSETS, "level3_ship_preview.png"))
    print(f"Wrote {out_raw}: {os.path.getsize(out_raw):,} bytes (8 x {OUT_SZ}x{OUT_SZ}x3)")


if __name__ == "__main__":
    make_seamless_gut_texture()
    make_polar_lut_640()
    make_real_ship_8()
