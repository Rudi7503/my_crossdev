import os
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
PREVIEW_PATH = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33\scratch\assets_preview.png"
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(os.path.dirname(PREVIEW_PATH), exist_ok=True)

KEY = np.array([255, 0, 255], dtype=np.uint8)

def save_bin(name, arr):
    """Save HxWx3 uint8 RGB array as raw RGB888 binary."""
    assert arr.dtype == np.uint8 and arr.ndim == 3 and arr.shape[2] == 3
    path = os.path.join(OUT_DIR, name)
    with open(path, "wb") as f:
        f.write(arr.tobytes())
    print(f"Wrote {name}: {arr.shape[1]}x{arr.shape[0]} ({arr.nbytes} bytes)")

def clamp_u8(a):
    return np.clip(a, 0, 255).astype(np.uint8)

# ============================================================================
# 1. TILESET: 64 tiles of 16x16x3 (Tiles 0..63)
#    0..31  : 8x4 seamless industrial steel-blue cavern backdrop (128x64)
#    32..39 : Metallic armored girders / floor & ceiling (solid)
#    40..51 : Biomechanical alien walls, ribs, tubes (solid)
#    52..55 : Destructible glowing orange bio-pods / cores (destructible!)
#    56..63 : Dripping slime, vents, hazard accents
# ============================================================================
def build_tileset():
    tiles = []

    # --- 0..31: 128x64 seamless industrial cavern backdrop (8x4 tiles) ---
    W, H = 128, 64
    y, x = np.mgrid[0:H, 0:W].astype(np.float32)
    # Deep steel-blue/teal gradient
    bg = np.zeros((H, W, 3), dtype=np.float32)
    bg[:, :, 0] = 10 + 10 * np.sin(y / H * math.pi)
    bg[:, :, 1] = 20 + 18 * np.sin(y / H * math.pi)
    bg[:, :, 2] = 30 + 24 * np.sin(y / H * math.pi)

    # Vertical heavy support pillars at x=16..30 and x=80..96
    for px, pw in [(16, 14), (80, 16)]:
        m = (x >= px) & (x < px + pw)
        nx = (x - px) / pw
        shade = np.sin(nx * math.pi)
        bg[m, 0] = 16 + 22 * shade[m]
        bg[m, 1] = 28 + 30 * shade[m]
        bg[m, 2] = 40 + 38 * shade[m]
        # Rivets / panel seams
        seam = m & ((y.astype(int) % 16) == 0)
        bg[seam] *= 0.55

    # Horizontal pipes at y=12..18 and y=44..50
    for py, ph in [(12, 6), (44, 6)]:
        m = (y >= py) & (y < py + ph)
        ny = (y - py) / ph
        shade = np.sin(ny * math.pi)
        bg[m, 0] = np.maximum(bg[m, 0], 18 + 26 * shade[m])
        bg[m, 1] = np.maximum(bg[m, 1], 32 + 34 * shade[m])
        bg[m, 2] = np.maximum(bg[m, 2], 44 + 40 * shade[m])
        # Pipe rings every 16px
        ring = m & ((x.astype(int) % 16) < 2)
        bg[ring] *= 0.6

    # Subtle distant cyan machinery glow lights
    for lx, ly in [(23, 28), (88, 22), (56, 36)]:
        dist = np.sqrt((x - lx) ** 2 + (y - ly) ** 2)
        glow = np.exp(-(dist ** 2) / 60.0)
        bg[:, :, 0] += glow * 28
        bg[:, :, 1] += glow * 65
        bg[:, :, 2] += glow * 85

    # Fine industrial noise/dither
    rng = np.random.default_rng(42)
    bg += rng.normal(0, 1.8, bg.shape)
    bg_u8 = clamp_u8(bg)

    for ty in range(4):
        for tx in range(8):
            tiles.append(bg_u8[ty*16:(ty+1)*16, tx*16:(tx+1)*16])

    # --- 32..39: Metallic armored girders (8 tiles) ---
    for i in range(8):
        t = np.zeros((16, 16, 3), dtype=np.float32)
        yy, xx = np.mgrid[0:16, 0:16].astype(np.float32)
        # Base gunmetal steel
        t[:, :, 0] = 44 + 18 * np.cos(yy / 16.0 * math.pi)
        t[:, :, 1] = 50 + 20 * np.cos(yy / 16.0 * math.pi)
        t[:, :, 2] = 60 + 22 * np.cos(yy / 16.0 * math.pi)
        # Top specular bevel, bottom shadow
        t[0:2, :, :] += 38
        t[14:16, :, :] *= 0.45
        t[:, 0, :] += 16
        t[:, 15, :] *= 0.6
        if i % 2 == 0:
            # Recessed grate slots
            for gx in [3, 7, 11]:
                t[4:12, gx:gx+2, :] *= 0.4
                t[4:12, gx+2, :] += 14
        else:
            # Corner rivets
            for ry in [3, 12]:
                for rx in [3, 12]:
                    t[ry:ry+2, rx:rx+2, :] = [110, 122, 136]
        if i >= 4:
            # Warm/rust biomech tint on inner girders
            t[:, :, 0] += 18
            t[:, :, 2] -= 8
        tiles.append(clamp_u8(t))

    # --- 40..51: Biomechanical alien walls, ribs, organic tubes (12 tiles) ---
    for i in range(12):
        yy, xx = np.mgrid[0:16, 0:16].astype(np.float32)
        t = np.zeros((16, 16, 3), dtype=np.float32)
        phase = (i % 4) * 1.57
        rib = 0.5 + 0.5 * np.sin((xx + yy * 0.5) * 0.65 + phase)
        rib2 = 0.5 + 0.5 * np.cos((yy - xx * 0.3) * 0.8 + phase)
        ridge = np.maximum(rib ** 2, rib2 ** 2)
        # Dark alien flesh/chitin palette (deep maroon-brown -> bone highlight)
        t[:, :, 0] = 38 + 85 * ridge
        t[:, :, 1] = 24 + 55 * ridge
        t[:, :, 2] = 26 + 48 * ridge
        # Specular wet highlight
        spec = np.clip((ridge - 0.78) * 4.5, 0, 1)
        t[:, :, 0] += spec * 70
        t[:, :, 1] += spec * 60
        t[:, :, 2] += spec * 55
        if i >= 8:
            # Metallic bio-hose overlay
            hose = np.sin(xx / 15.0 * math.pi)
            t[:, :, 0] = t[:, :, 0] * 0.4 + (35 + 45 * hose) * 0.6
            t[:, :, 1] = t[:, :, 1] * 0.4 + (40 + 48 * hose) * 0.6
            t[:, :, 2] = t[:, :, 2] * 0.4 + (48 + 54 * hose) * 0.6
            t[(yy.astype(int) % 4) == 0] *= 0.65
        tiles.append(clamp_u8(t))

    # --- 52..55: Destructible glowing orange bio-pods / cores (4 tiles) ---
    for i in range(4):
        yy, xx = np.mgrid[0:16, 0:16].astype(np.float32)
        t = np.zeros((16, 16, 3), dtype=np.float32)
        # Organic socket background
        t[:, :, 0] = 48
        t[:, :, 1] = 24
        t[:, :, 2] = 22
        dx = (xx - 7.5) / 6.5
        dy = (yy - 7.5) / 6.5
        r2 = dx * dx + dy * dy
        pod = np.clip(1.0 - r2, 0.0, 1.0)
        # Cell membrane veins
        vein = 0.85 + 0.15 * np.sin(xx * 1.3 + i) * np.cos(yy * 1.3)
        glow = (pod ** 0.75) * vein
        t[:, :, 0] = np.maximum(t[:, :, 0], 110 + 145 * glow)
        t[:, :, 1] = np.maximum(t[:, :, 1], 30 + 165 * (glow ** 1.4))
        t[:, :, 2] = np.maximum(t[:, :, 2], 12 + 80 * (glow ** 2.2))
        # Bright hot center
        hot = np.exp(-r2 * 4.5)
        t[:, :, 0] += hot * 60
        t[:, :, 1] += hot * 85
        t[:, :, 2] += hot * 50
        tiles.append(clamp_u8(t))

    # --- 56..63: Dripping slime, vents, hazard accents (8 tiles) ---
    for i in range(8):
        yy, xx = np.mgrid[0:16, 0:16].astype(np.float32)
        t = bg_u8[0:16, 0:16].astype(np.float32).copy()
        if i < 4:
            # Dripping dark amber/brown bio-slime strands
            for sx in [3 + i, 10 - i]:
                drip = np.exp(-((xx - sx) ** 2) / 2.2) * (1.0 - yy / 18.0)
                t[:, :, 0] = t[:, :, 0] * (1 - drip) + 95 * drip
                t[:, :, 1] = t[:, :, 1] * (1 - drip) + 52 * drip
                t[:, :, 2] = t[:, :, 2] * (1 - drip) + 32 * drip
        else:
            # Dark vent grating
            grate = ((yy.astype(int) % 4) < 2)
            t[grate] *= 0.45
            t[~grate] += 18
        tiles.append(clamp_u8(t))

    assert len(tiles) == 64
    tileset_arr = np.concatenate(tiles, axis=0)  # (64*16, 16, 3)
    save_bin("tileset.bin", tileset_arr)
    return tiles

