r"""
pack_pilot_cockpit.py - Builds 3 subtly animated ping-pong cockpit frames:
  assets/pilot_cockpit.raw (3 x 640x360x3 = 2,073,600 bytes = 1.98 MiB)
  Effects (subtle, atmospheric, rock-solid framing):
    - Overhead & console red emergency lights pulse warmly
    - Radar screen cyan glow pulses gently
    - Subtle smoke drift on left & right consoles
    - Tiny 0.5-1 px cockpit idle breathing
"""
import os
import numpy as np
from PIL import Image

SRC = os.environ.get("TILE_SRC", os.path.join(os.path.dirname(__file__), "inputs", "src.jpg"))
OUT_RAW = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets/pilot_cockpit.raw")
OUT_PREV = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets/pilot_preview.png")
W, H = 640, 360


def make_frame(base, step):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    fr = base.copy()

    # 1) Emergency red light pulse (overhead + CRITICAL DAMAGE + PULL BRENCH screens)
    red_strength = [0.0, 0.24, 0.48][step]
    if red_strength > 0.0:
        # Detect bright red/orange emissive pixels naturally
        r, g, b = fr[:, :, 0], fr[:, :, 1], fr[:, :, 2]
        is_red = np.clip((r - np.maximum(g, b) * 1.15 - 45.0) / 140.0, 0.0, 1.0)
        # Soft glow lift on overhead strips + warning panels
        lift = is_red[:, :, None] * np.array([255.0, 65.0, 20.0], dtype=np.float32) * (red_strength * 0.45)
        fr += lift

        # Subtle overhead red ambient bounce
        ceil_glow = np.exp(-(((xx - 395.0) / 110.0) ** 2 + ((yy - 40.0) / 48.0) ** 2))[:, :, None]
        fr += ceil_glow * np.array([255.0, 35.0, 12.0], dtype=np.float32) * (red_strength * 0.20)

    # 2) Radar screen cyan pulse (left console around x=115, y=160)
    cyan_pulse = [0.0, 0.14, 0.28][step]
    radar = np.exp(-(((xx - 115.0) / 44.0) ** 2 + ((yy - 160.0) / 36.0) ** 2))[:, :, None]
    fr += radar * np.array([20.0, 160.0, 210.0], dtype=np.float32) * cyan_pulse

    # 3) Subtle drifting console smoke wisps (left x=150, right x=545)
    drift_y = [0.0, -7.0, -14.0][step]
    for sx, sy, rx, ry, amp in [(152.0, 148.0, 46.0, 65.0, 14.0), (545.0, 175.0, 52.0, 75.0, 16.0)]:
        smoke = np.exp(-(((xx - sx) / rx) ** 2 + ((yy - (sy + drift_y)) / ry) ** 2))[:, :, None]
        wisp = 0.55 + 0.45 * np.sin(yy * 0.08 + step * 1.4 + xx * 0.05)[:, :, None]
        fr += smoke * wisp * amp

    # 4) Tiny 1 px cockpit rumble / breathing shift
    if step == 2:
        fr = np.roll(fr, 1, axis=0)
        fr[0, :] = fr[1, :]

    return np.clip(np.rint(fr), 0, 255).astype(np.uint8)


def main():
    base = np.asarray(Image.open(SRC).convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.float32)
    frames = [make_frame(base, s) for s in (0, 1, 2)]

    with open(OUT_RAW, "wb") as f:
        for fr in frames:
            f.write(fr.tobytes())

    prev = Image.new("RGB", (W * 3, H))
    for i, fr in enumerate(frames):
        prev.paste(Image.fromarray(fr), (i * W, 0))
    prev.resize((1280, 240), Image.LANCZOS).save(OUT_PREV)

    sz = os.path.getsize(OUT_RAW)
    print(f"Wrote {OUT_RAW}: {sz:,} bytes ({sz/1048576:.2f} MiB, 3 x {W}x{H}x3)")
    print(f"Saved preview: {OUT_PREV}")


if __name__ == "__main__":
    main()
