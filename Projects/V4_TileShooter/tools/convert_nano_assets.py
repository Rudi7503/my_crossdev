import os
import numpy as np
from PIL import Image

ART_DIR = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33"
OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
PREVIEW = os.path.join(ART_DIR, "scratch", "nano_preview.png")
os.makedirs(OUT_DIR, exist_ok=True)

BACKDROP_JPG = os.path.join(ART_DIR, "rtype_biomechanical_backdrop_1798307187871.jpg")
SPRITES_JPG  = os.path.join(ART_DIR, "rtype_sprite_sheet_1798307212592.jpg")
BOSS_JPG     = os.path.join(ART_DIR, "biomechanical_boss_sprite_centered_1798307253456.jpg")

KEY = np.array([255, 0, 255], dtype=np.uint8)

def is_magenta_mask(rgb):
    """Detect solid/anti-aliased JPEG magenta background pixels."""
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    # Pure magenta has high R, high B, very low G
    mag = (r > 155) & (b > 155) & (g < 105) & ((r - g) > 85) & ((b - g) > 85)
    return mag

def crop_and_key(img, box, target_w, target_h, name):
    """Crop region, detect tight foreground bbox, resize, and apply clean exact #FF00FF colorkey."""
    crop = img.crop(box)
    arr = np.array(crop, dtype=np.uint8)
    mag = is_magenta_mask(arr)
    fg = ~mag
    ys, xs = np.where(fg)
    if len(xs) == 0:
        raise RuntimeError(f"Empty foreground for {name}")
    x0, x1 = xs.min(), xs.max() + 1
    y0, y1 = ys.min(), ys.max() + 1
    sub = arr[y0:y1, x0:x1].copy()
    sub_mag = is_magenta_mask(sub)

    # Build RGBA where magenta = transparent (0), foreground = opaque (255)
    rgba = np.zeros((sub.shape[0], sub.shape[1], 4), dtype=np.uint8)
    rgba[:, :, :3] = sub
    rgba[:, :, 3] = np.where(sub_mag, 0, 255).astype(np.uint8)

    # Mild magenta spill suppression on border pixels (adjacent to transparent)
    # Find pixels whose green is significantly below avg(R,B) right next to magenta
    r = rgba[:, :, 0].astype(np.int16)
    g = rgba[:, :, 1].astype(np.int16)
    b = rgba[:, :, 2].astype(np.int16)
    alpha = rgba[:, :, 3]
    # Fit aspect ratio inside target_w x target_h with small padding
    sh, sw = sub.shape[:2]
    scale = min((target_w - 2) / sw, (target_h - 2) / sh)
    nw = max(1, int(round(sw * scale)))
    nh = max(1, int(round(sh * scale)))
    resized = Image.fromarray(rgba, "RGBA").resize((nw, nh), Image.LANCZOS)

    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    px = (target_w - nw) // 2
    py = (target_h - nh) // 2
    canvas.paste(resized, (px, py))

    out = np.array(canvas, dtype=np.uint8)
    rgb = out[:, :, :3].copy()
    a = out[:, :, 3]
    # Hard alpha threshold for exact $FF00FF key (zero pink anti-alias halo!)
    bg_m = a < 170
    # Defringe surviving edge pixels with residual magenta tint
    fr = rgb[:, :, 0].astype(np.int16)
    fg_c = rgb[:, :, 1].astype(np.int16)
    fb = rgb[:, :, 2].astype(np.int16)
    spill = (~bg_m) & (fr > 140) & (fb > 140) & (fg_c < 90) & ((fr - fg_c) > 70) & ((fb - fg_c) > 70)
    bg_m = bg_m | spill

    # Clean slight purple fringe on semi-transparent border pixels
    edge_soft = (~bg_m) & (a < 245)
    if np.any(edge_soft):
        rgb[edge_soft, 0] = np.clip(rgb[edge_soft, 0].astype(np.int16) * 7 // 10, 0, 255).astype(np.uint8)
        rgb[edge_soft, 2] = np.clip(rgb[edge_soft, 2].astype(np.int16) * 7 // 10, 0, 255).astype(np.uint8)

    rgb[bg_m] = KEY
    # Avoid accidental exact (255,0,255) inside sprite
    acc = (~bg_m) & (rgb[:, :, 0] == 255) & (rgb[:, :, 1] == 0) & (rgb[:, :, 2] == 255)
    rgb[acc, 1] = 4

    path = os.path.join(OUT_DIR, name)
    with open(path, "wb") as f:
        f.write(rgb.tobytes())
    print(f"Wrote {name}: {target_w}x{target_h} ({rgb.nbytes} bytes) [src crop {sw}x{sh}]")
    return rgb

def build_backdrop():
    img = Image.open(BACKDROP_JPG).convert("RGB").resize((1280, 720), Image.LANCZOS)
    orig = np.array(img, dtype=np.uint8)
    flip = orig[:, ::-1, :].copy()
    # 2560x720 [orig | horizontally mirrored] -> mathematically 0-seam wrap!
    pano = np.concatenate([orig, flip], axis=1)
    path = os.path.join(OUT_DIR, "backdrop.raw")
    with open(path, "wb") as f:
        f.write(pano.tobytes())
    print(f"Wrote mirrored seamless backdrop.raw: 2560x720 ({pano.nbytes} bytes)")
    return orig

def main():
    bg = build_backdrop()
    sheet = Image.open(SPRITES_JPG).convert("RGB")
    sw, sh = sheet.size
    print(f"Sprite sheet size: {sw}x{sh}")

    # Normalized quadrants of the 5-sprite sheet
    ship   = crop_and_key(sheet, (0, 0, int(sw * 0.48), int(sh * 0.48)), 128, 64, "ship.bin")
    force  = crop_and_key(sheet, (int(sw * 0.48), 0, int(sw * 0.72), int(sh * 0.48)), 56, 56, "force.bin")
    option = crop_and_key(sheet, (int(sw * 0.72), 0, sw, int(sh * 0.48)), 48, 32, "option.bin")
    enemy0 = crop_and_key(sheet, (0, int(sh * 0.48), int(sw * 0.50), sh), 88, 56, "enemy0.bin")
    enemy1 = crop_and_key(sheet, (int(sw * 0.50), int(sh * 0.48), sw, sh), 88, 56, "enemy1.bin")

    boss_img = Image.open(BOSS_JPG).convert("RGB")
    bw, bh = boss_img.size
    boss = crop_and_key(boss_img, (0, 0, bw, bh), 320, 320, "boss.bin")

    # Composite preview over the actual backdrop so we verify zero magenta halos!
    prev = Image.fromarray(bg.copy(), "RGB")
    def paste_key(dst, src, x, y):
        da = np.array(dst, dtype=np.uint8)
        h, w = src.shape[:2]
        m = ~((src[:, :, 0] == 255) & (src[:, :, 1] == 0) & (src[:, :, 2] == 255))
        roi = da[y:y+h, x:x+w]
        roi[m] = src[m]
        return Image.fromarray(da, "RGB")

    prev = paste_key(prev, ship, 180, 320)
    prev = paste_key(prev, force, 340, 324)
    prev = paste_key(prev, option, 175, 260)
    prev = paste_key(prev, option, 175, 410)
    prev = paste_key(prev, enemy0, 620, 260)
    prev = paste_key(prev, enemy1, 680, 420)
    prev = paste_key(prev, boss, 920, 190)
    prev.save(PREVIEW)
    print(f"Saved preview to {PREVIEW}")

if __name__ == "__main__":
    main()
