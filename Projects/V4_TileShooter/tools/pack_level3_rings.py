r"""
pack_level3_rings.py - Builds the crisp circular 720x720 Bio-Gut Ring Master:
  - Source wall : media_1798574943794_6bc3ca04.jpg (dripping green slime + fused starships!)
  - Source ship : media_1798574950330_02344ae1.jpg (pure black background cutout!)

  Outputs:
    assets/level3_ring_720.raw     : 720x720x3 (1,555,200 B = 1.48 MiB) organic ring wall
                                     (transparent/black outside r>356 and inside r<215!)
    assets/level3_rings_preview.png: 1280x720 preview with BLACK side bars + 3 nested rings
                                     (far 20%, mid 50%, near 95%) each with a 1/8 gap + hero ship!
"""
import os
import math
import numpy as np
from PIL import Image, ImageEnhance

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(PROJ, "assets")

SRC_WALL = os.environ.get("TILE_SRC_WALL", os.path.join(os.path.dirname(__file__), "inputs", "src_wall.jpg"))
SRC_SHIP = os.environ.get("TILE_SRC_SHIP", os.path.join(os.path.dirname(__file__), "inputs", "src_ship.jpg"))
S = 720


def build_ring_master():
    im = Image.open(SRC_WALL).convert("RGB").resize((1280, 720), Image.LANCZOS)
    arr = np.asarray(im, dtype=np.float32)

    # Extract clean dripping bio-gut top half (zero hero ship!), mirror vertically into full 720x720 square
    # Center-crop horizontally to preserve the rich arched sides (slime left + fused wrecks right!)
    top = arr[:360, :].copy()
    # Resize horizontally 1280->720 to pack both awesome curved arches around the 720x720 circle!
    top720 = np.asarray(Image.fromarray(np.clip(top, 0, 255).astype(np.uint8)).resize((S, 360), Image.LANCZOS), dtype=np.float32)
    full = np.empty((S, S, 3), dtype=np.float32)
    full[:360, :] = top720
    full[360:, :] = top720[::-1, :]

    # Enhance vividness so even 20%/50% depth rings read unmistakably!
    pil = Image.fromarray(np.clip(full, 0, 255).astype(np.uint8))
    pil = ImageEnhance.Brightness(pil).enhance(1.55)
    pil = ImageEnhance.Contrast(pil).enhance(1.22)
    pil = ImageEnhance.Color(pil).enhance(1.25)
    tex = np.asarray(pil, dtype=np.float32)

    # Carve crisp circular ring:
    #   Outer radius = 356 px (fits inside 720x720 with 4px clean black margin)
    #   Inner radius = 215 px (thick fleshy ring wall = 141 px wide; leaves hollow center!)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    dx = xx - 359.5
    dy = yy - 359.5
    r = np.sqrt(dx * dx + dy * dy)
    ang = np.arctan2(dy, dx)

    # Subtle organic fleshy ripple along the inner rim (never flat geometric!)
    inner_r = 205.0 + 14.0 * np.sin(ang * 8.0) + 8.0 * np.cos(ang * 13.0)
    outer_r = 356.0

    in_ring = (r >= inner_r) & (r <= outer_r)

    # Add subtle rounded bevel shading along inner & outer edges so the 3 rings separate sharply!
    edge_in = np.clip((r - inner_r) / 28.0, 0.25, 1.0)
    edge_out = np.clip((outer_r - r) / 22.0, 0.30, 1.0)
    rim_glow = np.exp(-((r - inner_r) / 14.0) ** 2) * 0.42
    bevel = edge_in * edge_out

    ring = tex * bevel[:, :, None] + rim_glow[:, :, None] * np.array([150.0, 195.0, 95.0], dtype=np.float32)
    ring = np.clip(ring, 0, 255)
    # Pure black (0,0,0) outside ring and inside hole = super fast colorkey/skip!
    ring[~in_ring] = 0.0
    # Avoid accidental exact (0,0,0) inside the real wall so only true empty space is skipped
    inside_zero = in_ring & (ring.max(axis=2) < 4.0)
    ring[inside_zero] = [6.0, 5.0, 4.0]

    u8 = np.rint(ring).astype(np.uint8)
    out_raw = os.path.join(ASSETS, "level3_ring_720.raw")
    u8.tofile(out_raw)

    # Build 1280x720 preview with BLACK side bars + 3 concentric rings (each with 1/8 gap!)
    canvas = np.zeros((720, 1280, 3), dtype=np.uint8)
    cx_scr, cy_scr = 640, 360

    def sector_of(dx_arr, dy_arr):
        a = (np.arctan2(dy_arr, dx_arr) + np.pi) / (2.0 * np.pi)
        return (np.floor(a * 8.0).astype(np.int32)) & 7

    def draw_sim_ring(scale, bright, gap_sec):
        sz = max(32, int(round(S * scale)))
        rs = np.asarray(Image.fromarray(u8).resize((sz, sz), Image.LANCZOS), dtype=np.float32)
        sy0 = cy_scr - sz // 2
        sx0 = cx_scr - sz // 2
        ry, rx = np.mgrid[0:sz, 0:sz].astype(np.float32)
        sec = sector_of(rx - sz * 0.5, ry - sz * 0.5)
        mask = (rs.max(axis=2) > 2.0) & (sec != gap_sec)
        # Subtle glowing edge highlight along the 1/8 opening borders so gap is unmistakable!
        lit = np.clip(rs * bright, 0, 255).astype(np.uint8)
        dst = canvas[sy0:sy0 + sz, sx0:sx0 + sz]
        dst[mask] = lit[mask]

    # Far ring (gap sector 4), Mid ring (gap sector 5), Near ring (gap sector 6)
    draw_sim_ring(0.42, 0.25, 4)
    draw_sim_ring(0.69, 0.55, 5)
    draw_sim_ring(0.98, 0.98, 6)

    # Paste hero ship at bottom sector 6!
    ship_im = Image.open(SRC_SHIP).convert("RGB")
    sa = np.asarray(ship_im, dtype=np.uint8)
    ys, xs = np.where(sa.max(axis=2) > 24)
    scrop = ship_im.crop((int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())))
    scrop.thumbnail((160, 160), Image.LANCZOS)
    sw, sh = scrop.size
    sc_arr = np.asarray(scrop, dtype=np.uint8)
    sm = sc_arr.max(axis=2) > 20
    px, py = 640 - sw // 2 - 70, 560 - sh // 2
    reg = canvas[py:py + sh, px:px + sw]
    reg[sm] = sc_arr[sm]

    out_prev = os.path.join(ASSETS, "level3_rings_preview.png")
    Image.fromarray(canvas).save(out_prev)

    print(f"Wrote {out_raw}: {os.path.getsize(out_raw):,} bytes (720x720x3)")
    print(f"Saved preview: {out_prev}")


if __name__ == "__main__":
    build_ring_master()
