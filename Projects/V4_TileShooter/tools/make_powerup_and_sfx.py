import os
import math
import struct
import numpy as np
from PIL import Image

OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
PREVIEW = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33\scratch\powerup_preview.png"
KEY = np.array([255, 0, 255], dtype=np.uint8)
os.makedirs(OUT_DIR, exist_ok=True)

# ----------------------------------------------------------------------------
# 1. Animated 24x24 Faceted Spinning Power-Up Crystals (R / B / Y, 4 frames each)
# ----------------------------------------------------------------------------
def make_crystals():
    palettes = {
        "r": ((255, 55, 55), (255, 165, 120), (140, 20, 25)),
        "b": ((55, 185, 255), (170, 240, 255), (20, 60, 150)),
        "y": ((255, 220, 45), (255, 255, 180), (160, 105, 15)),
    }
    W, H = 24, 24
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    dx = (xx - 11.5)
    dy = (yy - 11.5)
    prev = Image.new("RGB", (4 * 28 + 8, 3 * 28 + 8), (18, 22, 32))

    for row, (tag, (base, hi, dark)) in enumerate(palettes.items()):
        for f in range(4):
            # Spinning octahedron width modulation (simulates 3D Y-axis rotation)
            ang = f * (math.pi / 4.0)
            rx = 6.5 + 3.2 * math.cos(ang * 2.0)
            ry = 10.5
            # Diamond SDF
            dist = np.abs(dx) / rx + np.abs(dy) / ry
            inside = dist <= 1.0
            border = inside & (dist > 0.80)

            out = np.tile(KEY, (H, W, 1)).astype(np.uint8)
            rgb = np.zeros((H, W, 3), dtype=np.float32)

            # 4 crisp 3D facets (top-left bright, top-right mid, bottom-left mid, bottom-right dark)
            tl = inside & (dx <= 0) & (dy <= 0)
            tr = inside & (dx > 0) & (dy <= 0)
            bl = inside & (dx <= 0) & (dy > 0)
            br = inside & (dx > 0) & (dy > 0)
            for c in range(3):
                rgb[:, :, c] = (
                    tl * hi[c]
                    + tr * base[c]
                    + bl * (base[c] * 0.85)
                    + br * dark[c]
                )
            # Inner glowing core sparkle
            core = np.exp(-((dx / 3.0) ** 2 + (dy / 4.0) ** 2))
            pulse = 0.75 + 0.25 * math.sin(ang * 2.0)
            for c in range(3):
                rgb[inside, c] = np.clip(rgb[inside, c] + 130.0 * core[inside] * pulse, 0, 255)
            # Crisp bright rim edge
            for c in range(3):
                rgb[border, c] = np.clip(base[c] * 0.6 + 90.0, 0, 255)

            out[inside] = np.clip(rgb[inside], 0, 255).astype(np.uint8)
            # Prevent accidental exact magenta
            acc = inside & (out[:, :, 0] == 255) & (out[:, :, 1] == 0) & (out[:, :, 2] == 255)
            out[acc, 1] = 4

            name = f"pow_{tag}{f}.bin"
            with open(os.path.join(OUT_DIR, name), "wb") as fp:
                fp.write(out.tobytes())
            prev.paste(Image.fromarray(out), (4 + f * 28, 4 + row * 28))
            print(f"Wrote {name}: 24x24 ({out.nbytes} bytes)")

    prev.save(PREVIEW)
    print(f"Saved powerup preview to {PREVIEW}")

# ----------------------------------------------------------------------------
# 2. 16-bit Big-Endian Stereo PCM SFX for Apollo Arne (22050 Hz, Period = 160)
#    Length padded to multiple of 8 bytes (Arne 64-bit DMA chunk alignment)
# ----------------------------------------------------------------------------
SR = 22050

def save_sfx_stereo(name, mono):
    # Normalize to int16, duplicate L+R interleaved, big-endian (>h)
    m = np.clip(mono, -0.95, 0.95)
    s16 = (m * 32000.0).astype(">i2")
    stereo = np.empty(len(s16) * 2, dtype=">i2")
    stereo[0::2] = s16
    stereo[1::2] = s16
    raw = stereo.tobytes()
    # Pad to multiple of 8 bytes
    rem = len(raw) % 8
    if rem:
        raw += b"\x00" * (8 - rem)
    path = os.path.join(OUT_DIR, name)
    with open(path, "wb") as fp:
        fp.write(raw)
    print(f"Wrote {name}: {len(raw)} bytes ({len(s16)/SR*1000:.0f} ms, {len(raw)//8} chunks)")

