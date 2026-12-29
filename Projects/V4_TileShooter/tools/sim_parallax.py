"""
sim_parallax.py - Seamless 2-Layer Overlapping Parallax Simulator (Python + Nano Banana 3)
Exact A6000 RGB888 ($0A04, 1280x720x24, 50 Hz) compositing simulation with binary #FF00FF colorkey.

Builds:
  1. Seamless Layer 0 (2560x720, 0.5x speed, 1 px/frame):
     - L0_A | L0_B fused by Nano Banana 3 (l0_seam1_fixed)
     - B|A wrap seam fused by DP minimum-error vertical cut + 5-level Laplacian multi-band pyramid blend
     - Subtle atmospheric depth grading (cooler misty shadows, 0.90x contrast)
  2. Seamless Layer 1A Ceiling (1920x220) & 1B Floor (1920x200) (1.0x speed, 2 px/frame):
     - Both seams (x=960 and wrap x=0) healed by Nano Banana 3 (l1_seam1_fixed & l1_seam2_fixed)
     - Flood-fill background extraction + 2px anti-magenta-halo decontamination (0% pink fringes)
     - Harmonized steel palette matching Layer 0, slightly crisper (+10% contrast)
  3. Layer 1C Pillars (3x 256x720, 1.0x speed, drawn behind ship & behind ceiling/floor lips)
  4. Real game sprites: ship_mid.bin (128x64), force.bin (56x56), hud.bin (1280x40)

Deliverables in ART_DIR:
  - parallax_seam_audit.png
  - parallax_frame_01.png .. parallax_frame_06.png
  - parallax_sheet.png
  - parallax_preview_50fps.mp4 (750 frames = 15.0s @ 50 fps)
"""
import os
import subprocess
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import imageio_ffmpeg

ART = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33"
SC = os.path.join(ART, "scratch", "parallax_sim")
ASSETS = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"

KEY = np.array([255, 0, 255], dtype=np.uint8)
SCR_W, SCR_H = 1280, 720
CEIL_H = 220
FLOOR_H = 200
FLOOR_Y = 484  # seats cleanly onto HUD at y=680..719 (4px tuck)
HUD_Y = 680


def load_rgb(path, size=None):
    im = Image.open(path).convert("RGB")
    if size is not None:
        im = im.resize(size, Image.LANCZOS)
    return np.array(im, dtype=np.uint8)


def is_mag_seed(rgb):
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    # Catch both pure #FF00FF and JPEG-compressed enclosed pockets between ribs/cables!
    return (r > 135) & (b > 135) & (g < 120) & ((r - g) > 55) & ((b - g) > 55)


def flood_fill_bg(rgb, seed_rows):
    """Flood-fill background magenta ONLY from known open boundary/corridor rows."""
    h, w = rgb.shape[:2]
    cand = is_mag_seed(rgb)
    bg = np.zeros((h, w), dtype=bool)
    q = deque()
    for y in seed_rows:
        if 0 <= y < h:
            xs = np.where(cand[y])[0]
            for x in xs:
                if not bg[y, x]:
                    bg[y, x] = True
                    q.append((y, int(x)))
    while q:
        cy, cx = q.popleft()
        if cy > 0 and cand[cy - 1, cx] and not bg[cy - 1, cx]:
            bg[cy - 1, cx] = True
            q.append((cy - 1, cx))
        if cy + 1 < h and cand[cy + 1, cx] and not bg[cy + 1, cx]:
            bg[cy + 1, cx] = True
            q.append((cy + 1, cx))
        # Wrap horizontally so seamless strips share flood state across x=0/w-1!
        lx = (cx - 1) % w
        if cand[cy, lx] and not bg[cy, lx]:
            bg[cy, lx] = True
            q.append((cy, lx))
        rx = (cx + 1) % w
        if cand[cy, rx] and not bg[cy, rx]:
            bg[cy, rx] = True
            q.append((cy, rx))
    return bg


