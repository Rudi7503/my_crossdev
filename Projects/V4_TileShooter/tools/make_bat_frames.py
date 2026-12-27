"""
make_bat_frames.py - Extract 4 animated 80x64 RGB888 frames for the Giger Bio-Leech Bat
Preserves glowing violet wing veins while converting pure #FF00FF background to exact colorkey.
Outputs:
  - assets/bat_f0.bin (hanging / folded wings)
  - assets/bat_f1.bin (dive / wings high)
  - assets/bat_f2.bin (flap / wings dipped)
  - assets/bat_f3.bin (latched / violet energy drain pulse!)
"""
import os
import numpy as np
from PIL import Image

SRC = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33\bio_leech_bat_sprite_v2_1798361685534.jpg"
OUT = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
W, H = 80, 64
KEY = np.array([255, 0, 255], dtype=np.uint8)


def is_bg_magenta(rgb):
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    # Strict pure magenta background test so internal glowing violet veins stay 100% intact!
    return (r > 190) & (b > 190) & (g < 85) & ((r - g) > 130) & ((b - g) > 130)


def fit_to_canvas(rgba_pil, scale_x=1.0, scale_y=1.0, rot=0.0, y_off=0):
    p = rgba_pil.rotate(rot, expand=True, resample=Image.BICUBIC)
    pw, ph = p.size
    sc = min((W - 4) / pw, (H - 4) / ph)
    nw = max(1, int(round(pw * sc * scale_x)))
    nh = max(1, int(round(ph * sc * scale_y)))
    nw = min(W, nw)
    nh = min(H, nh)
    p = p.resize((nw, nh), Image.LANCZOS)
    c = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    c.paste(p, ((W - nw) // 2, max(0, min(H - nh, (H - nh) // 2 + y_off))))
    arr = np.array(c, dtype=np.uint8)
    bg = arr[:, :, 3] < 160
    rgb = arr[:, :, :3].copy()
    rgb[bg] = KEY
    acc = (~bg) & (rgb[:, :, 0] == 255) & (rgb[:, :, 1] == 0) & (rgb[:, :, 2] == 255)
    rgb[acc, 1] = 4
    return rgb, ~bg


def main():
    arr = np.array(Image.open(SRC).convert("RGB"), dtype=np.uint8)
    bg = is_bg_magenta(arr)
    fg = ~bg
    ys, xs = np.where(fg)
    sub = arr[ys.min():ys.max()+1, xs.min():xs.max()+1].copy()
    sub_bg = is_bg_magenta(sub)
    rgba = np.zeros((sub.shape[0], sub.shape[1], 4), dtype=np.uint8)
    rgba[:, :, :3] = sub
    rgba[:, :, 3] = np.where(sub_bg, 0, 255).astype(np.uint8)
    pil = Image.fromarray(rgba, "RGBA")

    # f0: hanging / upside-down folded silhouette on ceiling
    f0, _ = fit_to_canvas(pil.transpose(Image.FLIP_TOP_BOTTOM), scale_x=0.84, scale_y=0.96, rot=6.0)
    # f1: diving / wings spread high
    f1, _ = fit_to_canvas(pil, scale_x=1.0, scale_y=1.02, rot=12.0, y_off=-1)
    # f2: flapping / wings dipped & compressed
    f2, _ = fit_to_canvas(pil, scale_x=1.02, scale_y=0.84, rot=-6.0, y_off=2)
    # f3: latched / pulsing violet energy drain!
    f3, fg3 = fit_to_canvas(pil, scale_x=0.98, scale_y=0.94, rot=-10.0)
    f3f = f3.astype(np.float32)
    violet = fg3 & (f3[:, :, 2] > f3[:, :, 1] + 20)
    f3f[violet, 0] = np.clip(f3f[violet, 0] + 65.0, 0, 255)
    f3f[violet, 2] = np.clip(f3f[violet, 2] + 95.0, 0, 255)
    f3 = f3f.astype(np.uint8)
    f3[~fg3] = KEY

    for i, fr in enumerate([f0, f1, f2, f3]):
        out = os.path.join(OUT, f"bat_f{i}.bin")
        with open(out, "wb") as fp:
            fp.write(fr.tobytes())
        print(f"Wrote {out} ({fr.nbytes} bytes)")


if __name__ == "__main__":
    main()