# ============================================================================
# 2. SPRITES (Exact #FF00FF Magenta Colorkey, Width multiple of 8)
# ============================================================================
def make_key_canvas(w, h):
    img = Image.new("RGB", (w, h), (255, 0, 255))
    return img

def apply_clean_key(rgba_img):
    """Composite RGBA over pure magenta ONLY where alpha >= 128, else exact (255,0,255) -> zero pink halo!"""
    arr = np.array(rgba_img, dtype=np.uint8)
    rgb = arr[:, :, :3].copy()
    alpha = arr[:, :, 3]
    mask = alpha < 128
    rgb[mask] = KEY
    # Also ensure no accidental exact magenta in opaque pixels
    acc = (~mask) & (rgb[:, :, 0] == 255) & (rgb[:, :, 1] == 0) & (rgb[:, :, 2] == 255)
    rgb[acc, 1] = 4
    return rgb

def build_player_ship():
    # 64x32 R-9 style sleek white/blue starfighter facing right
    W, H = 64, 32
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Upper & lower swept wings
    d.polygon([(8, 6), (34, 12), (24, 14), (4, 10)], fill=(195, 208, 224, 255))
    d.polygon([(8, 26), (34, 20), (24, 18), (4, 22)], fill=(160, 175, 195, 255))
    # Wing blue stripes
    d.line([(10, 8), (28, 13)], fill=(40, 130, 235, 255), width=2)
    d.line([(10, 24), (28, 19)], fill=(30, 100, 200, 255), width=2)
    # Main fuselage
    d.polygon([(6, 13), (44, 11), (61, 16), (44, 21), (6, 19)], fill=(235, 242, 250, 255))
    # Shading on lower hull
    d.polygon([(8, 17), (58, 16), (44, 21), (6, 19)], fill=(145, 162, 185, 255))
    # Blue nose/side trim
    d.polygon([(22, 15), (46, 15), (54, 16), (46, 17), (22, 17)], fill=(45, 145, 250, 255))
    # Glowing cyan canopy
    d.polygon([(28, 12), (43, 12), (48, 15), (27, 15)], fill=(90, 230, 255, 255))
    d.line([(30, 13), (42, 13)], fill=(220, 255, 255, 255), width=1)
    # Red intake / rear stabilizer
    d.polygon([(2, 12), (10, 12), (10, 20), (2, 20)], fill=(65, 78, 95, 255))
    d.rectangle([12, 13, 17, 14], fill=(235, 65, 55, 255))
    d.rectangle([12, 18, 17, 19], fill=(200, 45, 40, 255))
    # Thruster nozzle glow
    d.rectangle([0, 14, 3, 18], fill=(120, 240, 255, 255))
    arr = apply_clean_key(img)
    save_bin("ship.bin", arr)
    return arr

