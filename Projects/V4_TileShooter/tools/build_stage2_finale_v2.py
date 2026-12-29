r"""
build_stage2_finale_v2.py - Smooth, coherent Stage 2 Finale (zero wipes, zero ghosted double jaws!):
  - Frames  0..7  : open_f00..f07  (clean cosine dissolve + warm amber throat bloom into open maw)
  - Frames  8..9  : swallow_f02/03 (smooth push-in into the open maw blending straight toward mouth POV)
  - Frames 10..34 : throat_f00..f24 (silky forward perspective zoom through mouth -> tunnel -> stomach)
  - Packs assets/finale/stage2_finale.raw (35 frames @ 1280x720x24 = 96,768,000 bytes)
"""
import os
import math
import numpy as np
from PIL import Image

PROJ = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter"
ART = r"C:\Users\Papa\.gemini\antigravity\brain\341025c7-003c-4728-a9e8-f3e519e92689"
FIN = os.path.join(PROJ, "assets", "finale")
OUT_RAW = os.path.join(FIN, "stage2_finale.raw")
W, H = 1280, 720

SRC_ARENA   = os.path.join(ART, "stage2_boss_arena_clean_1798467324217.jpg")
SRC_OPEN    = os.path.join(ART, "stage2_boss_swallow_keyframe_a_1798492683882.jpg")
SRC_MOUTH   = os.path.join(ART, "xenomorph_mouth_pov_closeup_1798492708641.jpg")
SRC_TUNNEL  = os.path.join(ART, "xenomorph_esophagus_tunnel_1798492687888.jpg")
SRC_STOMACH = os.path.join(ART, "xenomorph_stomach_chamber_1798492754853.jpg")


def load_1280(p):
    return np.array(Image.open(p).convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.float32)


def zoom_frame(img, scale, dx=0.0, dy=0.0, cx_frac=0.5, cy_frac=0.5):
    cw = W / scale
    ch = H / scale
    cx = W * cx_frac + dx
    cy = H * cy_frac + dy
    x0 = max(0.0, min(W - cw, cx - cw * 0.5))
    y0 = max(0.0, min(H - ch, cy - ch * 0.5))
    pil = Image.fromarray(np.clip(np.rint(img), 0, 255).astype(np.uint8))
    return np.array(pil.crop((x0, y0, x0 + cw, y0 + ch)).resize((W, H), Image.LANCZOS), dtype=np.float32)


def cblend(a, b, t):
    w = 0.5 * (1.0 - math.cos(math.pi * max(0.0, min(1.0, t))))
    return a * (1.0 - w) + b * w


def save_jpg(arr, path, q=86):
    u8 = np.clip(np.rint(arr), 0, 255).astype(np.uint8)
    Image.fromarray(u8).save(path, format="JPEG", quality=q, optimize=True)
    return u8


def main():
    os.makedirs(FIN, exist_ok=True)
    arena   = load_1280(SRC_ARENA)
    opened  = load_1280(SRC_OPEN)
    mouth   = load_1280(SRC_MOUTH)
    tunnel  = load_1280(SRC_TUNNEL)
    stomach = load_1280(SRC_STOMACH)

    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    maw_glow = np.exp(-(((xx - 860.0) / 210.0) ** 2 + ((yy - 320.0) / 170.0) ** 2))[:, :, None]
    amber = np.array([255.0, 150.0, 50.0], dtype=np.float32)[None, None, :]

    raw_frames = []

    # 1) Frames 0..7: SINGLE crisp open-mouth boss (ZERO double-head ghosting!)
    #    Warm amber throat glow ignites & subtle camera push-in (1.00 -> 1.06)
    for i in range(8):
        u = i / 7.0
        fr = zoom_frame(opened, 1.0 + 0.06 * u, cx_frac=0.69, cy_frac=0.45)
        glow = 0.08 + 0.28 * math.sin(u * math.pi * 0.5)
        fr = fr + maw_glow * amber * glow
        u8 = save_jpg(fr, os.path.join(FIN, f"open_f{i:02d}.jpg"), q=88)
        raw_frames.append(u8)

    # 2) Frames 8..9: Fast amber swallow flash straight into crisp mouth POV (ZERO ghosting!)
    fr8 = zoom_frame(opened, 1.24, cx_frac=0.69, cy_frac=0.45) + maw_glow * amber * 0.48
    raw_frames.append(save_jpg(fr8, os.path.join(FIN, "snap_f00.jpg"), q=86))
    fr9 = zoom_frame(mouth, 1.04)
    raw_frames.append(save_jpg(fr9, os.path.join(FIN, "snap_f01.jpg"), q=86))

    # 3) Frames 10..34 (25 throat-dive frames): silky forward zoom with gentle breathing (no harsh shake!)
    for i in range(25):
        u = i / 24.0
        sx = math.sin(i * 0.9) * 1.6
        sy = math.cos(i * 1.1) * 1.2
        if i <= 9:
            t = i / 9.0
            fm = zoom_frame(mouth, 1.10 + 1.05 * t, sx, sy)
            if t < 0.6:
                fr = fm
            else:
                bt = (t - 0.6) / 0.4
                ft = zoom_frame(tunnel, 1.0 + 0.16 * bt, sx, sy)
                fr = cblend(fm, ft, bt)
        elif i <= 18:
            t = (i - 9) / 9.0
            ft = zoom_frame(tunnel, 1.16 + 1.18 * t, sx, sy)
            if t < 0.6:
                fr = ft
            else:
                bt = (t - 0.6) / 0.4
                fs = zoom_frame(stomach, 1.0 + 0.14 * bt, sx, sy)
                fr = cblend(ft, fs, bt)
        else:
            t = (i - 18) / 6.0
            fr = zoom_frame(stomach, 1.14 + 0.36 * t, sx * 0.5, sy * 0.5)
            fr = fr * (1.0 + 0.10 * math.sin(t * math.pi))
            if i >= 23:
                fr = fr * (1.0 - ((i - 22) / 3.0) * 0.85)
        u8 = save_jpg(fr, os.path.join(FIN, f"throat_f{i:02d}.jpg"), q=84)
        raw_frames.append(u8)

    assert len(raw_frames) == 35
    with open(OUT_RAW, "wb") as f:
        for u8 in raw_frames:
            f.write(u8.tobytes())
    sz = os.path.getsize(OUT_RAW)
    print(f"Wrote {OUT_RAW}: {sz:,} bytes ({sz/1048576:.2f} MiB, 35 coherent smooth frames!)")


if __name__ == "__main__":
    main()
