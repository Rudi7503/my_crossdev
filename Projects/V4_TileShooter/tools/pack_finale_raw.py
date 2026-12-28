import os
import numpy as np
from PIL import Image

PROJ = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter"
FIN = os.path.join(PROJ, "assets", "finale")
OUT = os.path.join(FIN, "stage2_finale.raw")

names = [f"swallow_f{i:02d}.jpg" for i in (1, 2, 3)] + [f"throat_f{i:02d}.jpg" for i in range(25)]
assert len(names) == 28
with open(OUT, "wb") as f:
    for fn in names:
        p = os.path.join(FIN, fn)
        im = Image.open(p).convert("RGB")
        assert im.size == (1280, 720), f"{fn}: {im.size}"
        f.write(np.array(im, dtype=np.uint8).tobytes())
sz = os.path.getsize(OUT)
assert sz == 28 * 1280 * 720 * 3
print(f"Wrote {OUT}: {sz:,} bytes ({sz/1048576:.2f} MiB, 28 frames @ 1280x720x24)")
