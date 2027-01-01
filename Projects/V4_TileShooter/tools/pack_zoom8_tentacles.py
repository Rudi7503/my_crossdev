r"""
pack_zoom8_tentacles.py - Packs 8 base images for Stage 2 Finale Live-Zoom:
  0..2 = open_t0/t1/t2   (3-frame ping-pong outer boss tentacles!)
  3..5 = mouth_t0/t1/t2  (3-frame ping-pong INNER throat/Schlund tentacles!)
  6    = tunnel          (xenomorph_esophagus_tunnel)
  7    = stomach         (xenomorph_stomach_chamber)

  Outputs:
    assets/finale/stage2_zoom8.raw       (8 x 1280x720x3 = 22,118,400 bytes = 21.09 MiB)
    assets/finale/mouth_tent_preview.png (side-by-side comparison of mouth_t0/t1/t2)
"""
import os
import numpy as np
from PIL import Image

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.environ.get("TILE_ART", os.path.join(os.path.dirname(__file__), "inputs"))
OUT_RAW = os.path.join(PROJ, "assets", "finale", "stage2_zoom8.raw")
OUT_PREV = os.path.join(PROJ, "assets", "finale", "mouth_tent_preview.png")
W, H = 1280, 720

SRC_OPEN    = os.path.join(ART, "stage2_boss_swallow_keyframe_a_1798492683882.jpg")
SRC_MOUTH   = os.path.join(ART, "xenomorph_mouth_pov_closeup_1798492708641.jpg")
SRC_TUNNEL  = os.path.join(ART, "xenomorph_esophagus_tunnel_1798492687888.jpg")
SRC_STOMACH = os.path.join(ART, "xenomorph_stomach_chamber_1798492754853.jpg")


def bilinear_sample(img, map_x, map_y):
    mx = np.clip(map_x, 0.0, W - 1.001)
    my = np.clip(map_y, 0.0, H - 1.001)
    x0 = np.floor(mx).astype(np.int32)
    y0 = np.floor(my).astype(np.int32)
    fx = (mx - x0)[:, :, None]
    fy = (my - y0)[:, :, None]
    c00 = img[y0, x0]
    c10 = img[y0, x0 + 1]
    c01 = img[y0 + 1, x0]
    c11 = img[y0 + 1, x0 + 1]
    return (c00 * (1.0 - fx) + c10 * fx) * (1.0 - fy) + (c01 * (1.0 - fx) + c11 * fx) * fy


def smoothstep(edge0, edge1, x):
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def make_open_tentacle(open_f32, amp_y, amp_x, phase, glow_boost=0.0):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    m_left = smoothstep(435.0, 485.0, xx)
    m_right = 1.0 - smoothstep(755.0, 865.0, xx)
    y_top = 285.0 - (xx - 480.0) * 0.03
    m_top = smoothstep(y_top - 12.0, y_top + 28.0, yy)
    y_bot = 468.0 + np.clip((xx - 560.0) * 0.16, 0.0, 40.0)
    m_bot = 1.0 - smoothstep(y_bot - 26.0, y_bot + 16.0, yy)
    mask = m_left * m_right * m_top * m_bot

    reach = np.clip((855.0 - xx) / 390.0, 0.0, 1.0)
    wave_y = np.sin(xx * 0.028 + phase) * 0.72 + np.sin(yy * 0.045 - phase * 1.1) * 0.28
    wave_x = np.cos(yy * 0.035 + phase * 0.9)
    dy = mask * reach * wave_y * amp_y
    dx = mask * reach * wave_x * amp_x

    warped = bilinear_sample(open_f32, xx - dx, yy - dy)
    if glow_boost > 0.0:
        inner = np.exp(-(((xx - 785.0) / 140.0) ** 2 + ((yy - 355.0) / 100.0) ** 2))[:, :, None]
        amber = np.array([255.0, 140.0, 45.0], dtype=np.float32)[None, None, :]
        warped = warped + inner * amber * glow_boost
    return np.clip(np.rint(warped), 0, 255).astype(np.uint8)