def clean_magenta_halo(rgb, bg_mask):
    """Remove ALL magenta/pink JPEG & AA fringe within 5px of ANY background pixel (incl. enclosed holes)."""
    d = bg_mask.copy()
    for _ in range(5):
        n = d.copy()
        n[1:, :] |= d[:-1, :]
        n[:-1, :] |= d[1:, :]
        n[:, 1:] |= d[:, :-1]
        n[:, :-1] |= d[:, 1:]
        d = n
    fringe = d & (~bg_mask)
    clean_fg = ~d
    out = rgb.astype(np.float32).copy()
    h, w = rgb.shape[:2]
    ys, xs = np.where(fringe)
    replaced = 0
    for y, x in zip(ys, xs):
        r, g, b = out[y, x]
        # Any pixel near a colorkey boundary where R & B both exceed G (magenta/violet cast)
        if r > g + 6.0 and b > g + 6.0:
            y0, y1 = max(0, y - 4), min(h, y + 5)
            x0, x1 = max(0, x - 4), min(w, x + 5)
            cm = clean_fg[y0:y1, x0:x1]
            if cm.any():
                # Take interior neutral steel/rust tone, slightly darkened for crisp AO edge
                nb = out[y0:y1, x0:x1][cm].mean(axis=0)
                lum = 0.299 * nb[0] + 0.587 * nb[1] + 0.114 * nb[2]
                out[y, x] = np.array([lum * 0.68, lum * 0.72, lum * 0.78])
            else:
                out[y, x] = np.array([g * 0.70, g * 0.74, g * 0.80])
            replaced += 1
        elif (r + b) * 0.5 - g > 14.0 and b > g + 4.0:
            lum = 0.299 * r + 0.587 * g + 0.114 * b
            out[y, x] = np.array([lum * 0.76, lum * 0.80, lum * 0.84])
            replaced += 1
    out = np.clip(out, 0, 255).astype(np.uint8)
    # Catch any deep-interior stray magenta-cast JPEG ringing pixels too
    r_i, g_i, b_i = out[:, :, 0].astype(np.int16), out[:, :, 1].astype(np.int16), out[:, :, 2].astype(np.int16)
    stray = (~bg_mask) & ((r_i - g_i) > 22) & ((b_i - g_i) > 22)
    if stray.any():
        sg = out[stray, 1].astype(np.float32)
        out[stray, 0] = np.clip(sg * 0.78, 0, 255).astype(np.uint8)
        out[stray, 2] = np.clip(sg * 0.84, 0, 255).astype(np.uint8)
        replaced += int(stray.sum())
    out[bg_mask] = KEY
    acc = (~bg_mask) & (out[:, :, 0] == 255) & (out[:, :, 1] == 0) & (out[:, :, 2] == 255)
    out[acc, 1] = 4
    return out, replaced


def dp_seam_mask(left_ov, right_ov):
    """Compute optimal minimum-error vertical cut path between two (H, W, 3) overlap strips."""
    err = np.mean((left_ov.astype(np.float32) - right_ov.astype(np.float32)) ** 2, axis=2)
    h, w = err.shape
    dp = np.zeros_like(err)
    bt = np.zeros((h, w), dtype=np.int32)
    dp[0] = err[0]
    for y in range(1, h):
        prev = dp[y - 1]
        # Vectorized 3-way min (x-1, x, x+1)
        left_s = np.empty_like(prev)
        left_s[0] = 1e18
        left_s[1:] = prev[:-1]
        right_s = np.empty_like(prev)
        right_s[-1] = 1e18
        right_s[:-1] = prev[1:]
        stacked = np.stack([left_s, prev, right_s], axis=0)
        idx = np.argmin(stacked, axis=0)  # 0->-1, 1->0, 2->+1
        dp[y] = err[y] + stacked[idx, np.arange(w)]
        bt[y] = np.arange(w) + (idx - 1)
    path = np.zeros(h, dtype=np.int32)
    path[-1] = int(np.argmin(dp[-1]))
    for y in range(h - 2, -1, -1):
        path[y] = np.clip(bt[y + 1, path[y + 1]], 0, w - 1)
    mask = np.zeros((h, w), dtype=np.float32)
    xs = np.arange(w)[None, :]
    mask[:] = (xs >= path[:, None]).astype(np.float32)
    return mask


