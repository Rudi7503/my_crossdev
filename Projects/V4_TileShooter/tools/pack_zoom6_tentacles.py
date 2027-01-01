r"""
pack_zoom6_tentacles.py - Packs 6 base images for the Stage 2 Finale Live-Zoom Engine:
  0 = open_t0  (neutral open-mouth boss)
  1 = open_t1  (tentacles mid-wave — 3-frame ping-pong!)
  2 = open_t2  (tentacles full-wave — 3-frame ping-pong!)
  3 = mouth    (xenomorph_mouth_pov_closeup)
  4 = tunnel   (xenomorph_esophagus_tunnel)
  5 = stomach  (xenomorph_stomach_chamber)

  Outputs:
    assets/finale/stage2_zoom6.raw  (6 x 1280x720x3 = 16,588,800 bytes = 15.82 MiB)
    assets/finale/tentacle_preview.png (crop comparison of open_t0 / open_t1 / open_t2)
"""
import os
import math
import numpy as np
from PIL import Image

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.environ.get("TILE_ART", os.path.join(os.path.dirname(__file__), "inputs"))
OUT_RAW = os.path.join(PROJ, "assets", "finale", "stage2_zoom6.raw")
OUT_PREV = os.path.join(PROJ, "assets", "finale", "tentacle_preview.png")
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
    top = c00 * (1.0 - fx) + c10 * fx
    bot = c01 * (1.0 - fx) + c11 * fx
    return top * (1.0 - fy) + bot * fy


def smoothstep(edge0, edge1, x):
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def make_tentacle_frame(open_f32, amp_y, amp_x, phase, glow_boost=0.0):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)

    # Soft mask strictly over the tentacles sticking out of the maw (x=445..865, y=268..490)
    # Tapered to 0 near upper teeth (y<280), lower jaw diagonal, and right throat anchor (x>835)
    m_left = smoothstep(435.0, 485.0, xx)
    m_right = 1.0 - smoothstep(755.0, 865.0, xx)
    # Upper boundary follows gentle slope under upper teeth
    y_top = 285.0 - (xx - 480.0) * 0.03
    m_top = smoothstep(y_top - 12.0, y_top + 28.0, yy)
    # Lower boundary avoids the solid lower jaw on the right
    y_bot = 468.0 + np.clip((xx - 560.0) * 0.16, 0.0, 40.0)
    m_bot = 1.0 - smoothstep(y_bot - 26.0, y_bot + 16.0, yy)

    mask = m_left * m_right * m_top * m_bot

    # Multi-frequency organic wave: tips whip further than base!
    reach = np.clip((855.0 - xx) / 390.0, 0.0, 1.0)
    wave_y = np.sin(xx * 0.028 + phase) * 0.72 + np.sin(yy * 0.045 - phase * 1.1) * 0.28
    wave_x = np.cos(yy * 0.035 + phase * 0.9)

    dy = mask * reach * wave_y * amp_y
    dx = mask * reach * wave_x * amp_x

    warped = bilinear_sample(open_f32, xx - dx, yy - dy)

    # Subtle wet amber throat pulse on the inner tentacles
    if glow_boost > 0.0:
        inner = np.exp(-(((xx - 785.0) / 140.0) ** 2 + ((yy - 355.0) / 100.0) ** 2))[:, :, None]
        amber = np.array([255.0, 140.0, 45.0], dtype=np.float32)[None, None, :]
        warped = warped + inner * amber * glow_boost

    return np.clip(np.rint(warped), 0, 255).astype(np.uint8)


def main():
    os.makedirs(os.path.dirname(OUT_RAW), exist_ok=True)
    open_img = Image.open(SRC_OPEN).convert("RGB").resize((W, H), Image.LANCZOS)
    open_f32 = np.asarray(open_img, dtype=np.float32)

    t0 = np.asarray(open_img, dtype=np.uint8)
    t1 = make_tentacle_frame(open_f32, amp_y=14.0, amp_x=6.0, phase=0.9, glow_boost=0.06)
    t2 = make_tentacle_frame(open_f32, amp_y=22.0, amp_x=10.0, phase=2.6, glow_boost=0.14)

    # Save visual diff preview of tentacle crop (430..900, 230..530)
    crops = [Image.fromarray(a[230:530, 430:900]) for a in (t0, t1, t2)]
    cw, ch = crops[0].size
    prev = Image.new("RGB", (cw * 3, ch))
    for i, c in enumerate(crops):
        prev.paste(c, (i * cw, 0))
    prev.save(OUT_PREV)
    print(f"Saved preview: {OUT_PREV} ({prev.size})")

    mouth   = np.asarray(Image.open(SRC_MOUTH).convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.uint8)
    tunnel  = np.asarray(Image.open(SRC_TUNNEL).convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.uint8)
    stomach = np.asarray(Image.open(SRC_STOMACH).convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.uint8)

    items = [("open_t0", t0), ("open_t1", t1), ("open_t2", t2),
             ("mouth", mouth), ("tunnel", tunnel), ("stomach", stomach)]
    with open(OUT_RAW, "wb") as f:
        for name, arr in items:
            f.write(arr.tobytes())
            print(f"  packed {name:8s}: {arr.shape} ({arr.nbytes:,} bytes)")
    sz = os.path.getsize(OUT_RAW)
    print(f"Wrote {OUT_RAW}: {sz:,} bytes ({sz/1048576:.2f} MiB)")


if __name__ == "__main__":
    main()