def build_force_orb():
    # 32x32 metallic + glowing orange Force pod
    W, H = 32, 32
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    dx = (xx - 15.5) / 13.5
    dy = (yy - 15.5) / 13.5
    r = np.sqrt(dx * dx + dy * dy)
    rgba = np.zeros((H, W, 4), dtype=np.uint8)
    inside = r <= 1.0
    # Metallic outer shell
    nz = np.sqrt(np.clip(1.0 - r * r, 0, 1))
    light = np.clip(0.35 + 0.65 * ((-dx * 0.5 - dy * 0.6 + nz * 0.7)), 0.1, 1.0)
    rgba[inside, 0] = clamp_u8(170 * light[inside])
    rgba[inside, 1] = clamp_u8(180 * light[inside])
    rgba[inside, 2] = clamp_u8(200 * light[inside])
    rgba[inside, 3] = 255
    # Equatorial energy ring & glowing orange core
    core = np.exp(-(r * r) * 5.0)
    ring = np.exp(-((dy) ** 2) * 35.0) * inside
    glow = np.clip(core + ring * 0.85, 0, 1)
    rgba[inside, 0] = clamp_u8(rgba[inside, 0] * (1 - glow[inside]) + 255 * glow[inside])
    rgba[inside, 1] = clamp_u8(rgba[inside, 1] * (1 - glow[inside]) + 165 * glow[inside])
    rgba[inside, 2] = clamp_u8(rgba[inside, 2] * (1 - glow[inside]) + 45 * glow[inside])
    # Hot white center
    hot = r < 0.25
    rgba[hot, :3] = [255, 240, 200]
    arr = apply_clean_key(Image.fromarray(rgba, "RGBA"))
    save_bin("force.bin", arr)
    return arr