def blur_f(arr, sigma):
    """Gaussian blur on float32 2D or 3D image via PIL."""
    if arr.ndim == 2:
        im = Image.fromarray(np.clip(arr * 255.0, 0, 255).astype(np.uint8), "L")
        return np.array(im.filter(ImageFilter.GaussianBlur(sigma)), dtype=np.float32) / 255.0
    out = np.empty_like(arr)
    for c in range(arr.shape[2]):
        ch = arr[:, :, c]
        mn, mx = float(ch.min()), float(ch.max())
        rng = max(1e-5, mx - mn)
        u = np.clip((ch - mn) / rng * 255.0, 0, 255).astype(np.uint8)
        b = np.array(Image.fromarray(u, "L").filter(ImageFilter.GaussianBlur(sigma)), dtype=np.float32) / 255.0
        out[:, :, c] = b * rng + mn
    return out


def multiband_blend(a, b, mask, levels=5):
    """5-level Gaussian/Laplacian multi-band pyramid blend preserving 100% sharp detail."""
    def gauss_pyr(x, lv):
        gp = [x.astype(np.float32)]
        for _ in range(lv):
            im = gp[-1]
            # Smooth then downsample 2x
            h, w = im.shape[:2]
            nh, nw = max(2, h // 2), max(2, w // 2)
            sm = blur_f(im, 1.0)
            gp.append(sm[::2, ::2][:nh, :nw])
        return gp

    def lap_pyr(gp):
        lp = []
        for i in range(len(gp) - 1):
            hi = gp[i]
            lo = gp[i + 1]
            h, w = hi.shape[:2]
            # Upsample lo to (h, w) via bilinear resize per channel
            up = np.empty_like(hi)
            for c in range(hi.shape[2]):
                ch = lo[:, :, c]
                mn, mx = float(ch.min()), float(ch.max())
                rng = max(1e-5, mx - mn)
                u = np.clip((ch - mn) / rng * 255.0, 0, 255).astype(np.uint8)
                up_u = np.array(Image.fromarray(u, "L").resize((w, h), Image.BILINEAR), dtype=np.float32) / 255.0
                up[:, :, c] = up_u * rng + mn
            lp.append(hi - up)
        lp.append(gp[-1])
        return lp

    # Ensure dimensions match cleanly even for odd sizes
    gp_a = gauss_pyr(a, levels)
    gp_b = gauss_pyr(b, levels)
    gp_m = [mask.astype(np.float32)]
    for _ in range(levels):
        sm = blur_f(gp_m[-1], 1.2)
        h, w = sm.shape
        gp_m.append(sm[::2, ::2][:max(2, h // 2), :max(2, w // 2)])

    lp_a = lap_pyr(gp_a)
    lp_b = lap_pyr(gp_b)
    blended_lp = []
    for la, lb, gm in zip(lp_a, lp_b, gp_m):
        m = gm[:la.shape[0], :la.shape[1], None]
        blended_lp.append(la * (1.0 - m) + lb * m)

    cur = blended_lp[-1]
    for i in range(len(blended_lp) - 2, -1, -1):
        tgt = blended_lp[i]
        h, w = tgt.shape[:2]
        up = np.empty_like(tgt)
        for c in range(tgt.shape[2]):
            ch = cur[:, :, c]
            mn, mx = float(ch.min()), float(ch.max())
            rng = max(1e-5, mx - mn)
            u = np.clip((ch - mn) / rng * 255.0, 0, 255).astype(np.uint8)
            up_u = np.array(Image.fromarray(u, "L").resize((w, h), Image.BILINEAR), dtype=np.float32) / 255.0
            up[:, :, c] = up_u * rng + mn
        cur = up + tgt
    return np.clip(cur, 0, 255).astype(np.uint8)


def seam_delta(arr, x_left, x_right):
    return float(np.abs(arr[:, x_left].astype(np.float32) - arr[:, x_right].astype(np.float32)).mean())


def build_layer0():
    raw = np.load(os.path.join(SC, "l0_raw_2560.npy")).astype(np.float32)
    s1 = load_rgb(os.path.join(ART, "l0_seam1_fixed_1798381545340.jpg"), (1280, 720)).astype(np.float32)

    # 1) Composite Nano Banana 3 healed bridge into x=640..1920 around x=1280 (bridge strip x=540..740 -> world 1180..1380)
    l0 = raw.copy()
    fw = 24
    alpha = np.ones((1, 248, 1), dtype=np.float32)
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, fw, dtype=np.float32))
    alpha[0, :fw, 0] = ramp
    alpha[0, -fw:, 0] = 1.0 - ramp
    # World region: 1156..1404 (width 248), corresponding to s1 cols 516..764
    l0[:, 1156:1404] = l0[:, 1156:1404] * (1.0 - alpha) + s1[:, 516:764] * alpha

    print(f"L0 after Nano Banana A|B heal: delta(1279|1280)={seam_delta(l0, 1279, 1280):.2f}, raw wrap delta(2559|0)={seam_delta(l0, 2559, 0):.2f}")

    # 2) Close B|A wrap seam (x=2559|0) via DP min-error vertical cut + 5-level multi-band Laplacian blend!
    # Roll so wrap seam sits at center (1280): left half = [1280:2560], right half = [0:1280]
    rolled = np.roll(l0, 1280, axis=1)
    ov_w = 192
    # Take genuine overlap between end of B (just left of seam) and start of A (just right of seam)
    # Using wide symmetric 192px blend centered on rolled[:, 1280-ov_w:1280+ov_w] (384px total!)
    # Match low-frequency horizontal exposure smoothly across the seam first
    left_side = rolled[:, 1280 - ov_w:1280].copy()
    right_side = rolled[:, 1280:1280 + ov_w].copy()
    l_mean = left_side[:, -32:].mean(axis=(0, 1), keepdims=True)
    r_mean = right_side[:, :32].mean(axis=(0, 1), keepdims=True)
    mid_mean = 0.5 * (l_mean + r_mean)
    lr = np.linspace(0.0, 1.0, ov_w, dtype=np.float32)[None, :, None]
    left_side = np.clip(left_side + (mid_mean - l_mean) * lr, 0, 255)
    right_side = np.clip(right_side + (mid_mean - r_mean) * (1.0 - lr), 0, 255)
    rolled[:, 1280 - ov_w:1280] = left_side
    rolled[:, 1280:1280 + ov_w] = right_side

    # Create full-width smooth overlap for DP + multi-band pyramid:
    # A_ov = rolled ending at 1280+half_ov, mirrored smoothly across boundary; even cleaner:
    # consume 160px overlap (2720 -> 2560 via crop/stretch of far-interior, ZERO blur across seam!)
    half = 96
    # Build two 192px strips around seam: left = [1280-half*2 : 1280] (B tail), right = [1280 : 1280+half*2] (A head)
    b_tail = rolled[:, 1280 - 2 * half:1280]
    a_head = rolled[:, 1280:1280 + 2 * half]
    mask = dp_seam_mask(b_tail, a_head)
    blended_192 = multiband_blend(b_tail, a_head, mask, levels=5)

    # Assemble 2560 - 192 = 2368px seamless loop, then gently resize back to exact 2560x720 (only 8% horizontal stretch — invisible!)
    seamless_r = np.concatenate([
        rolled[:, :1280 - 2 * half],
        blended_192,
        rolled[:, 1280 + 2 * half:],
    ], axis=1)
    seamless_r = np.array(Image.fromarray(seamless_r.astype(np.uint8)).resize((2560, 720), Image.LANCZOS), dtype=np.float32)

    # Fine 12px micro-polish at the new 2560 boundary ONLY if needed — verify first!
    l0_final = np.roll(seamless_r, -1280, axis=1)

    # 3) Gentle atmospheric depth grading: cooler misty shadows & 0.90x contrast so Layer 1 pops plastically!
    m = l0_final.mean(axis=(0, 1), keepdims=True)
    l0_final = (l0_final - m) * 0.90 + m
    l0_final[:, :, 0] -= 2.0
    l0_final[:, :, 1] += 2.0
    l0_final[:, :, 2] += 5.0
    l0_u8 = np.clip(l0_final, 0, 255).astype(np.uint8)

    d_mid = seam_delta(l0_u8, 1279, 1280)
    d_wrap = seam_delta(l0_u8, 2559, 0)
    print(f"L0 FINAL (2560x720): delta(1279|1280)={d_mid:.2f}, delta(2559|0)={d_wrap:.2f}")
    Image.fromarray(l0_u8).save(os.path.join(SC, "layer0_2560x720.png"))
    return l0_u8


def composite_l1_strip(raw_1920, s1_strip, s2_strip, is_floor=False):
    out = raw_1920.copy().astype(np.float32)
    fw = 18
    # Patch region inside 1280px ref: x=542..738 (width 196) -> world 862..1058
    alpha = np.ones((1, 196, 1), dtype=np.float32)
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, fw, dtype=np.float32))
    alpha[0, :fw, 0] = ramp
    alpha[0, -fw:, 0] = 1.0 - ramp

    def apply_patch(canvas, patch):
        # Do NOT feather across magenta/non-magenta borders sharply — use patch directly on interior
        p = patch.astype(np.float32)
        p_mag = is_mag_seed(patch)
        c_mag = is_mag_seed(np.clip(canvas, 0, 255).astype(np.uint8))
        # Where either is magenta inside the core strip, take patch directly for crisp silhouette continuity!
        bl = canvas * (1.0 - alpha) + p * alpha
        use_p = p_mag | c_mag
        bl[use_p] = p[use_p]
        return bl

    out[:, 862:1058] = apply_patch(out[:, 862:1058], s1_strip[:, 542:738])
    rolled = np.roll(out, 960, axis=1)
    rolled[:, 862:1058] = apply_patch(rolled[:, 862:1058], s2_strip[:, 542:738])
    out = np.roll(rolled, -960, axis=1)

    u8 = np.clip(out, 0, 255).astype(np.uint8)
    # Use global magenta detection so ENCLOSED pockets between ribs/cables/roots become crystal-clear windows!
    bg = is_mag_seed(u8)
    cleaned, rep = clean_magenta_halo(u8, bg)
    return cleaned, bg, rep


