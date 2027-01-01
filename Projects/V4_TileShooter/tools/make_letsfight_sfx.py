r"""
make_letsfight_sfx.py - Generates cockpit-radio pilot shout "Let's fight!"
  Uses Windows System.Speech TTS -> resamples/pitch-shifts down for a gritty male
  arcade pilot voice -> adds subtle radio filter & punch -> saves:
    assets/sfx_letsfight.raw  (22050 Hz interleaved BE 16-bit stereo, 8-byte aligned)
    assets/sfx_letsfight.wav  (preview copy)
"""
import os
import subprocess
import wave
import numpy as np

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets")
TMP_WAV = os.path.join(OUT_DIR, "letsfight_tts.wav")
SR = 22050


def main():
    os.makedirs(os.path.dirname(TMP_WAV), exist_ok=True)
    ps = (
        "Add-Type -AssemblyName System.Speech; "
        "$s = New-Object System.Speech.Synthesis.SpeechSynthesizer; "
        "$s.SelectVoice('Microsoft Zira Desktop'); "
        "$s.Rate = 1; $s.Volume = 100; "
        "$s.SetOutputToWaveFile($env:TILE_TTS_OUTPUT); "
        "$s.Speak('Lets fight!'); "
        "$s.Dispose();"
    )
    subprocess.run(["powershell", "-NoProfile", "-Command", ps], check=True, env=dict(os.environ, TILE_TTS_OUTPUT=TMP_WAV))

    with wave.open(TMP_WAV, "rb") as wf:
        in_sr = wf.getframerate()
        in_ch = wf.getnchannels()
        raw = np.frombuffer(wf.readframes(wf.getnframes()), dtype="<i2").astype(np.float32) / 32768.0
    if in_ch > 1:
        raw = raw.reshape(-1, in_ch).mean(axis=1)

    # Trim leading/trailing silence
    thr = 0.015
    nz = np.where(np.abs(raw) > thr)[0]
    if len(nz):
        s0 = max(0, nz[0] - int(0.03 * in_sr))
        s1 = min(len(raw), nz[-1] + int(0.08 * in_sr))
        raw = raw[s0:s1]

    # Pitch-shift down to rugged male arcade pilot voice (ratio = 0.72 * SR / in_sr)
    out_n = int(len(raw) * (SR / in_sr) / 0.74)
    x_old = np.linspace(0, 1, len(raw))
    x_new = np.linspace(0, 1, out_n)
    sig = np.interp(x_new, x_old, raw)

    # Cockpit radio bandpass (simple gentle high-pass + low-pass) + punchy overdrive
    hp = sig - np.convolve(sig, np.ones(45) / 45.0, mode="same")
    lp = np.convolve(hp, np.hanning(7) / np.hanning(7).sum(), mode="same")

    # Subtle metallic cockpit slapback echo
    echo = np.zeros_like(lp)
    d = int(0.055 * SR)
    if len(lp) > d:
        echo[d:] = lp[:-d] * 0.22
    out = lp + echo

    # Soft normalize & overdrive for punchy arcade radio voice
    mx = np.max(np.abs(out)) + 1e-6
    out = np.tanh((out / mx) * 1.9) * 0.92

    # Tiny fade in/out to avoid clicks
    fi = min(160, len(out) // 8)
    fo = min(600, len(out) // 6)
    out[:fi] *= np.linspace(0, 1, fi)
    out[-fo:] *= np.linspace(1, 0, fo)

    # Stereo widen slightly
    L = np.clip(np.rint(out * 32000), -32767, 32767).astype(np.int16)
    R = np.clip(np.rint(np.roll(out, 9) * 32000), -32767, 32767).astype(np.int16)

    wav_path = os.path.join(OUT_DIR, "sfx_letsfight.wav")
    with wave.open(wav_path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        inter_le = np.empty(len(L) * 2, dtype="<i2")
        inter_le[0::2] = L
        inter_le[1::2] = R
        wf.writeframes(inter_le.tobytes())

    raw_path = os.path.join(OUT_DIR, "sfx_letsfight.raw")
    inter_be = np.empty(len(L) * 2, dtype=">i2")
    inter_be[0::2] = L
    inter_be[1::2] = R
    b_raw = inter_be.tobytes()
    b_raw = b_raw[: len(b_raw) & ~7]
    with open(raw_path, "wb") as f:
        f.write(b_raw)

    print(f"Wrote {raw_path}: {len(b_raw):,} bytes ({len(b_raw)/4/SR:.2f}s @ {SR}Hz BE stereo)")


if __name__ == "__main__":
    main()