def build_option_drone():
    # 24x16 support bit
    W, H = 24, 16
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.polygon([(2, 5), (14, 3), (22, 8), (14, 13), (2, 11)], fill=(220, 232, 245, 255))
    d.polygon([(4, 9), (20, 8), (14, 13), (2, 11)], fill=(130, 148, 172, 255))
    d.rectangle([10, 6, 17, 9], fill=(55, 190, 255, 255))
    d.rectangle([18, 7, 22, 9], fill=(255, 120, 50, 255))
    arr = apply_clean_key(img)
    save_bin("option.bin", arr)
    return arr

def build_enemies():
    # Enemy 0 (48x32): Biomech Cyber-Crawler facing left
    W, H = 48, 32
    img0 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img0)
    # Segmented armored carapace
    d.ellipse([6, 6, 36, 26], fill=(95, 108, 125, 255))
    d.ellipse([8, 8, 32, 22], fill=(150, 165, 185, 255))
    # Tail segments
    d.ellipse([30, 10, 44, 22], fill=(75, 85, 100, 255))
    d.ellipse([38, 13, 47, 20], fill=(55, 62, 75, 255))
    # Chitin legs/claws
    for lx in [12, 20, 28]:
        d.line([(lx, 24), (lx - 4, 30)], fill=(180, 145, 120, 255), width=2)
        d.line([(lx, 8), (lx - 3, 2)], fill=(180, 145, 120, 255), width=2)
    # Glowing orange eye & bio-core
    d.ellipse([9, 12, 16, 19], fill=(255, 110, 25, 255))
    d.ellipse([11, 14, 14, 17], fill=(255, 240, 160, 255))
    d.polygon([(3, 14), (9, 12), (9, 19)], fill=(210, 210, 220, 255))
    arr0 = apply_clean_key(img0)
    save_bin("enemy0.bin", arr0)

    # Enemy 1 (48x32): Evasive Biomech Interceptor facing left (dark chitin + purple/orange)
    img1 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img1)
    d.polygon([(2, 16), (22, 6), (44, 3), (34, 16), (44, 29), (22, 26)], fill=(75, 52, 72, 255))
    d.polygon([(6, 16), (24, 10), (38, 8), (30, 16), (38, 24), (24, 22)], fill=(140, 105, 125, 255))
    # Glowing purple/orange bio-core
    d.ellipse([14, 11, 25, 21], fill=(220, 70, 240, 255))
    d.ellipse([17, 13, 22, 19], fill=(255, 210, 120, 255))
    d.line([(24, 16), (42, 16)], fill=(255, 120, 40, 255), width=2)
    arr1 = apply_clean_key(img1)
    save_bin("enemy1.bin", arr1)
    return arr0, arr1