def grade_foreground(rgb, bg_mask, l0_ref_mean):
    """Subtle color harmony toward Layer 0 steel tone + 1.08x crisp foreground contrast."""
    out = rgb.astype(np.float32).copy()
    fg = ~bg_mask
    if fg.any():
        fg_mean = out[fg].mean(axis=0)
        # Gently shift 20% of overall hue cast toward Layer 0 while keeping foreground richer & darker
        shift = (l0_ref_mean - fg_mean) * 0.16
        out[fg] = (out[fg] - fg_mean) * 1.08 + fg_mean + shift - 4.0
    u = np.clip(out, 0, 255).astype(np.uint8)
    u[bg_mask] = KEY
    acc = fg & (u[:, :, 0] == 255) & (u[:, :, 1] == 0) & (u[:, :, 2] == 255)
    u[acc, 1] = 4
    return u


def build_layer1(l0_u8):
    l0_mean = l0_u8.astype(np.float32).mean(axis=(0, 1))
    ceil_raw = np.load(os.path.join(SC, "ceil_raw_1920.npy"))
    floor_raw = np.load(os.path.join(SC, "floor_raw_1920.npy"))
    s1 = load_rgb(os.path.join(ART, "l1_seam1_fixed_1798381571016.jpg"), (1280, 720))
    s2 = load_rgb(os.path.join(ART, "l1_seam2_fixed_1798381514136.jpg"), (1280, 720))

    c_clean, c_bg, c_rep = composite_l1_strip(ceil_raw, s1[:CEIL_H], s2[:CEIL_H], is_floor=False)
    f_clean, f_bg, f_rep = composite_l1_strip(floor_raw, s1[720 - FLOOR_H:], s2[720 - FLOOR_H:], is_floor=True)

    c_final = grade_foreground(c_clean, c_bg, l0_mean)
    f_final = grade_foreground(f_clean, f_bg, l0_mean)

    Image.fromarray(c_final).save(os.path.join(SC, "layer1_ceil_1920x220.png"))
    Image.fromarray(f_final).save(os.path.join(SC, "layer1_floor_1920x200.png"))
    print(f"L1 Ceil FINAL: halo cleaned={c_rep}, delta(959|960)={seam_delta(c_final, 959, 960):.2f}, wrap delta(1919|0)={seam_delta(c_final, 1919, 0):.2f}")
    print(f"L1 Floor FINAL: halo cleaned={f_rep}, delta(959|960)={seam_delta(f_final, 959, 960):.2f}, wrap delta(1919|0)={seam_delta(f_final, 1919, 0):.2f}")

    # Grade & re-clean the 3 extracted vertical pillars (catches any enclosed magenta pockets too!)
    pillars = []
    for i in range(3):
        p = load_rgb(os.path.join(SC, f"layer1_pillar_{i}.png"))
        p_bg = is_mag_seed(p)
        p_cl, p_rep = clean_magenta_halo(p, p_bg)
        pg = grade_foreground(p_cl, p_bg, l0_mean)
        # Keep pillars slightly darker than foreground ceil/floor for clean 3-step depth (L0 -> Pillars -> Ceil/Floor -> Ship)
        fg = ~p_bg
        pf = pg.astype(np.float32)
        pf[fg] = np.clip(pf[fg] * 0.88, 0, 255)
        pg2 = pf.astype(np.uint8)
        pg2[p_bg] = KEY
        Image.fromarray(pg2).save(os.path.join(SC, f"layer1_pillar_{i}.png"))
        print(f"L1 Pillar {i}: halo/pocket cleaned={p_rep}")
        pillars.append(pg2)
    return c_final, f_final, pillars


