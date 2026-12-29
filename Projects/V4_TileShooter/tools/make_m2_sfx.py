"""make_m2_sfx.py - Generate Stage Clear fanfare (sfx_clear.raw) in E-minor synthwave."""
import os, math
import numpy as np

OUT = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
SR = 22050

notes = [
    (329.63, 0.14),  # E4
    (392.00, 0.14),  # G4
    (493.88, 0.14),  # B4
    (659.25, 0.42),  # E5
]
chunks = []
for f, dur in notes:
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float32) / SR
    env = np.exp(-t * 5.0) * np.minimum(1.0, t / 0.01)
    sig = env * (0.55 * np.sin(2 * math.pi * f * t) + 0.25 * np.sin(2 * math.pi * f * 2 * t) + 0.20 * np.sin(2 * math.pi * f * 0.5 * t))
    chunks.append(sig)
pcm = np.concatenate(chunks)
s = np.clip(pcm * 115.0, -127, 127).astype(np.int8)
if len(s) & 1:
    s = s[:-1]
path = os.path.join(OUT, "sfx_clear.raw")
with open(path, "wb") as fp:
    fp.write(s.tobytes())
print(f"Wrote {path} ({len(s)} bytes)")
