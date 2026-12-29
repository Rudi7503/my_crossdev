import os
import math
import numpy as np
from PIL import Image

OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
PREVIEW = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33\scratch\anim_strip.png"
KEY = np.array([255, 0, 255], dtype=np.uint8)

def load_rgb(name, w, h):
    path = os.path.join(OUT_DIR, name)
    raw = open(path, "rb").read()
    arr = np.frombuffer(raw, dtype=np.uint8).reshape((h, w, 3)).copy()
    return arr

def save_rgb(name, arr):
    path = os.path.join(OUT_DIR, name)
    with open(path, "wb") as f:
        f.write(arr.tobytes())
    print(f"Wrote {name}: {arr.shape[1]}x{arr.shape[0]} ({arr.nbytes} bytes)")

def key_mask(arr):
    return (arr[:, :, 0] == 255) & (arr[:, :, 1] == 0) & (arr[:, :, 2] == 255)

def warp_sprite(arr, dx, dy, glow_fn=None):
    """Nearest-neighbor warp preserving exact #FF00FF colorkey (zero halo!)."""
    h, w = arr.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    sx = np.clip(np.round(xx - dx).astype(np.int32), 0, w - 1)
    sy = np.clip(np.round(yy - dy).astype(np.int32), 0, h - 1)
    out = arr[sy, sx].copy()
    bg = key_mask(out)
    if glow_fn is not None:
        out = glow_fn(out, bg, xx, yy)
    out[bg] = KEY
    return out

def make_boss_frames():
    base = load_rgb("boss.bin", 320, 320)
    h, w = base.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    frames = []

    for i in range(8):
        phase = i * (2.0 * math.pi / 8.0)
        s = math.sin(phase)
        c = math.cos(phase)

        # 1) Tail whip (bottom segmented tail: y > 205)
        tail_w = np.clip((yy - 205.0) / 80.0, 0.0, 1.0)
        tail_dx = tail_w * 12.0 * np.sin(phase + (yy - 205.0) * 0.055)
        tail_dy = tail_w * 4.5 * c

        # 2) Twin arm cannons sway/thrust (left half, middle y)
        arm_w = np.clip((185.0 - xx) / 110.0, 0.0, 1.0) * np.exp(-((yy - 165.0) / 48.0) ** 2)
        arm_dx = arm_w * (-7.5 * s)
        arm_dy = arm_w * (-6.5 * c)

        # 3) Breathing heave on torso/head (y < 185)
        head_w = np.clip((185.0 - yy) / 140.0, 0.0, 1.0)
        head_dy = head_w * (-4.0 * s)
        head_dx = head_w * (2.5 * c)

        dx = tail_dx + arm_dx + head_dx
        dy = tail_dy + arm_dy + head_dy

        # 4) Chest bio-core & purple plasma energy surge
        pulse = 0.5 + 0.5 * math.sin(phase)
        def glow(out, bg, xx_, yy_, p=pulse):
            f = out.astype(np.float32)
            rc = np.exp(-(((xx_ - 166.0) / 28.0) ** 2 + ((yy_ - 136.0) / 28.0) ** 2))
            hot = (~bg) & (f[:, :, 0] > f[:, :, 2] + 35)
            f[hot, 0] = np.clip(f[hot, 0] + 50.0 * p * rc[hot], 0, 255)
            f[hot, 1] = np.clip(f[hot, 1] + 60.0 * p * rc[hot], 0, 255)
            f[hot, 2] = np.clip(f[hot, 2] + 25.0 * p * rc[hot], 0, 255)
            purp = (~bg) & (f[:, :, 2] > f[:, :, 1] + 30) & (xx_ < 180)
            f[purp, 0] = np.clip(f[purp, 0] + 50.0 * (1.0 - p), 0, 255)
            f[purp, 2] = np.clip(f[purp, 2] + 60.0 * (1.0 - p), 0, 255)
            return f.astype(np.uint8)

        fr = warp_sprite(base, dx, dy, glow)
        save_rgb(f"boss_f{i}.bin", fr)
        frames.append(fr)
    return frames

def make_enemy_frames():
    # Enemy 0: Cyber-Bug (88x56) -> 4 smooth stride frames
    e0 = load_rgb("enemy0.bin", 88, 56)
    h, w = e0.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    e0_frames = []
    for i in range(4):
        ph = i * (2.0 * math.pi / 4.0)
        leg_w = np.clip((yy - 28.0) / 20.0, 0.0, 1.0)
        dx0 = leg_w * 4.5 * np.sin(xx * 0.25 + ph)
        dy0 = leg_w * (-2.0 * math.sin(ph))
        fr = warp_sprite(e0, dx0, dy0)
        save_rgb(f"enemy0_f{i}.bin", fr)
        e0_frames.append(fr)

    # Enemy 1: Bio-Interceptor (88x56) -> 4 smooth wing-flap + core surge frames
    e1 = load_rgb("enemy1.bin", 88, 56)
    e1_frames = []
    for i in range(4):
        ph = i * (2.0 * math.pi / 4.0)
        s = math.sin(ph)
        p = 0.5 + 0.5 * s
        fin_w = np.clip((xx - 30.0) / 45.0, 0.0, 1.0)
        dy1 = fin_w * np.where(yy < 28.0, -3.5 * s, 3.5 * s)
        dx1 = np.where(xx < 20.0, -2.0 * p, 0.0)
        def e1_glow(out, bg, xx_, yy_, pulse=p):
            f = out.astype(np.float32)
            core = (~bg) & (f[:, :, 0] > 140) & (f[:, :, 2] > 70)
            f[core, 0] = np.clip(f[core, 0] + 50.0 * pulse, 0, 255)
            f[core, 1] = np.clip(f[core, 1] + 45.0 * pulse, 0, 255)
            return f.astype(np.uint8)
        fr = warp_sprite(e1, dx1, dy1, e1_glow)
        save_rgb(f"enemy1_f{i}.bin", fr)
        e1_frames.append(fr)
    return e0_frames, e1_frames

def main():
    bf = make_boss_frames()
    e0f, e1f = make_enemy_frames()
    # Save visual preview strip (boss 4 frames + enemies 2 frames each)
    prev = Image.new("RGB", (680, 240), (20, 24, 34))
    for i, fr in enumerate(bf):
        prev.paste(Image.fromarray(fr).resize((160, 160)), (10 + i * 165, 8))
    prev.paste(Image.fromarray(e0f[0]), (10, 178))
    prev.paste(Image.fromarray(e0f[1]), (110, 178))
    prev.paste(Image.fromarray(e1f[0]), (230, 178))
    prev.paste(Image.fromarray(e1f[1]), (330, 178))
    prev.save(PREVIEW)
    print(f"Saved animation strip to {PREVIEW}")

if __name__ == "__main__":
    main()
