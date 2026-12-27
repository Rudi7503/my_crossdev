"""make_m3_sprites.py - Convert Nano Banana M3 sprites to exact #FF00FF colorkey RGB888 bins."""
import os
import numpy as np
from PIL import Image

ART = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33"
OUT = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
KEY = np.array([255, 0, 255], dtype=np.uint8)


def is_bg_magenta(rgb):
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    return (r > 180) & (b > 180) & (g < 95) & ((r - g) > 110) & ((b - g) > 110)


def convert(src_name, dst_name, tw, th, flip_v=False, align_bottom=False, align_top=False):
    arr = np.array(Image.open(os.path.join(ART, src_name)).convert("RGB"), dtype=np.uint8)
    bg = is_bg_magenta(arr)
    ys, xs = np.where(~bg)
    sub = arr[ys.min():ys.max()+1, xs.min():xs.max()+1].copy()
    sub_bg = is_bg_magenta(sub)
    rgba = np.zeros((sub.shape[0], sub.shape[1], 4), dtype=np.uint8)
    rgba[:, :, :3] = sub
    rgba[:, :, 3] = np.where(sub_bg, 0, 255).astype(np.uint8)
    pil = Image.fromarray(rgba, "RGBA")
    if flip_v:
        pil = pil.transpose(Image.FLIP_TOP_BOTTOM)
    pw, ph = pil.size
    sc = min((tw - 2) / pw, (th - 2) / ph)
    nw, nh = max(1, int(round(pw * sc))), max(1, int(round(ph * sc)))
    pil = pil.resize((nw, nh), Image.LANCZOS)
    c = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    px = (tw - nw) // 2
    py = (th - nh) if align_bottom else (0 if align_top else (th - nh) // 2)
    c.paste(pil, (px, py))
    out_a = np.array(c, dtype=np.uint8)
    obg = out_a[:, :, 3] < 160
    rgb = out_a[:, :, :3].copy()
    rgb[obg] = KEY
    acc = (~obg) & (rgb[:, :, 0] == 255) & (rgb[:, :, 1] == 0) & (rgb[:, :, 2] == 255)
    rgb[acc, 1] = 4
    p = os.path.join(OUT, dst_name)
    with open(p, "wb") as fp:
        fp.write(rgb.tobytes())
    print(f"Wrote {dst_name}: {tw}x{th} ({rgb.nbytes} bytes)")


if __name__ == "__main__":
    convert("p_carrier_sprite_1798364077738.jpg", "carrier.bin", 72, 48)
    convert("biomechanical_turret_sprite_1798364079570.jpg", "turret_dn.bin", 56, 48, align_bottom=True)
    convert("biomechanical_turret_sprite_1798364079570.jpg", "turret_up.bin", 56, 48, flip_v=True, align_top=True)
    convert("biomech_midboss_sprite_1798364079005.jpg", "midboss.bin", 192, 160)