def build_boss():
    # 160x192 3D-shaded Biomech Alien Boss facing left
    W, H = 160, 192
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    rgba = np.zeros((H, W, 4), dtype=np.float32)

    def paint_capsule(x0, y0, x1, y1, rad, base_col, rib_freq=0.0, rib_amp=0.25):
        vx, vy = x1 - x0, y1 - y0
        l2 = vx * vx + vy * vy + 1e-6
        t = np.clip(((xx - x0) * vx + (yy - y0) * vy) / l2, 0.0, 1.0)
        px = x0 + t * vx
        py = y0 + t * vy
        dx = (xx - px) / rad
        dy = (yy - py) / rad
        r2 = dx * dx + dy * dy
        m = r2 <= 1.0
        nz = np.sqrt(np.clip(1.0 - r2, 0.0, 1.0))
        # Directional light from top-left (-0.5, -0.6, 0.65)
        diff = np.clip(-0.45 * dx - 0.55 * dy + 0.70 * nz, 0.08, 1.0)
        spec = (np.clip(-0.35 * dx - 0.45 * dy + 0.82 * nz, 0.0, 1.0)) ** 10
        if rib_freq > 0.0:
            rib = 1.0 - rib_amp * (0.5 + 0.5 * np.sin(t * rib_freq * math.pi * 2.0))
            diff = diff * rib
        for c in range(3):
            col = base_col[c] * diff + 110.0 * spec
            rgba[m, c] = np.clip(col[m], 0, 255)
        rgba[m, 3] = 255.0

    # Background biomech hoses & tentacles
    for y0, y1, rad, col in [
        (36, 18, 9, (75, 85, 100)),
        (58, 42, 8, (110, 70, 62)),
        (132, 148, 10, (95, 62, 58)),
        (162, 180, 11, (70, 80, 95)),
    ]:
        paint_capsule(95, y0, 159, y1, rad, col, rib_freq=8.0, rib_amp=0.35)

    # Ribbed torso & neck
    paint_capsule(105, 58, 118, 178, 44, (165, 142, 128), rib_freq=9.0, rib_amp=0.32)
    paint_capsule(88, 72, 108, 145, 34, (195, 175, 158), rib_freq=6.0, rib_amp=0.28)

    # Glowing orange bio-core on chest
    dx = (xx - 84.0) / 17.0
    dy = (yy - 108.0) / 14.0
    r2 = dx * dx + dy * dy
    core_m = r2 <= 1.0
    glow = np.exp(-r2 * 2.5)
    rgba[core_m, 0] = np.clip(180 + 75 * glow[core_m], 0, 255)
    rgba[core_m, 1] = np.clip(55 + 185 * (glow[core_m] ** 1.3), 0, 255)
    rgba[core_m, 2] = np.clip(15 + 130 * (glow[core_m] ** 2.4), 0, 255)
    rgba[core_m, 3] = 255.0

    # Elongated Xenomorph-style 3D Biomech Skull
    paint_capsule(34, 40, 134, 24, 22, (222, 210, 188), rib_freq=7.0, rib_amp=0.22)
    paint_capsule(22, 46, 70, 44, 14, (210, 198, 176), rib_freq=0.0)
    # Lower jaw
    paint_capsule(26, 68, 66, 62, 7, (175, 160, 142), rib_freq=0.0)

    # Eye socket & teeth via ImageDraw on top of shaded array
    img = Image.fromarray(rgba.astype(np.uint8), "RGBA")
    d = ImageDraw.Draw(img)
    d.ellipse([30, 36, 48, 48], fill=(18, 14, 18, 255))
    d.ellipse([35, 39, 41, 43], fill=(255, 110, 30, 255))
    d.polygon([(20, 52), (56, 54), (54, 65), (24, 63)], fill=(38, 16, 20, 255))
    for tx in range(23, 52, 6):
        d.polygon([(tx, 52), (tx + 3, 52), (tx + 1, 59)], fill=(248, 242, 228, 255))
        d.polygon([(tx + 1, 64), (tx + 4, 64), (tx + 2, 57)], fill=(248, 242, 228, 255))

    # Upper & Lower Purple Plasma Arm Cannons
    rgba2 = np.array(img, dtype=np.float32)
    rgba = rgba2
    for cy in [106, 152]:
        paint_capsule(40, cy, 82, cy + 4, 9, (90, 102, 122), rib_freq=4.0, rib_amp=0.2)
        # Glowing purple muzzle
        dx = (xx - 36.0) / 11.0
        dy = (yy - cy) / 11.0
        r2 = dx * dx + dy * dy
        pm = r2 <= 1.0
        g = np.exp(-r2 * 2.2)
        rgba[pm, 0] = np.clip(140 + 115 * g[pm], 0, 255)
        rgba[pm, 1] = np.clip(35 + 190 * (g[pm] ** 2.0), 0, 255)
        rgba[pm, 2] = np.clip(210 + 45 * g[pm], 0, 255)
        rgba[pm, 3] = 255.0

    arr = apply_clean_key(Image.fromarray(clamp_u8(rgba), "RGBA"))
    save_bin("boss.bin", arr)
    return arr

