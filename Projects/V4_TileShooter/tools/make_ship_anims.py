import os
import math
import numpy as np

OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
KEY = np.array([255, 0, 255], dtype=np.uint8)

def load_rgb(name, w, h):
    raw = open(os.path.join(OUT_DIR, name), "rb").read()
    return np.frombuffer(raw, dtype=np.uint8).reshape((h, w, 3)).copy()

def save_rgb(name, arr):
    path = os.path.join(OUT_DIR, name)
    with open(path, "wb") as f:
        f.write(arr.tobytes())
    print(f"Wrote {name}: {arr.shape[1]}x{arr.shape[0]} ({arr.nbytes} bytes)")

def key_mask(arr):
    return (arr[:, :, 0] == 255) & (arr[:, :, 1] == 0) & (arr[:, :, 2] == 255)

def build_ship_bank():
    base = load_rgb("ship.bin", 128, 64)
    h, w = base.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)

    # Neutral frame (exact original)
    save_rgb("ship_mid.bin", base)

    # Bank UP / Bank DOWN: smooth pitch tilt + subtle wing perspective compression
    for name, tilt in [("ship_up.bin", -1.0), ("ship_dn.bin", 1.0)]:
        nx = (xx - 64.0) / 64.0          # -1 (tail) .. +1 (nose)
        ny = (yy - 32.0) / 32.0          # -1 (top)  .. +1 (bottom)
        # Pitch nose up/down by ~6.5 px + slight roll squash on vertical height
        dy = tilt * nx * 6.5
        sy_raw = 32.0 + (yy - 32.0 - dy) * 1.12
        sx = np.clip(np.round(xx).astype(np.int32), 0, w - 1)
        sy = np.clip(np.round(sy_raw).astype(np.int32), 0, h - 1)
        out = base[sy, sx].copy()
        # Any pixel sampled outside vertical bounds becomes exact colorkey
        oob = (sy_raw < 0) | (sy_raw >= h)
        out[oob] = KEY
        bg = key_mask(out)
        # Subtle cockpit/hull banking highlight on top/bottom edge
        if tilt < 0:
            lit = (~bg) & (ny < -0.1)
            out[lit] = np.clip(out[lit].astype(np.int16) + 14, 0, 255).astype(np.uint8)
        else:
            lit = (~bg) & (ny > 0.1)
            out[lit] = np.clip(out[lit].astype(np.int16) + 12, 0, 255).astype(np.uint8)
        out[bg] = KEY
        save_rgb(name, out)

if __name__ == "__main__":
    build_ship_bank()
