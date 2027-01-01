r"""
pack_zoom4_raw.py - Pack the 4 Stage 2 finale base keyframes into a single compact file:
  assets/finale/stage2_zoom4.raw = 4 x 1280x720x3 RGB888 = 11,059,200 bytes (10.55 MiB)
  (8.8x smaller than stage2_finale.raw's 96,768,000 bytes / 92.29 MiB!)
  Order:
    0 = opened  (stage2_boss_swallow_keyframe_a)
    1 = mouth   (xenomorph_mouth_pov_closeup)
    2 = tunnel  (xenomorph_esophagus_tunnel)
    3 = stomach (xenomorph_stomach_chamber)
"""
import os
import numpy as np
from PIL import Image

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.environ.get("TILE_ART", os.path.join(os.path.dirname(__file__), "inputs"))
OUT = os.path.join(PROJ, "assets", "finale", "stage2_zoom4.raw")
W, H = 1280, 720

SRCS = [
    ("opened",  os.path.join(ART, "stage2_boss_swallow_keyframe_a_1798492683882.jpg")),
    ("mouth",   os.path.join(ART, "xenomorph_mouth_pov_closeup_1798492708641.jpg")),
    ("tunnel",  os.path.join(ART, "xenomorph_esophagus_tunnel_1798492687888.jpg")),
    ("stomach", os.path.join(ART, "xenomorph_stomach_chamber_1798492754853.jpg")),
]


def main():
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "wb") as f:
        for name, path in SRCS:
            im = Image.open(path).convert("RGB").resize((W, H), Image.LANCZOS)
            arr = np.asarray(im, dtype=np.uint8)
            f.write(arr.tobytes())
            print(f"  packed {name:8s}: {arr.shape} ({arr.nbytes:,} bytes)")
    sz = os.path.getsize(OUT)
    print(f"Wrote {OUT}: {sz:,} bytes ({sz/1048576:.2f} MiB)")


if __name__ == "__main__":
    main()