# ============================================================================
# 3. ADDITIVE VFX (Pure #000000 Black Background, Width multiple of 8)
# ============================================================================
def build_vfx():
    # Laser beam 48x16 (cyan/white plasma)
    W, H = 48, 16
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    dy = np.abs(yy - 7.5) / 7.5
    dx = np.abs(xx - 23.5) / 23.5
    beam = np.exp(-(dy ** 2) * 5.0) * np.clip(1.2 - dx * 0.85, 0, 1)
    laser = np.zeros((H, W, 3), dtype=np.float32)
    laser[:, :, 0] = 160 * (beam ** 2.0) + 95 * (beam ** 4.0)
    laser[:, :, 1] = 240 * (beam ** 1.1)
    laser[:, :, 2] = 255 * (beam ** 0.7)
    laser_u8 = clamp_u8(laser)
    save_bin("laser.bin", laser_u8)

    # Thruster flame 32x16 (cyan-blue exhaust pointing left)
    W, H = 32, 16
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    dy = (yy - 7.5) / 7.5
    tail = xx / 31.0
    cone = np.exp(-(dy ** 2) * (2.5 + (1.0 - tail) * 6.0)) * (tail ** 0.8)
    thr = np.zeros((H, W, 3), dtype=np.float32)
    thr[:, :, 0] = 130 * (cone ** 2.2)
    thr[:, :, 1] = 220 * (cone ** 1.2)
    thr[:, :, 2] = 255 * (cone ** 0.75)
    thr_u8 = clamp_u8(thr)
    save_bin("thruster.bin", thr_u8)

    # Fiery Explosion 48x48
    W, H = 48, 48
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    dx = (xx - 23.5) / 22.0
    dy = (yy - 23.5) / 22.0
    r2 = dx * dx + dy * dy
    ang = np.arctan2(dy, dx)
    rays = 0.82 + 0.18 * np.sin(ang * 7.0) * np.cos(ang * 3.0)
    fire = np.exp(-r2 * 3.2) * rays
    expl = np.zeros((H, W, 3), dtype=np.float32)
    expl[:, :, 0] = 255 * (fire ** 0.7)
    expl[:, :, 1] = 220 * (fire ** 1.35)
    expl[:, :, 2] = 140 * (fire ** 2.8)
    expl_u8 = clamp_u8(expl)
    save_bin("expl.bin", expl_u8)

    # Purple Plasma Orb 24x24 (boss/enemy shot)
    W, H = 24, 24
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    r2 = ((xx - 11.5) / 10.5) ** 2 + ((yy - 11.5) / 10.5) ** 2
    orb = np.exp(-r2 * 3.8)
    porb = np.zeros((H, W, 3), dtype=np.float32)
    porb[:, :, 0] = 230 * (orb ** 0.9)
    porb[:, :, 1] = 140 * (orb ** 2.2)
    porb[:, :, 2] = 255 * (orb ** 0.75)
    porb_u8 = clamp_u8(porb)
    save_bin("porb.bin", porb_u8)
    return laser_u8, thr_u8, expl_u8, porb_u8