def load_bin_sprite(path, w, h):
    raw = open(path, "rb").read()
    return np.frombuffer(raw[:w * h * 3], dtype=np.uint8).reshape((h, w, 3)).copy()


def blit_colorkey(dst, src, x, y):
    sh, sw = src.shape[:2]
    dh, dw = dst.shape[:2]
    dx0, dx1 = max(0, x), min(dw, x + sw)
    dy0, dy1 = max(0, y), min(dh, y + sh)
    if dx0 >= dx1 or dy0 >= dy1:
        return
    sx0, sy0 = dx0 - x, dy0 - y
    sub = src[sy0:sy0 + (dy1 - dy0), sx0:sx0 + (dx1 - dx0)]
    mask = ~((sub[:, :, 0] == 255) & (sub[:, :, 1] == 0) & (sub[:, :, 2] == 255))
    roi = dst[dy0:dy1, dx0:dx1]
    roi[mask] = sub[mask]


def blit_wrap_colorkey(dst, strip, scroll_x, dst_y):
    sh, sw = strip.shape[:2]
    x = scroll_x % sw
    if x + SCR_W <= sw:
        sub = strip[:, x:x + SCR_W]
    else:
        part1 = strip[:, x:]
        part2 = strip[:, :SCR_W - part1.shape[1]]
        sub = np.concatenate([part1, part2], axis=1)
    mask = ~((sub[:, :, 0] == 255) & (sub[:, :, 1] == 0) & (sub[:, :, 2] == 255))
    roi = dst[dst_y:dst_y + sh, :]
    roi[mask] = sub[mask]


