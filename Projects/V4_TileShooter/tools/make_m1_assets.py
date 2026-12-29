"""
make_m1_assets.py - Generate Milestone 1 assets:
  1) assets/shield.bin (144x88 RGB888 additive glowing elliptical energy bubble!)
  2) assets/sfx_bat_latch.raw (8-bit signed PCM 22050 Hz, menacing bio-leech latch/drain)
  3) assets/sfx_shield_hit.raw (8-bit signed PCM 22050 Hz, crystalline energy absorb)
  4) assets/sfx_shield_break.raw (8-bit signed PCM 22050 Hz, falling shield shatter)
"""
import os
import math
import numpy as np

OUT = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
SR = 22050


def make_shield():
    w, h = 144, 88
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dx = (xx - (w - 1) * 0.5) / (w * 0.46)
    dy = (yy - (h - 1) * 0.5) / (h * 0.45)
    r = np.sqrt(dx * dx + dy * dy)
    # Thin glowing rim + soft interior energy shimmer + subtle hex-like angular ripple
    ang = np.arctan2(dy, dx)
    rip = 1.0 + 0.04 * np.cos(ang * 8.0)
    rr = r / rip
    rim = np.exp(-((rr - 0.94) / 0.085) ** 2)
    inner = np.where(rr <= 0.96, 0.14 * (rr ** 1.8), 0.0)
    halo = np.where(rr <= 1.08, 0.22 * np.exp(-((rr - 0.94) / 0.16) ** 2), 0.0)
    intensity = np.clip(rim + inner + halo, 0.0, 1.0)
    rgb = np.zeros((h, w, 3), dtype=np.float32)
    rgb[:, :, 0] = intensity * 55.0 + (rim ** 2) * 80.0
    rgb[:, :, 1] = intensity * 175.0 + (rim ** 2) * 65.0
    rgb[:, :, 2] = intensity * 240.0
    out = np.clip(rgb, 0, 255).astype(np.uint8)
    path = os.path.join(OUT, "shield.bin")
    with open(path, "wb") as f:
        f.write(out.tobytes())
    print(f"Wrote {path} ({out.nbytes} bytes)")


def save_pcm(name, samples):
    s = np.clip(samples * 120.0, -127, 127).astype(np.int8)
    # Ensure even length for Amiga hardware DMA
    if len(s) & 1:
        s = s[:-1]
    path = os.path.join(OUT, name)
    with open(path, "wb") as f:
        f.write(s.tobytes())
    print(f"Wrote {path} ({len(s)} bytes)")


def make_sfx():
    # 1) sfx_bat_latch.raw - E-minor screech / bio-drain hiss (0.35s)
    n = int(SR * 0.35)
    t = np.arange(n, dtype=np.float32) / SR
    env = np.exp(-t * 6.5) * np.minimum(1.0, t / 0.015)
    rng = np.random.default_rng(7)
    noise = rng.uniform(-1, 1, n).astype(np.float32)
    freq = 659.25 * np.exp(-t * 3.8) + 180.0 * np.sin(2 * math.pi * 24.0 * t)
    phase = 2 * math.pi * np.cumsum(freq) / SR
    bat = env * (0.65 * np.sin(phase) + 0.35 * noise)
    save_pcm("sfx_bat_latch.raw", bat)

    # 2) sfx_shield_hit.raw - crisp cyan chime absorb (0.22s)
    n = int(SR * 0.22)
    t = np.arange(n, dtype=np.float32) / SR
    env = np.exp(-t * 14.0) * np.minimum(1.0, t / 0.004)
    sh = env * (0.55 * np.sin(2 * math.pi * 987.77 * t) + 0.45 * np.sin(2 * math.pi * 1479.98 * t))
    save_pcm("sfx_shield_hit.raw", sh)

    # 3) sfx_shield_break.raw - descending energy shatter (0.50s)
    n = int(SR * 0.50)
    t = np.arange(n, dtype=np.float32) / SR
    env = np.exp(-t * 5.2) * np.minimum(1.0, t / 0.008)
    f = 780.0 * np.exp(-t * 4.5) + 90.0
    ph = 2 * math.pi * np.cumsum(f) / SR
    noise = rng.uniform(-1, 1, n).astype(np.float32)
    brk = env * (0.60 * np.sin(ph) + 0.40 * noise * np.exp(-t * 7.0))
    save_pcm("sfx_shield_break.raw", brk)


if __name__ == "__main__":
    make_shield()
    make_sfx()