# ============================================================================
# 4. BOTTOM HUD BAR: 1280x40 (at y = 680..719)
# ============================================================================
def build_hud():
    W, H = 1280, 40
    img = Image.new("RGB", (W, H), (14, 18, 26))
    d = ImageDraw.Draw(img)
    # Top metallic bevel border
    d.line([(0, 0), (W - 1, 0)], fill=(90, 120, 155), width=2)
    d.line([(0, 2), (W - 1, 2)], fill=(35, 48, 65), width=1)
    # Angled HUD panels
    d.polygon([(0, 4), (280, 4), (300, 39), (0, 39)], fill=(22, 28, 40))
    d.polygon([(310, 4), (860, 4), (880, 39), (290, 39)], fill=(18, 24, 34))
    d.polygon([(870, 4), (1279, 4), (1279, 39), (890, 39)], fill=(22, 28, 40))
    d.line([(280, 4), (300, 39)], fill=(75, 105, 140), width=2)
    d.line([(860, 4), (880, 39)], fill=(75, 105, 140), width=2)

    # Pixel block text helper (simple crisp 5x7 bitmap font for "1P", "BEAM")
    FONT = {
        '1': ["010", "110", "010", "010", "111"],
        'P': ["111", "101", "111", "100", "100"],
        'B': ["110", "101", "110", "101", "110"],
        'E': ["111", "100", "110", "100", "111"],
        'A': ["010", "101", "111", "101", "101"],
        'M': ["101", "111", "101", "101", "101"],
    }
    def draw_txt(x0, y0, txt, col, scale=3):
        cx = x0
        for ch in txt:
            g = FONT.get(ch)
            if g:
                for r_i, row in enumerate(g):
                    for c_i, bit in enumerate(row):
                        if bit == '1':
                            d.rectangle([cx + c_i*scale, y0 + r_i*scale,
                                         cx + (c_i+1)*scale - 1, y0 + (r_i+1)*scale - 1], fill=col)
            cx += 4 * scale

    draw_txt(20, 13, "1P", (80, 210, 255), scale=3)
    draw_txt(335, 13, "BEAM", (80, 210, 255), scale=3)

    # BEAM gradient gauge bar (x=415..780, y=13..27)
    d.rectangle([412, 11, 783, 29], outline=(95, 130, 165), fill=(10, 14, 20))
    arr = np.array(img, dtype=np.uint8)
    bar_w = 360
    for bx in range(bar_w):
        t = bx / float(bar_w - 1)
        if t < 0.5:
            u = t * 2.0
            r = int(40 + 180 * u)
            g = int(220 + 35 * u)
            b = int(255 - 140 * u)
        else:
            u = (t - 0.5) * 2.0
            r = int(220 + 35 * u)
            g = int(255 - 120 * u)
            b = int(115 - 85 * u)
        arr[14:27, 416 + bx] = [r, g, b]

    # Mini ship icons on right
    img = Image.fromarray(arr, "RGB")
    d = ImageDraw.Draw(img)
    for ix in [930, 975, 1020]:
        d.polygon([(ix, 18), (ix+24, 15), (ix+32, 20), (ix+24, 25), (ix, 22)], fill=(180, 215, 255))
        d.rectangle([ix+12, 18, ix+22, 20], fill=(70, 220, 255))
    # Energy bolt icon
    d.polygon([(1120, 10), (1110, 21), (1118, 21), (1112, 31), (1126, 18), (1118, 18)], fill=(255, 210, 60))
    d.rectangle([1140, 14, 1240, 26], outline=(95, 130, 165), fill=(255, 150, 40))

    hud_arr = np.array(img, dtype=np.uint8)
    save_bin("hud.bin", hud_arr)
    return hud_arr

def main():
    tiles = build_tileset()
    ship = build_player_ship()
    force = build_force_orb()
    opt = build_option_drone()
    e0, e1 = build_enemies()
    boss = build_boss()
    laser, thr, expl, porb = build_vfx()
    hud = build_hud()

    # Build a visual preview sheet to inspect all assets
    prev = Image.new("RGB", (640, 360), (16, 20, 28))
    # Paste tileset grid (8x8 of 16x16)
    for idx, t in enumerate(tiles):
        gx, gy = (idx % 8) * 18, (idx // 8) * 18
        prev.paste(Image.fromarray(t), (8 + gx, 8 + gy))
    prev.paste(Image.fromarray(ship), (180, 16))
    prev.paste(Image.fromarray(force), (260, 16))
    prev.paste(Image.fromarray(opt), (305, 24))
    prev.paste(Image.fromarray(e0), (180, 64))
    prev.paste(Image.fromarray(e1), (240, 64))
    prev.paste(Image.fromarray(laser), (180, 112))
    prev.paste(Image.fromarray(thr), (240, 112))
    prev.paste(Image.fromarray(expl), (180, 144))
    prev.paste(Image.fromarray(porb), (240, 156))
    prev.paste(Image.fromarray(boss), (460, 16))
    prev.paste(Image.fromarray(hud).resize((620, 20)), (10, 330))
    prev.save(PREVIEW_PATH)
    print(f"Saved preview to {PREVIEW_PATH}")

if __name__ == "__main__":
    main()
