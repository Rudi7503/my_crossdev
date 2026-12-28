r"""
build_stage2_finale.py - Generate the complete Stage 2 End-Boss Finale sequence:
  - 4 swallow sequence frames (1280x720 JPEG): assets/finale/swallow_f00..f03.jpg
  - 25 smooth pre-rendered 1280x720 throat-dive frames: assets/finale/throat_f00..f24.jpg
  - Optional A6000 raw RGB888 pack (--raw): assets/finale/throat_seq.raw (69,120,000 bytes)
"""
import os
import sys
import math
import numpy as np
from PIL import Image

PROJ = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter"
ART = r"C:\Users\Papa\.gemini\antigravity\brain\341025c7-003c-4728-a9e8-f3e519e92689"
OUT_DIR = os.path.join(PROJ, "assets", "finale")

W, H = 1280, 720

SRC_ARENA   = os.path.join(ART, "stage2_boss_arena_clean_1798467324217.jpg")
SRC_SWALLOW_A = os.path.join(ART, "stage2_boss_swallow_keyframe_a_1798492683882.jpg")
SRC_SWALLOW_B = os.path.join(ART, "stage2_boss_swallow_keyframe_b_1798492795856.jpg")

SRC_MOUTH   = os.path.join(ART, "xenomorph_mouth_pov_closeup_1798492708641.jpg")
SRC_TUNNEL  = os.path.join(ART, "xenomorph_esophagus_tunnel_1798492687888.jpg")
SRC_STOMACH = os.path.join(ART, "xenomorph_stomach_chamber_1798492754853.jpg")


def load_1280(path):
    return np.array(Image.open(path).convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.float32)


def zoom_frame(img, scale, dx=0.0, dy=0.0, cx_frac=0.5, cy_frac=0.5):
    """Smooth centered perspective zoom using Lanczos crop & resize."""
    cw = W / scale
    ch = H / scale
    cx = W * cx_frac + dx
    cy = H * cy_frac + dy
    x0 = max(0.0, min(W - cw, cx - cw * 0.5))
    y0 = max(0.0, min(H - ch, cy - ch * 0.5))
    pil = Image.fromarray(np.clip(np.rint(img), 0, 255).astype(np.uint8))
    cropped = pil.crop((x0, y0, x0 + cw, y0 + ch)).resize((W, H), Image.LANCZOS)
    return np.array(cropped, dtype=np.float32)


def cosine_blend(a, b, t):
    w = 0.5 * (1.0 - math.cos(math.pi * max(0.0, min(1.0, t))))
    return a * (1.0 - w) + b * w


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    write_raw = "--raw" in sys.argv
    print("=== build_stage2_finale.py ===")

    # 1) Swallow sequence (4 key beats in full 1280x720)
    arena = load_1280(SRC_ARENA)
    sw_a  = load_1280(SRC_SWALLOW_A)
    sw_b  = load_1280(SRC_SWALLOW_B)
    # f03: Dramatic close-up snap on boss jaws (slight flash + zoom toward mouth)
    sw_snap = zoom_frame(sw_a, scale=1.35, cx_frac=0.72, cy_frac=0.47) * 0.72
    sw_frames = [arena, sw_a, sw_b, sw_snap]
    for i, fr in enumerate(sw_frames):
        p = os.path.join(OUT_DIR, f"swallow_f{i:02d}.jpg")
        Image.fromarray(np.clip(np.rint(fr), 0, 255).astype(np.uint8)).save(p, format="JPEG", quality=88, optimize=True)
    print(f"  Wrote 4 swallow frames (swallow_f00..f03.jpg)")

    # 2) 25 smooth pre-rendered 1280x720 throat-dive frames!
    mouth   = load_1280(SRC_MOUTH)
    tunnel  = load_1280(SRC_TUNNEL)
    stomach = load_1280(SRC_STOMACH)

    raw_f = open(os.path.join(OUT_DIR, "throat_seq.raw"), "wb") if write_raw else None
    total_jpg = 0

    for i in range(25):
        u = i / 24.0  # 0.0 -> 1.0
        # Subtle organic breathing / gulp camera shake
        shake_x = math.sin(i * 1.9) * (6.0 * (1.0 - 0.5 * u))
        shake_y = math.cos(i * 2.5) * (5.0 * (1.0 - 0.5 * u))

        if i <= 9:
            # Beat A: Mouth entrance -> zooming right through fangs into glowing throat
            t = i / 9.0
            f_m = zoom_frame(mouth, 1.0 + 1.25 * (t ** 1.15), shake_x, shake_y)
            if t < 0.55:
                fr = f_m
            else:
                bt = (t - 0.55) / 0.45
                f_t = zoom_frame(tunnel, 1.0 + 0.18 * bt, shake_x * 0.7, shake_y * 0.7)
                fr = cosine_blend(f_m, f_t, bt)
        elif i <= 18:
            # Beat B: Rushing down the wet ribbed esophagus tunnel
            t = (i - 9) / 9.0
            f_t = zoom_frame(tunnel, 1.18 + 1.35 * (t ** 1.1), shake_x * 0.8, shake_y * 0.8)
            if t < 0.55:
                fr = f_t
            else:
                bt = (t - 0.55) / 0.45
                f_s = zoom_frame(stomach, 1.0 + 0.14 * bt, shake_x * 0.5, shake_y * 0.5)
                fr = cosine_blend(f_t, f_s, bt)
        else:
            # Beat C: Emerge into glowing molten-gold stomach chamber + brief fade to black on final 2 frames
            t = (i - 18) / 6.0
            fr = zoom_frame(stomach, 1.14 + 0.42 * t, shake_x * 0.4, shake_y * 0.4)
            # Warm golden climax pulse right before fade
            pulse = 1.0 + 0.12 * math.sin(t * math.pi)
            fr = fr * pulse
            if i >= 23:
                fade = 1.0 - ((i - 22) / 3.0) * 0.85
                fr = fr * fade

        u8 = np.clip(np.rint(fr), 0, 255).astype(np.uint8)
        jp = os.path.join(OUT_DIR, f"throat_f{i:02d}.jpg")
        Image.fromarray(u8).save(jp, format="JPEG", quality=82, optimize=True)
        total_jpg += os.path.getsize(jp)
        if raw_f is not None:
            raw_f.write(u8.tobytes())

    if raw_f is not None:
        raw_f.close()
        rp = os.path.join(OUT_DIR, "throat_seq.raw")
        print(f"  Wrote {rp}: {os.path.getsize(rp)/1048576:.2f} MiB")

    print(f"  Wrote 25 throat-dive frames (throat_f00..f24.jpg, total={total_jpg/1048576:.2f} MiB)")


if __name__ == "__main__":
    main()
