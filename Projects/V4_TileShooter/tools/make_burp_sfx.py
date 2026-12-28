import os
import wave
import numpy as np

out_dir = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"
sr = 22050
dur = 1.25
n = (int(sr * dur) // 2) * 2
t = np.linspace(0, dur, n, endpoint=False)

rng = np.random.default_rng(77)
# Deep resonant guttural burp pitch glide (115 -> 72 -> 58 -> 46 Hz)
f0 = 115.0 * np.exp(-1.15 * t) + 38.0 + 7.5 * np.sin(2 * np.pi * 24.0 * t)
phase = 2 * np.pi * np.cumsum(f0) / sr

glottal = (
    np.sin(phase)
    + 0.65 * np.sin(2 * phase)
    + 0.45 * np.sin(3 * phase)
    + 0.30 * np.sin(4 * phase)
)
bubble = 0.65 + 0.35 * np.sin(2 * np.pi * 17.5 * t + 0.8 * np.sin(2 * np.pi * 6.5 * t))
noise = rng.normal(0, 1, n)
kernel = np.hanning(19)
kernel /= kernel.sum()
rumble = np.convolve(noise, kernel, mode="same") * 1.4

env = np.minimum(1.0, t / 0.06) * np.exp(-2.1 * np.maximum(0.0, t - 0.14))
env *= np.clip((dur - t) / 0.12, 0.0, 1.0)

sig = (0.72 * glottal * bubble + 0.28 * rumble * (0.5 + 0.5 * bubble)) * env
sig = np.tanh(sig * 1.75) * 0.88

L = np.clip(np.rint(sig * 32000), -32767, 32767).astype(np.int16)
R = np.clip(np.rint(np.roll(sig, 18) * 32000), -32767, 32767).astype(np.int16)

wav_path = os.path.join(out_dir, "sfx_burp.wav")
with wave.open(wav_path, "wb") as wf:
    wf.setnchannels(2)
    wf.setsampwidth(2)
    wf.setframerate(sr)
    inter_le = np.empty(n * 2, dtype="<i2")
    inter_le[0::2] = L
    inter_le[1::2] = R
    wf.writeframes(inter_le.tobytes())

raw_path = os.path.join(out_dir, "sfx_burp.raw")
inter_be = np.empty(n * 2, dtype=">i2")
inter_be[0::2] = L
inter_be[1::2] = R
b_raw = inter_be.tobytes()
b_raw = b_raw[: len(b_raw) & ~7]
with open(raw_path, "wb") as f:
    f.write(b_raw)

print(f"Wrote {wav_path} ({os.path.getsize(wav_path):,} bytes) and {raw_path} ({len(b_raw):,} bytes)")
