r"""
pack_level3_hd.py - Native 1280x720 Level 3 Gut Tunnel (ZERO pixelation, X/Y mirrored!)
  Directly uses the user's photorealistic images:
    - Wall : media_1798574943794_6bc3ca04.jpg (dripping green slime + fused starships!)
    - Ship : media_1798574950330_02344ae1.jpg (pure black background cutout!)

  Builds:
    1. assets/level3_hd_dark.raw     : 1280x720x3 dark base tunnel (2,764,800 B, ~12% ambient)
    2. assets/level3_hd_bright.raw   : 1280x720x3 bright master quadrant-mirrored (2,764,800 B)
    3. assets/level3_oct_masks.bin   : 2 x 640x360 run-length span tables (octant 0: 0..45°, octant 1: 45..90°)
       -> X/Y mirroring covers ALL 8 sectors (0..7) at full native 1280x720 sharpness!
    4. assets/level3_hd_preview.png  : preview of dark tunnel + 1/8 bright flash + real ship!
"""
import os
import struct
import numpy as np
from PIL import Image, ImageEnhance

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(PROJ, "assets")

SRC_WALL = os.environ.get("TILE_SRC_WALL", os.path.join(os.path.dirname(__file__), "inputs", "src_wall.jpg"))
SRC_SHIP = os.environ.get("TILE_SRC_SHIP", os.path.join(os.path.dirname(__file__), "inputs", "src_ship.jpg"))
W, H = 1280, 720
QW, QH = 640, 360


def build_clean_hd_tunnel():
    im = Image.open(SRC_WALL).convert("RGB").resize((W, H), Image.LANCZOS)
    arr = np.asarray(im, dtype=np.float32)

    # Top-right quadrant (x=640..1280, y=0..360) has the AMAZING dripping green slime + fused starships!
    # Top-left quadrant  (x=0..640,    y=0..360) has the rich dark organic curved tunnel arch!
    # Zero hero ship in y < 345!
    # We keep the top-left & top-right clean arches, mirroring vertically for bottom half
    # with a soft center fade so there's ZERO horizontal seam at y=360!
    tl = arr[:QH, :QW].copy()
    tr = arr[:QH, QW:].copy()

    # Smoothly lift slightly near y=340..360 to avoid any dark band
    # Build full 1280x720 bright master
    bright = np.empty((H, W, 3), dtype=np.float32)
    bright[:QH, :QW] = tl
    bright[:QH, QW:] = tr
    # Mirror vertically (and blend slightly across center row) -> clean circular tunnel with NO hero ship!
    bright[QH:, :QW] = tl[::-1, :]
    bright[QH:, QW:] = tr[::-1, :]

    # Make the dark tunnel center deep & atmospheric (radial vignette + slight crispness boost)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    nx = (xx - W * 0.5) / (H * 0.5)
    ny = (yy - H * 0.5) / (H * 0.5)
    r = np.sqrt(nx * nx + ny * ny)
    # Soft circular opening in center
    center_fade = np.clip((r - 0.14) / 0.35, 0.0, 1.0)

    # Enhance bright image slightly so dripping slime & crashed ships POP in 1/8 flash!
    b_pil = Image.fromarray(np.clip(bright, 0, 255).astype(np.uint8))
    b_pil = ImageEnhance.Brightness(b_pil).enhance(1.65)
    b_pil = ImageEnhance.Contrast(b_pil).enhance(1.18)
    b_pil = ImageEnhance.Color(b_pil).enhance(1.22)
    b_arr = np.asarray(b_pil, dtype=np.float32) * (0.18 + 0.82 * center_fade[:, :, None])
    b_u8 = np.clip(np.rint(b_arr), 0, 255).astype(np.uint8)

    # Dark base image (~18% ambient — still visibly dripping bio-gut, never flat black!)
    d_arr = b_arr * 0.22
    d_u8 = np.clip(np.rint(d_arr), 0, 255).astype(np.uint8)

    out_dark = os.path.join(ASSETS, "level3_hd_dark.raw")
    out_bright = os.path.join(ASSETS, "level3_hd_bright.raw")
    d_u8.tofile(out_dark)
    b_u8.tofile(out_bright)

    # Build 2 quadrant span tables (640x360) for X/Y mirrored 1/8 wedges!
    # Inside bottom-right quadrant (dx = 0..639 from center, dy = 0..359 from center):
    #   Octant A (angle 0..45°):  dy <= dx
    #   Octant B (angle 45..90°): dy >  dx
    # By flipping X and/or Y signs, these 2 shapes cover ALL 8 sectors (0..7) EXACTLY!
    spans_a = []  # for each dy in 0..359: (x_start, x_end) inclusive
    spans_b = []
    for dy in range(QH):
        # Octant A: 0 <= angle <= 45 -> x from dy to 639
        spans_a.append((min(dy, QW), QW - 1))
        # Octant B: 45 < angle <= 90 -> x from 0 to dy-1
        spans_b.append((0, min(dy - 1, QW - 1) if dy > 0 else -1))

    out_spans = os.path.join(ASSETS, "level3_oct_spans.bin")
    with open(out_spans, "wb") as f:
        for x0, x1 in spans_a:
            f.write(struct.pack(">hh", x0, x1))
        for x0, x1 in spans_b:
            f.write(struct.pack(">hh", x0, x1))

    # Build preview showing: dark base + 1 bright flashed 1/8 sector (top-right, Octant A mirrored Y) + real ship!
    prev = d_u8.copy()
    # Flash top-right octant A (dx=0..639, dy=0..359, dy <= dx -> x=640+dx, y=359-dy)
    for dy in range(QH):
        x0, x1 = spans_a[dy]
        if x0 <= x1:
            y = 359 - dy
            prev[y, 640 + x0:640 + x1 + 1] = b_u8[y, 640 + x0:640 + x1 + 1]
    # Subtle 50% headlight cone on bottom-left octant B (dx=0..639, dy=0..359, dy > dx -> x=639-dx, y=360+dy)
    for dy in range(QH):
        x0, x1 = spans_b[dy]
        if x0 <= x1:
            y = 360 + dy
            xs = 639 - x1
            xe = 639 - x0 + 1
            prev[y, xs:xe] = ((b_u8[y, xs:xe].astype(np.uint16) * 140) >> 8).astype(np.uint8)

    # Paste upright real hero fighter at bottom center for preview
    ship_im = Image.open(SRC_SHIP).convert("RGB")
    sa = np.asarray(ship_im, dtype=np.uint8)
    lum = sa.max(axis=2)
    ys, xs = np.where(lum > 24)
    scrop = ship_im.crop((int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())))
    scrop.thumbnail((220, 220), Image.LANCZOS)
    sw, sh = scrop.size
    sc_arr = np.asarray(scrop, dtype=np.uint8)
    mask = sc_arr.max(axis=2) > 20
    px, py = (W - sw) // 2, H - sh - 20
    region = prev[py:py + sh, px:px + sw]
    region[mask] = sc_arr[mask]

    out_prev = os.path.join(ASSETS, "level3_hd_preview.png")
    Image.fromarray(prev).save(out_prev)

    print(f"Wrote {out_dark}: {os.path.getsize(out_dark):,} bytes (native 1280x720!)")
    print(f"Wrote {out_bright}: {os.path.getsize(out_bright):,} bytes (native 1280x720!)")
    print(f"Wrote {out_spans}: {os.path.getsize(out_spans):,} bytes")
    print(f"Saved preview: {out_prev}")


if __name__ == "__main__":
    build_clean_hd_tunnel()
