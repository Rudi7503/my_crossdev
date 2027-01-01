r"""
pack_level3_corridor.py - Assets for Level 3 Space-Harrier-Style 1280x720 Bio-Gut Corridor:
  1. assets/level3_bg10.raw         : 10 seamless forward-zooming 1280x720x3 frames (26.37 MiB)
  2. assets/level3_ship3.raw        : 3 banked rear hero ships (220x140x3, #FF00FF colorkey)
  3. assets/level3_enemies10.raw    : 2 enemy types x 10 zoom stages + offset table
  4. assets/level3_corridor_prev.png: visual composite preview (1280x720)
"""
import os
import math
import struct
import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(PROJ, "assets")

SRC_WALL = os.environ.get("TILE_SRC_WALL", os.path.join(os.path.dirname(__file__), "inputs", "src_wall.jpg"))
SRC_SHIP = os.environ.get("TILE_SRC_SHIP", os.path.join(os.path.dirname(__file__), "inputs", "src_ship.jpg"))
SRC_SPORE = os.environ.get("TILE_SRC_SPORE", os.path.join(os.path.dirname(__file__), "inputs", "src_spore.jpg"))
SRC_MINE = os.environ.get("TILE_SRC_MINE", os.path.join(os.path.dirname(__file__), "inputs", "src_mine.jpg"))
W, H = 1280, 720
ZOOM_SIZES = [20, 30, 42, 56, 72, 90, 110, 134, 160, 190]


def zoom_crop(img_pil, scale):
    cw = W / scale
    ch = H / scale
    x0 = (W - cw) * 0.5
    y0 = (H - ch) * 0.5
    return np.asarray(img_pil.crop((x0, y0, x0 + cw, y0 + ch)).resize((W, H), Image.LANCZOS), dtype=np.float32)


