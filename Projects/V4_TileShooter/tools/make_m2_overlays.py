"""
make_m2_overlays.py - Generate crisp arcade Title Screen + Pause / Game Over / Stage Clear overlays
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont

SRC = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33\title_key_art_v2_1798363420610.jpg"
OUT = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
PREVIEW = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33\scratch\title_preview.png"
KEY = (255, 0, 255)


def load_font(size):
    for fp in [
        r"C:\Windows\Fonts\impact.ttf",
        r"C:\Windows\Fonts\ariblk.ttf",
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\consolab.ttf",
    ]:
        if os.path.exists(fp):
            return ImageFont.truetype(fp, size)
    return ImageFont.load_default()


def draw_outlined(draw, pos, text, font, fill, outline=(10, 14, 22), width=4, anchor="la"):
    draw.text(pos, text, font=font, fill=fill, stroke_width=width, stroke_fill=outline, anchor=anchor)


def make_title():
    img = Image.open(SRC).convert("RGB").resize((1280, 720), Image.LANCZOS)
    draw = ImageDraw.Draw(img)
    f_big = load_font(86)
    f_sub = load_font(28)
    f_sm = load_font(22)
    draw_outlined(draw, (48, 36), "V4 TILESHOOTER", f_big, (225, 240, 255), (12, 24, 48), 6)
    draw_outlined(draw, (54, 134), "BIO-SECTOR I   //   APOLLO 68080   1280x720 24BIT", f_sub, (255, 176, 64), (16, 12, 10), 3)
    # Subtle dark pill at bottom for crisp control hints
    bar = Image.new("RGBA", (1280, 52), (8, 12, 20, 180))
    img_rgba = img.convert("RGBA")
    img_rgba.paste(bar, (0, 668), bar)
    img = img_rgba.convert("RGB")
    draw = ImageDraw.Draw(img)
    draw_outlined(draw, (640, 694), "BT1 / SPACE: FIRE & BEAM     BT2 / F: FORCE POD     P: PAUSE     ESC: QUIT", f_sm, (175, 220, 255), (6, 10, 18), 2, anchor="mm")
    img.save(PREVIEW)
    with open(os.path.join(OUT, "title.raw"), "wb") as fp:
        fp.write(np.array(img, dtype=np.uint8).tobytes())
    print("Wrote title.raw (2764800 bytes) + preview")


def make_banner(name, w, h, line1, line2, col1, col2):
    img = Image.new("RGB", (w, h), KEY)
    d = ImageDraw.Draw(img)
    # Rounded dark metallic panel (no #FF00FF inside)
    d.rounded_rectangle([4, 4, w - 5, h - 5], radius=14, fill=(14, 20, 32), outline=col1, width=3)
    f1 = load_font(54 if h >= 100 else 44)
    f2 = load_font(20)
    if line2:
        draw_outlined(d, (w // 2, h // 2 - 14), line1, f1, col1, (6, 10, 18), 3, anchor="mm")
        draw_outlined(d, (w // 2, h // 2 + 30), line2, f2, col2, (6, 10, 18), 2, anchor="mm")
    else:
        draw_outlined(d, (w // 2, h // 2), line1, f1, col1, (6, 10, 18), 3, anchor="mm")
    arr = np.array(img, dtype=np.uint8)
    with open(os.path.join(OUT, name), "wb") as fp:
        fp.write(arr.tobytes())
    print(f"Wrote {name} ({arr.nbytes} bytes)")


if __name__ == "__main__":
    make_title()
    make_banner("ov_pause.bin", 280, 72, "PAUSED", "", (120, 220, 255), (255, 255, 255))
    make_banner("ov_gameover.bin", 420, 110, "GAME OVER", "PRESS FIRE TO RESTART", (255, 84, 72), (255, 210, 160))
    make_banner("ov_clear.bin", 480, 110, "STAGE 1 CLEAR", "+10000 BONUS  -  PRESS FIRE", (255, 212, 84), (160, 235, 255))
