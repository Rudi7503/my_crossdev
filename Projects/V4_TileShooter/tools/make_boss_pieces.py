import os
import numpy as np

OUT_DIR = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"

def main():
    raw = open(os.path.join(OUT_DIR, "boss_f0.bin"), "rb").read()
    boss = np.frombuffer(raw, dtype=np.uint8).reshape((320, 320, 3)).copy()

    # Slice into 4 clean 160x160 quadrants (multiple of 8 px for _BlitKey24!)
    slices = [
        ("boss_p0.bin", boss[0:160, 0:160]),     # Top-left: skull & jaws
        ("boss_p1.bin", boss[0:160, 160:320]),   # Top-right: crest & spine
        ("boss_p2.bin", boss[160:320, 0:160]),   # Bottom-left: twin arm cannons
        ("boss_p3.bin", boss[160:320, 160:320]), # Bottom-right: torso & tail
    ]
    for name, arr in slices:
        path = os.path.join(OUT_DIR, name)
        with open(path, "wb") as f:
            f.write(arr.tobytes())
        print(f"Wrote {name}: 160x160 ({arr.nbytes} bytes)")

if __name__ == "__main__":
    main()