def make_mouth_tentacle(mouth_f32, swirl_amp, radial_amp, phase, glow_boost=0.0):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    nx = (xx - 640.0) / 395.0
    ny = (yy - 365.0) / 235.0
    r = np.sqrt(nx * nx + ny * ny)
    theta = np.arctan2(ny, nx)

    # Strictly inside the teeth ring (r < 0.98) and gently tapered at outer jaw wall
    m_outer = 1.0 - smoothstep(0.68, 1.02, r)
    # Keep bright core & inner throat rings smooth
    m_inner = smoothstep(0.14, 0.34, r)
    mask = m_outer * m_inner

    # Swirl + peristaltic wave so all throat tentacles writhe & curl inward!
    tang = np.sin(theta * 5.0 + phase + r * 3.5) * swirl_amp
    rad  = np.cos(theta * 4.0 - phase * 0.9 + r * 4.0) * radial_amp

    # Convert polar displacement to (dx, dy)
    ux = nx / (r + 1e-4)
    uy = ny / (r + 1e-4)
    tx = -uy
    ty = ux
    dx = mask * (tx * tang + ux * rad)
    dy = mask * (ty * tang + uy * rad)

    warped = bilinear_sample(mouth_f32, xx - dx, yy - dy)
    if glow_boost > 0.0:
        core = np.exp(-(r / 0.26) ** 2)[:, :, None]
        amber = np.array([255.0, 165.0, 60.0], dtype=np.float32)[None, None, :]
        warped = warped + core * amber * glow_boost
    return np.clip(np.rint(warped), 0, 255).astype(np.uint8)


def main():
    os.makedirs(os.path.dirname(OUT_RAW), exist_ok=True)
    open_img = Image.open(SRC_OPEN).convert("RGB").resize((W, H), Image.LANCZOS)
    open_f32 = np.asarray(open_img, dtype=np.float32)
    ot0 = np.asarray(open_img, dtype=np.uint8)
    ot1 = make_open_tentacle(open_f32, amp_y=14.0, amp_x=6.0, phase=0.9, glow_boost=0.06)
    ot2 = make_open_tentacle(open_f32, amp_y=22.0, amp_x=10.0, phase=2.6, glow_boost=0.14)

    mouth_img = Image.open(SRC_MOUTH).convert("RGB").resize((W, H), Image.LANCZOS)
    mouth_f32 = np.asarray(mouth_img, dtype=np.float32)
    mt0 = np.asarray(mouth_img, dtype=np.uint8)
    mt1 = make_mouth_tentacle(mouth_f32, swirl_amp=7.0, radial_amp=4.5, phase=1.0, glow_boost=0.07)
    mt2 = make_mouth_tentacle(mouth_f32, swirl_amp=13.0, radial_amp=7.5, phase=2.4, glow_boost=0.14)

    # Side-by-side preview of mouth interior (200..1080, 90..630) resized for crisp check
    crops = [Image.fromarray(a[90:630, 200:1080]).resize((440, 270), Image.LANCZOS) for a in (mt0, mt1, mt2)]
    prev = Image.new("RGB", (440 * 3, 270))
    for i, c in enumerate(crops):
        prev.paste(c, (i * 440, 0))
    prev.save(OUT_PREV)
    print(f"Saved preview: {OUT_PREV} ({prev.size})")

    tunnel  = np.asarray(Image.open(SRC_TUNNEL).convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.uint8)
    stomach = np.asarray(Image.open(SRC_STOMACH).convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.uint8)

    items = [("open_t0", ot0), ("open_t1", ot1), ("open_t2", ot2),
             ("mouth_t0", mt0), ("mouth_t1", mt1), ("mouth_t2", mt2),
             ("tunnel", tunnel), ("stomach", stomach)]
    with open(OUT_RAW, "wb") as f:
        for name, arr in items:
            f.write(arr.tobytes())
            print(f"  packed {name:9s}: {arr.shape} ({arr.nbytes:,} bytes)")
    sz = os.path.getsize(OUT_RAW)
    print(f"Wrote {OUT_RAW}: {sz:,} bytes ({sz/1048576:.2f} MiB)")


if __name__ == "__main__":
    main()