def build_bg10():
    im = Image.open(SRC_WALL).convert("RGB").resize((W, H), Image.LANCZOS)
    arr = np.asarray(im, dtype=np.float32)

    # Clean hero-ship-free circular tunnel using top half mirrored vertically
    top = arr[:H // 2, :].copy()
    full = np.empty((H, W, 3), dtype=np.float32)
    full[:H // 2, :] = top
    full[H // 2:, :] = top[::-1, :]

    # Deep moody bio-gut vignette + crisp slime highlights
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    nx = (xx - W * 0.5) / (H * 0.5)
    ny = (yy - H * 0.5) / (H * 0.5)
    r = np.sqrt(nx * nx + ny * ny)
    vign = np.clip((r - 0.14) / 0.50, 0.0, 1.0)
    full = full * (0.20 + 0.80 * vign[:, :, None])

    pil_m = Image.fromarray(np.clip(full, 0, 255).astype(np.uint8))
    pil_m = ImageEnhance.Brightness(pil_m).enhance(1.38)
    pil_m = ImageEnhance.Contrast(pil_m).enhance(1.18)
    pil_m = ImageEnhance.Color(pil_m).enhance(1.22)

    # 10 seamlessly looping forward-zoom frames (dual-layer octave zoom blend: t in [0, 1))
    #   Layer A zooms 1.00 -> 2.00 as t goes 0 -> 1
    #   Layer B zooms 1.00 -> 2.00 as (t+0.5)%1 goes 0 -> 1
    #   Weighted by sin(pi * u)^2 -> ZERO seam between frame 9 and frame 0!
    frames = []
    out_raw = os.path.join(ASSETS, "level3_bg10.raw")
    with open(out_raw, "wb") as f:
        for i in range(10):
            u1 = i / 10.0
            u2 = (u1 + 0.5) % 1.0
            s1 = 1.0 + 0.85 * u1
            s2 = 1.0 + 0.85 * u2
            w1 = math.sin(math.pi * u1) ** 2
            w2 = math.sin(math.pi * u2) ** 2
            ws = w1 + w2
            w1 /= ws
            w2 /= ws
            f1 = zoom_crop(pil_m, s1)
            f2 = zoom_crop(pil_m, s2)
            fr = np.clip(np.rint(f1 * w1 + f2 * w2), 0, 255).astype(np.uint8)
            f.write(fr.tobytes())
            if i == 0:
                frames.append(fr)
    print(f"Wrote {out_raw}: {os.path.getsize(out_raw):,} bytes (10 x {W}x{H}x3)")
    return frames[0]


def build_ship3():
    """Cut out real rear hero fighter on pure black -> 3 banked frames (Left -14°, Center 0°, Right +14°)."""
    im = Image.open(SRC_SHIP).convert("RGB")
    arr = np.asarray(im, dtype=np.uint8)
    ys, xs = np.where(arr.max(axis=2) > 24)
    crop = im.crop((max(0, int(xs.min()) - 6), max(0, int(ys.min()) - 6),
                    min(arr.shape[1], int(xs.max()) + 6), min(arr.shape[0], int(ys.max()) + 6)))

    SW, SH = 220, 140
    cw, ch = crop.size
    c_arr = np.asarray(crop, dtype=np.uint8)
    alpha = np.where(c_arr.max(axis=2) > 18, 255, 0).astype(np.uint8)
    c_rgba = Image.fromarray(np.dstack([c_arr, alpha]))

    # Fit cleanly inside 200x120 leaving margin for ±14° bank
    c_rgba.thumbnail((196, 120), Image.LANCZOS)
    tw, th = c_rgba.size

    out_raw = os.path.join(ASSETS, "level3_ship3.raw")
    saved = []
    with open(out_raw, "wb") as f:
        for deg in (14.0, 0.0, -14.0):  # 0=Left, 1=Center, 2=Right
            canvas = Image.new("RGBA", (SW, SH), (0, 0, 0, 0))
            canvas.paste(c_rgba, ((SW - tw) // 2, (SH - th) // 2))
            rot = canvas.rotate(deg, resample=Image.BICUBIC)
            ra = np.asarray(rot, dtype=np.uint8)
            rgb = np.empty((SH, SW, 3), dtype=np.uint8)
            rgb[:, :, 0] = 255
            rgb[:, :, 1] = 0
            rgb[:, :, 2] = 255
            m = ra[:, :, 3] > 120
            rgb[m] = ra[m, :3]
            bad = (rgb[:, :, 0] == 255) & (rgb[:, :, 1] == 0) & (rgb[:, :, 2] == 255) & m
            rgb[bad, 1] = 1
            f.write(rgb.tobytes())
            saved.append(rgb)
    print(f"Wrote {out_raw}: {os.path.getsize(out_raw):,} bytes (3 x {SW}x{SH}x3)")
    return saved[1]


def draw_spore_hi():
    """High-res organic glowing green/amber bio-spore orb."""
    SZ = 256
    im = Image.new("RGBA", (SZ, SZ), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = SZ // 2
    # Outer wavy slime spikes/tendrils
    for k in range(12):
        ang = k * (2 * math.pi / 12.0)
        x1 = c + int(math.cos(ang) * 116)
        y1 = c + int(math.sin(ang) * 116)
        d.line([(c, c), (x1, y1)], fill=(95, 165, 45, 255), width=16)
        d.ellipse([x1 - 12, y1 - 12, x1 + 12, y1 + 12], fill=(165, 225, 70, 255))
    # Main fleshy green membrane
    d.ellipse([c - 86, c - 86, c + 86, c + 86], fill=(52, 98, 28, 255), outline=(145, 215, 65, 255), width=6)
    # Inner glowing amber nucleus
    d.ellipse([c - 58, c - 58, c + 58, c + 58], fill=(195, 165, 38, 255))
    d.ellipse([c - 38, c - 38, c + 38, c + 38], fill=(255, 220, 95, 255))
    # Glossy wet specular highlight
    d.ellipse([c - 44, c - 56, c - 12, c - 28], fill=(245, 255, 210, 255))
    return im


def draw_mine_hi():
    """High-res dark biomech spiked alien mine with glowing red/orange core."""
    SZ = 256
    im = Image.new("RGBA", (SZ, SZ), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = SZ // 2
    # 8 metallic spikes
    for k in range(8):
        ang = k * (2 * math.pi / 8.0) + math.pi / 8.0
        px = c + math.cos(ang) * 118
        py = c + math.sin(ang) * 118
        nx = -math.sin(ang) * 16
        ny = math.cos(ang) * 16
        pts = [(c + nx, c + ny), (px, py), (c - nx, c - ny)]
        d.polygon(pts, fill=(98, 86, 82, 255), outline=(38, 30, 28, 255))
        d.ellipse([px - 9, py - 9, px + 9, py + 9], fill=(255, 85, 35, 255))
    # Armored dark sphere
    d.ellipse([c - 78, c - 78, c + 78, c + 78], fill=(64, 58, 62, 255), outline=(145, 130, 128, 255), width=6)
    d.ellipse([c - 56, c - 56, c + 56, c + 56], fill=(42, 32, 36, 255))
    # Glowing red danger eye
    d.ellipse([c - 34, c - 34, c + 34, c + 34], fill=(215, 38, 22, 255))
    d.ellipse([c - 18, c - 18, c + 18, c + 18], fill=(255, 175, 75, 255))
    return im


def pack_colorkey_rgb(rgba_pil):
    ra = np.asarray(rgba_pil, dtype=np.uint8)
    h, w, _ = ra.shape
    rgb = np.empty((h, w, 3), dtype=np.uint8)
    rgb[:, :, 0] = 255
    rgb[:, :, 1] = 0
    rgb[:, :, 2] = 255
    m = ra[:, :, 3] > 110
    rgb[m] = ra[m, :3]
    bad = (rgb[:, :, 0] == 255) & (rgb[:, :, 1] == 0) & (rgb[:, :, 2] == 255) & m
    rgb[bad, 1] = 1
    return rgb


def load_cutout_sprite(path, thr=16):
    im = Image.open(path).convert("RGB")
    arr = np.asarray(im, dtype=np.uint8)
    lum = arr.max(axis=2)
    ys, xs = np.where(lum > thr)
    x0, x1 = max(0, int(xs.min()) - 6), min(arr.shape[1], int(xs.max()) + 6)
    y0, y1 = max(0, int(ys.min()) - 6), min(arr.shape[0], int(ys.max()) + 6)
    crop = arr[y0:y1, x0:x1]
    ch, cw, _ = crop.shape
    side = max(cw, ch) + 8
    sq = np.zeros((side, side, 4), dtype=np.uint8)
    ox = (side - cw) // 2
    oy = (side - ch) // 2
    alpha = np.where(crop.max(axis=2) > thr, 255, 0).astype(np.uint8)
    sq[oy:oy + ch, ox:ox + cw, :3] = crop
    sq[oy:oy + ch, ox:ox + cw, 3] = alpha
    return Image.fromarray(sq)


def build_enemies10():
    """Pack 2 photorealistic Nano Banana sprites x 10 zoom stages with 20-entry header table."""
    spore = load_cutout_sprite(SRC_SPORE, thr=18)
    mine  = load_cutout_sprite(SRC_MINE,  thr=18)

    table = []  # 20 entries: (offset_from_file_start, sz)
    chunks = []
    cur_off = 20 * 8  # 160-byte header table

    for base in (spore, mine):
        for sz in ZOOM_SIZES:
            rs = base.resize((sz, sz), Image.LANCZOS)
            rgb = pack_colorkey_rgb(rs)
            b = rgb.tobytes()
            table.append((cur_off, sz))
            chunks.append(b)
            cur_off += len(b)

    out_raw = os.path.join(ASSETS, "level3_enemies10.raw")
    with open(out_raw, "wb") as f:
        for off, sz in table:
            f.write(struct.pack(">IHH", off, sz, 0))
        for b in chunks:
            f.write(b)
    print(f"Wrote {out_raw}: {os.path.getsize(out_raw):,} bytes (2 types x 10 zoom stages)")
    return pack_colorkey_rgb(spore.resize((134, 134), Image.LANCZOS)), pack_colorkey_rgb(mine.resize((110, 110), Image.LANCZOS))


def main():
    bg_path = os.path.join(ASSETS, "level3_bg10.raw")
    if os.path.exists(bg_path):
        bg0 = np.fromfile(bg_path, dtype=np.uint8, count=W * H * 3).reshape(H, W, 3)
        print(f"Reusing existing {bg_path}")
    else:
        bg0 = build_bg10()
    ship_c = build_ship3()
    sp_ex, mn_ex = build_enemies10()

    # Composite visual preview
    prev = bg0.copy()
    def paste_key(dst, src, x, y):
        h, w, _ = src.shape
        m = ~((src[:, :, 0] == 255) & (src[:, :, 1] == 0) & (src[:, :, 2] == 255))
        dst[y:y + h, x:x + w][m] = src[m]

    paste_key(prev, sp_ex, 300, 260)
    paste_key(prev, mn_ex, 840, 220)
    paste_key(prev, ship_c, (W - 220) // 2, 540)
    out_prev = os.path.join(ASSETS, "level3_corridor_prev.png")
    Image.fromarray(prev).save(out_prev)
    print(f"Saved preview: {out_prev}")


if __name__ == "__main__":
    main()