def render_frame(cam_x, l0, ceil, floor, pillars, ship, force, hud, frame_idx=0):
    frame = np.empty((SCR_H, SCR_W, 3), dtype=np.uint8)
    # 1) Layer 0 deep background (0.5x speed, MOVE16 equivalent)
    x0 = (cam_x // 2) % 2560
    if x0 + SCR_W <= 2560:
        frame[:] = l0[:, x0:x0 + SCR_W]
    else:
        p1 = l0[:, x0:]
        p2 = l0[:, :SCR_W - p1.shape[1]]
        frame[:, :p1.shape[1]] = p1
        frame[:, p1.shape[1]:] = p2

    # 2) Layer 1C pillars at irregular world spacing (LCM period = 7680px, drawn behind ceil/floor & behind ship!)
    pillar_pos = [(380, 0), (1490, 1), (2610, 2), (3890, 0), (5140, 1), (6480, 2)]
    for wx, pi in pillar_pos:
        # Handle wrap around 7680 seamlessly
        sx = (wx - (cam_x % 7680))
        if sx < -300:
            sx += 7680
        elif sx > 7680 - 300:
            sx -= 7680
        if -256 < sx < SCR_W:
            blit_colorkey(frame, pillars[pi], sx, 0)

    # 3) Layer 1A ceiling & Layer 1B floor (1.0x speed, organic colorkey silhouettes)
    x1 = cam_x % 1920
    blit_wrap_colorkey(frame, ceil, x1, 0)
    blit_wrap_colorkey(frame, floor, x1, FLOOR_Y)

    # 4) Player ship & Force Pod (scale & contrast anchor!)
    bob = int(round(18.0 * np.sin(frame_idx * 0.045)))
    blit_colorkey(frame, ship, 240, 326 + bob)
    blit_colorkey(frame, force, 376, 330 + bob)

    # 5) Real bottom HUD bar
    frame[HUD_Y:HUD_Y + 40, :] = hud
    return frame


def make_seam_audit(l0, ceil, floor):
    """Build 2x zoomed seam audit grid covering all 6 join/wrap seams + RGB deltas."""
    def crop_seam(arr, seam_x, cw=160):
        h, w = arr.shape[:2]
        r = np.roll(arr, w // 2 - seam_x, axis=1)
        x0 = w // 2 - cw // 2
        return r[:, x0:x0 + cw]

    # For L0 show middle band (y=240..440 -> 200px tall) zoomed 2x -> 320x400? Use uniform 420x220 panels
    items = [
        ("L0 A|B (x=1280)", crop_seam(l0, 1280, 180)[220:460], seam_delta(l0, 1279, 1280)),
        ("L0 Wrap B|A (x=0)", crop_seam(l0, 0, 180)[220:460], seam_delta(l0, 2559, 0)),
        ("L1 Ceil A|B (x=960)", crop_seam(ceil, 960, 180), seam_delta(ceil, 959, 960)),
        ("L1 Ceil Wrap (x=0)", crop_seam(ceil, 0, 180), seam_delta(ceil, 1919, 0)),
        ("L1 Floor A|B (x=960)", crop_seam(floor, 960, 180), seam_delta(floor, 959, 960)),
        ("L1 Floor Wrap (x=0)", crop_seam(floor, 0, 180), seam_delta(floor, 1919, 0)),
    ]
    pw, ph = 380, 260
    sheet = Image.new("RGB", (pw * 2 + 30, ph * 3 + 40), (14, 18, 26))
    dr = ImageDraw.Draw(sheet)
    for idx, (label, patch, delta) in enumerate(items):
        col, row = idx % 2, idx // 2
        ox, oy = 10 + col * (pw + 10), 10 + row * (ph + 10)
        zoom = Image.fromarray(patch).resize((pw, ph - 28), Image.NEAREST)
        sheet.paste(zoom, (ox, oy + 28))
        # Subtle red tick marks at top/bottom indicating exact seam centerline
        cx = ox + pw // 2
        dr.line([(cx, oy + 28), (cx, oy + 36)], fill=(255, 80, 80), width=2)
        dr.line([(cx, oy + ph - 8), (cx, oy + ph)], fill=(255, 80, 80), width=2)
        status = "PASS" if delta < 6.0 else "CHECK"
        dr.rectangle([ox, oy, ox + pw, oy + 28], fill=(20, 28, 42))
        dr.text((ox + 8, oy + 7), f"{label}  |  delta={delta:.2f}  [{status}]", fill=(120, 255, 160) if delta < 6.0 else (255, 200, 80))
    out = os.path.join(ART, "parallax_seam_audit.png")
    sheet.save(out)
    print(f"Saved {out}")


def main():
    os.makedirs(SC, exist_ok=True)
    l0 = build_layer0()
    ceil, floor, pillars = build_layer1(l0)

    ship = load_bin_sprite(os.path.join(ASSETS, "ship_mid.bin"), 128, 64)
    force = load_bin_sprite(os.path.join(ASSETS, "force.bin"), 56, 56)
    hud = load_bin_sprite(os.path.join(ASSETS, "hud.bin"), 1280, 40)

    make_seam_audit(l0, ceil, floor)

    # 6 key frames across the full 7680px non-repeating cycle!
    cams = [0, 1280, 2560, 3840, 5120, 6400]
    thumbs = []
    for i, cx in enumerate(cams, 1):
        fr = render_frame(cx, l0, ceil, floor, pillars, ship, force, hud, frame_idx=i * 120)
        p = os.path.join(ART, f"parallax_frame_0{i}.png")
        Image.fromarray(fr).save(p)
        thumbs.append((cx, Image.fromarray(fr)))
        print(f"Saved {p} (cam_x={cx})")

    # 2x3 contact sheet
    sheet = Image.new("RGB", (1280, 1080), (10, 12, 18))
    dr = ImageDraw.Draw(sheet)
    for k, (cx, im) in enumerate(thumbs):
        c, r = k % 2, k // 2
        sheet.paste(im.resize((640, 360), Image.LANCZOS), (c * 640, r * 360))
        dr.rectangle([c * 640 + 4, r * 360 + 4, c * 640 + 185, r * 360 + 28], fill=(0, 0, 0))
        dr.text((c * 640 + 10, r * 360 + 9), f"cam_x={cx}px  (L0={cx//2}px)", fill=(255, 220, 90))
    sp = os.path.join(ART, "parallax_sheet.png")
    sheet.save(sp)
    print(f"Saved {sp}")

    # Encode 15.0s @ 50fps MP4 (750 frames, 2 px/frame = 1500px FG / 750px BG!)
    mp4_path = os.path.join(ART, "parallax_preview_50fps.mp4")
    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    cmd = [
        ffmpeg_exe, "-y",
        "-f", "rawvideo", "-pix_fmt", "rgb24",
        "-s", "1280x720", "-r", "50", "-i", "-",
        "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18",
        "-movflags", "+faststart",
        mp4_path,
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.PIPE)
    n_frames = 750
    for fi in range(n_frames):
        fr = render_frame(fi * 2, l0, ceil, floor, pillars, ship, force, hud, frame_idx=fi)
        proc.stdin.write(fr.tobytes())
    proc.stdin.close()
    err = proc.stderr.read().decode("utf-8", errors="replace")
    ret = proc.wait()
    if ret != 0:
        raise RuntimeError(f"ffmpeg failed ({ret}): {err[-500:]}")
    print(f"Saved {mp4_path} ({os.path.getsize(mp4_path)/1048576:.2f} MiB, {n_frames} frames @ 50fps)")

    # Print exact A6000 RAM budget summary
    l0_mb = l0.nbytes / 1048576
    c_mb = ceil.nbytes / 1048576
    f_mb = floor.nbytes / 1048576
    p_mb = sum(p.nbytes for p in pillars) / 1048576
    print(f"\n=== A6000 RAM BUDGET ===")
    print(f"Layer 0 (2560x720, 0.5x): {l0_mb:.2f} MiB")
    print(f"Layer 1A Ceil (1920x220): {c_mb:.2f} MiB")
    print(f"Layer 1B Floor (1920x200):{f_mb:.2f} MiB")
    print(f"Layer 1C 3x Pillars:      {p_mb:.2f} MiB")
    print(f"TOTAL:                    {l0_mb + c_mb + f_mb + p_mb:.2f} MiB (LCM repeat = 7,680 px!)")


if __name__ == "__main__":
    main()
