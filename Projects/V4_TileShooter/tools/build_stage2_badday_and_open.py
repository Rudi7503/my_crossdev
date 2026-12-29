r"""
build_stage2_badday_and_open.py:
  1) Creates assets/ov_badday.bin (480x110 RGB888, #FF00FF colorkey) - "BAD DAY" overlay
  2) Generates 8 smooth mouth-opening & tentacle-extending frames (open_f00..f07.jpg)
  3) Packs assets/finale/stage2_finale.raw (35 frames @ 1280x720x24 = 96.7 MiB):
       0..7  : open_f00..f07 (mouth opens wide + tentacles writhe outward!)
       8     : swallow_f02   (ship grabbed, full thrust & electric sparks)
       9     : swallow_f03   (jaws snap shut + SFX_BURP!)
       10..34: throat_f00..f24 (25 pre-rendered throat-dive frames)
"""
import os
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

PROJ = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter"
FIN = os.path.join(PROJ, "assets", "finale")
OUT_BAD = os.path.join(PROJ, "assets", "ov_badday.bin")
OUT_RAW = os.path.join(FIN, "stage2_finale.raw")
W, H = 1280, 720


def make_badday_overlay():
    # 480x110 RGBA -> hard alpha #FF00FF RGB888 matching ov_clear.bin exact size!
    cw, ch = 480, 110
    im = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    # Try bold system font (Windows)
    font = None
    for fp in (
        r"C:\Windows\Fonts\impact.ttf",
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\seguibd.ttf",
    ):
        if os.path.exists(fp):
            font = ImageFont.truetype(fp, 86)
            break
    if font is None:
        font = ImageFont.load_default()

    # Dark drop shadow + thick molten red/amber arcade outline
    for ox in range(-4, 5):
        for oy in range(-4, 5):
            if ox * ox + oy * oy <= 18:
                dr.text((cw // 2 + ox, ch // 2 - 2 + oy), "BAD DAY", fill=(45, 8, 8, 255), font=font, anchor="mm")
    dr.text((cw // 2, ch // 2 - 2), "BAD DAY", fill=(255, 72, 32, 255), font=font, anchor="mm")

    # Apply vertical fiery gradient on text pixels
    arr = np.array(im, dtype=np.uint8)
    alpha = arr[:, :, 3]
    red_txt = (alpha >= 128) & (arr[:, :, 0] > 180)
    ys = np.linspace(0.0, 1.0, ch, dtype=np.float32)[:, None]
    r_g = np.clip(255.0, 0, 255)
    g_g = np.clip(215.0 * (1.0 - ys) + 38.0 * ys, 0, 255)
    b_g = np.clip(75.0 * (1.0 - ys) + 18.0 * ys, 0, 255)
    rgb = arr[:, :, :3].copy()
    rgb[red_txt, 0] = r_g.astype(np.uint8)
    rgb[red_txt, 1] = np.broadcast_to(g_g, (ch, cw))[red_txt].astype(np.uint8)
    rgb[red_txt, 2] = np.broadcast_to(b_g, (ch, cw))[red_txt].astype(np.uint8)
    # Hard colorkey #FF00FF
    rgb[alpha < 128] = (255, 0, 255)
    with open(OUT_BAD, "wb") as f:
        f.write(rgb.tobytes())
    print(f"Wrote {OUT_BAD} ({cw}x{ch} RGB888, {os.path.getsize(OUT_BAD):,} bytes)")


def make_open_frames():
    # Smooth 8-frame progressive reveal + subtle sinusoidal tentacle writhe from swallow_f00 -> swallow_f01
    f0 = np.array(Image.open(os.path.join(FIN, "swallow_f00.jpg")).convert("RGB"), dtype=np.float32)
    f1 = np.array(Image.open(os.path.join(FIN, "swallow_f01.jpg")).convert("RGB"), dtype=np.float32)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)

    paths = []
    for i in range(8):
        u = i / 7.0  # 0.0 (closed) -> 1.0 (wide open + tentacles fully extended!)
        # Horizontal sweep right->left for tentacles emerging from the jaws (x=900 -> x=420)
        if i == 0:
            fr = f0.copy()
        elif i == 7:
            fr = f1.copy()
        else:
            # Blend mouth region first (x > 740), then tentacles shoot leftward!
            reach_x = 940.0 - u * 560.0
            # Soft mask sweeping out from right-center mouth
            wave = np.sin(yy * 0.045 + i * 0.9) * 18.0
            horiz = np.clip((xx - (reach_x + wave)) / 95.0, 0.0, 1.0)
            # Only animate inside boss/mouth/tentacle corridor (y=80..590)
            vert = np.clip(1.0 - np.abs(yy - 340.0) / 270.0, 0.0, 1.0) ** 0.45
            mask = horiz * vert
            # Slight organic jaw-opening pulse + warm throat glow ramp
            glow = np.exp(-(((xx - 860.0) / 140.0) ** 2 + ((yy - 310.0) / 130.0) ** 2)) * u * 0.25
            fr = f0 * (1.0 - mask[:, :, None]) + f1 * mask[:, :, None]
            fr[:, :, 0] += glow * 120.0
            fr[:, :, 1] += glow * 55.0
            fr[:, :, 2] += glow * 10.0

        u8 = np.clip(np.rint(fr), 0, 255).astype(np.uint8)
        p = os.path.join(FIN, f"open_f{i:02d}.jpg")
        Image.fromarray(u8).save(p, format="JPEG", quality=88, optimize=True)
        paths.append(p)
    print(f"Wrote 8 mouth/tentacle opening frames (open_f00..f07.jpg)")
    return paths


def pack_raw(open_paths):
    names = (
        open_paths
        + [os.path.join(FIN, "swallow_f02.jpg"), os.path.join(FIN, "swallow_f03.jpg")]
        + [os.path.join(FIN, f"throat_f{i:02d}.jpg") for i in range(25)]
    )
    assert len(names) == 35
    with open(OUT_RAW, "wb") as f:
        for p in names:
            im = Image.open(p).convert("RGB")
            assert im.size == (W, H), f"{p}: {im.size}"
            f.write(np.array(im, dtype=np.uint8).tobytes())
    sz = os.path.getsize(OUT_RAW)
    assert sz == 35 * W * H * 3
    print(f"Wrote {OUT_RAW}: {sz:,} bytes ({sz/1048576:.2f} MiB, 35 frames @ 1280x720x24)")


if __name__ == "__main__":
    make_badday_overlay()
    op = make_open_frames()
    pack_raw(op)