def make_sfx():
    rng = np.random.default_rng(7)

    # 1) Dark Synthwave Plasma Shot (low-mid warm punch, blends with dark synthwave BGM!)
    t = np.linspace(0, 0.085, int(SR * 0.085), endpoint=False)
    f = 330.0 * np.exp(-t * 28.0) + 82.41  # settles on low E2 to match dark bassline
    ph = 2.0 * np.pi * np.cumsum(f) / SR
    body = np.tanh(np.sin(ph) * 2.2 + 0.45 * np.sin(ph * 2.0))
    air = np.convolve(rng.normal(0, 0.35, len(t)), np.ones(4) / 4.0, mode="same") * np.exp(-t * 55.0)
    laser = (body * 0.55 + air * 0.45) * np.exp(-t * 26.0)
    save_sfx_stereo("sfx_laser.raw", laser)

    # 2) Wave / Diffusion Cannon (deep dark synthwave bass blast, E1-E2 chord sweep!)
    t = np.linspace(0, 0.42, int(SR * 0.42), endpoint=False)
    f1 = 220.0 * np.exp(-t * 6.5) + 55.0
    p1 = 2.0 * np.pi * np.cumsum(f1) / SR
    sub = np.sin(p1) * 0.65 + np.tanh(np.sin(p1 * 1.5) * 1.8) * 0.30
    whoosh = np.convolve(rng.normal(0, 0.45, len(t)), np.ones(8) / 8.0, mode="same") * np.exp(-t * 4.5)
    wave = (sub + whoosh * 0.55) * np.exp(-t * 4.2)
    save_sfx_stereo("sfx_wave.raw", wave)

    # 3) Standard Enemy Explosion (tight punchy dark boom, 0.45s)
    t = np.linspace(0, 0.45, int(SR * 0.45), endpoint=False)
    noise = np.convolve(rng.normal(0, 1.0, len(t)), np.ones(7) / 7.0, mode="same")
    boom = np.sin(2.0 * np.pi * np.cumsum(95.0 * np.exp(-t * 6.0) + 32.0) / SR) * 0.6
    expl = (noise * 0.65 + boom) * np.exp(-t * 4.8)
    save_sfx_stereo("sfx_expl.raw", expl)

    # 4) Hit ping (subtle metallic armor thud, low-mid so it matches BGM)
    t = np.linspace(0, 0.065, int(SR * 0.065), endpoint=False)
    hit = (np.sin(2 * np.pi * 247.0 * t) * 0.55 + np.sin(2 * np.pi * 494.0 * t) * 0.25) * np.exp(-t * 42.0)
    save_sfx_stereo("sfx_hit.raw", hit)

    # 5) Power-Up chime (dark synthwave chord swell E4-G4-B4-E5)
    t = np.linspace(0, 0.40, int(SR * 0.40), endpoint=False)
    notes = [329.63, 392.00, 493.88, 659.25]
    pup = np.zeros_like(t)
    seg = len(t) // 4
    for i, fn in enumerate(notes):
        sl = slice(i * seg, (i + 1) * seg)
        lt = t[sl] - t[sl][0]
        pup[sl] = np.tanh(np.sin(2 * np.pi * fn * lt) * 1.4) * np.exp(-lt * 7.0) * 0.55
    save_sfx_stereo("sfx_powerup.raw", pup)

    # 6) Boss warning alarm (ominous low pulsing horn)
    t = np.linspace(0, 0.55, int(SR * 0.55), endpoint=False)
    f = 110.0 + 35.0 * np.sin(2 * np.pi * 5.0 * t)
    p = 2 * np.pi * np.cumsum(f) / SR
    warn = np.tanh(np.sin(p) * 1.8) * 0.45 * (0.65 + 0.35 * np.sin(2 * np.pi * 10.0 * t)) * np.exp(-t * 1.0)
    save_sfx_stereo("sfx_warn.raw", warn)

    # 7) MASSIVE Boss / Player Ship Explosion (1.6 seconds deep cinematic rumble + fire!)
    t = np.linspace(0, 1.60, int(SR * 1.60), endpoint=False)
    n_raw = rng.normal(0, 1.0, len(t))
    n_lp = np.convolve(n_raw, np.ones(14) / 14.0, mode="same")
    n_mid = np.convolve(n_raw, np.ones(5) / 5.0, mode="same") * np.exp(-t * 2.8)
    sub_drop = np.sin(2.0 * np.pi * np.cumsum(88.0 * np.exp(-t * 2.2) + 26.0) / SR) * 0.72
    crackle = (np.abs(n_raw) > 2.2).astype(np.float32) * np.sign(n_raw) * 0.45 * np.exp(-t * 2.0)
    env = np.clip(1.0 - t / 1.60, 0.0, 1.0) ** 1.35
    big = np.tanh((n_lp * 0.9 + n_mid * 0.55 + sub_drop + crackle) * 1.15) * env
    save_sfx_stereo("sfx_big_expl.raw", big)

if __name__ == "__main__":
    make_crystals()
    make_sfx()
