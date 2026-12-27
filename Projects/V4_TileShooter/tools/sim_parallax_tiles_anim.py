"""
sim_parallax_tiles_anim.py - Lossless Occlusion Culling + Weber-Law 16x16 Tile Reuse
                             + 3-Phase Staggered Background Animations
Exact A6000 RGB888 ($0A04, 1280x720x24, 50 Hz) compositing simulation with binary #FF00FF colorkey.

Inputs (already prepared seamless Nano Banana 3 parallax layers, NO regeneration):
  - layer0_2560x720.png      (2560x720, 0.5x speed; visible ty=7..35 -> 16/45 rows 100% occluded!)
  - layer1_ceil_1920x220.png (1920x220 -> padded +4 bottom #FF00FF rows to 1920x224, 1.0x speed)
  - layer1_floor_1920x200.png(1920x200 -> padded +8 top    #FF00FF rows to 1920x208, 1.0x speed, FLOOR_Y_PADDED=476)
  - layer1_pillar_0..2.png   (256x720 each, 1.0x speed; visible ty=7..35 -> 16/45 rows 100% occluded!)
  - assets/ship_mid.bin (128x64), force.bin (56x56), hud.bin (1280x40)

Outputs in ART_DIR:
  - parallax_tile_reuse_compare.png
  - parallax_anim_closeup.png
  - parallax_anim_sheet.png
  - parallax_anim_50fps.mp4 (750 frames = 15.0s @ 50 fps)
"""
import os
import time
import subprocess
import numpy as np
from collections import deque
from PIL import Image, ImageDraw, ImageFilter
import imageio_ffmpeg

ART = r"C:\Users\Papa\.gemini\antigravity\brain\f2b04096-634c-4541-b310-32195038dc33"
SC = os.path.join(ART, "scratch", "parallax_sim")
ASSETS = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets"

KEY = np.array([255, 0, 255], dtype=np.uint8)
SCR_W, SCR_H = 1280, 720
FLOOR_Y = 484
FLOOR_Y_PADDED = 476  # 8 #FF00FF pad rows at top -> pixel row 8 sits at y=484
HUD_Y = 680
TILE = 16
# Exact lossless occlusion band for Layer 0 & Pillars:
#   layer1_ceil is 100% opaque for screen y=0..114 (7 full rows: ty=0..6)
#   layer1_floor + HUD are 100% opaque for screen y=566..719 (9 full rows: ty=36..44)
VIS_TY0 = 7
VIS_TY1 = 36  # exclusive: y=112..575 (29 visible rows out of 45)
QUALITY_SCALE = float(os.environ.get("QUALITY_SCALE", "1.0"))


def load_rgb(path):
    return np.array(Image.open(path).convert("RGB"), dtype=np.uint8)


def load_bin_sprite(path, w, h):
    raw = open(path, "rb").read()
    return np.frombuffer(raw[:w * h * 3], dtype=np.uint8).reshape((h, w, 3)).copy()


def is_key_mask(arr):
    return (arr[:, :, 0] == 255) & (arr[:, :, 1] == 0) & (arr[:, :, 2] == 255)


def enforce_colorkey(arr, orig_key_mask):
    """Restore exact binary #FF00FF colorkey mask and clamp accidental fg #FF00FF to (255,4,255)."""
    out = arr.copy()
    acc = (~orig_key_mask) & is_key_mask(out)
    if acc.any():
        out[acc, 1] = 4
    out[orig_key_mask] = KEY
    return out


def pad_layer(arr, top=0, bottom=0):
    h, w, c = arr.shape
    out = np.empty((h + top + bottom, w, c), dtype=np.uint8)
    out[:] = KEY
    out[top:top + h, :, :] = arr
    return out


def flip_tile(tile, flip_code):
    if flip_code == 0:
        return tile
    if flip_code == 1:
        return tile[:, ::-1, :]
    if flip_code == 2:
        return tile[::-1, :, :]
    return tile[::-1, ::-1, :]


def flip_mask(mask, flip_code):
    if flip_code == 0:
        return mask
    if flip_code == 1:
        return mask[:, ::-1]
    if flip_code == 2:
        return mask[::-1, :]
    return mask[::-1, ::-1]


def build_weight_matrix():
    w = np.ones((TILE, TILE), dtype=np.float32)
    # 2nd ring = 1.5
    w[1, :] = 1.5
    w[-2, :] = 1.5
    w[:, 1] = 1.5
    w[:, -2] = 1.5
    # Outer 1px rim = 2.5
    w[0, :] = 2.5
    w[-1, :] = 2.5
    w[:, 0] = 2.5
    w[:, -1] = 2.5
    return w


WEIGHT_M = build_weight_matrix()
WEIGHT_SUM = float(WEIGHT_M.sum()) * 3.0


def tile_desc_4x4(tile_f):
    return tile_f.reshape(4, 4, 4, 4, 3).mean(axis=(1, 3)).reshape(48)


def tile_grad_energy(tile_f, fg_mask):
    dx_valid = fg_mask[:, 1:] & fg_mask[:, :-1]
    dy_valid = fg_mask[1:, :] & fg_mask[:-1, :]
    total = 0.0
    cnt = 0
    if dx_valid.any():
        gx = np.abs(tile_f[:, 1:, :] - tile_f[:, :-1, :]).mean(axis=2)
        total += float(gx[dx_valid].sum())
        cnt += int(dx_valid.sum())
    if dy_valid.any():
        gy = np.abs(tile_f[1:, :, :] - tile_f[:-1, :, :]).mean(axis=2)
        total += float(gy[dy_valid].sum())
        cnt += int(dy_valid.sum())
    return total / cnt if cnt > 0 else 0.0


def edge_guard_ok(t_f, c_f, fg_mask, thresh):
    edges = [
        (0, slice(None)),
        (TILE - 1, slice(None)),
        (slice(None), 0),
        (slice(None), TILE - 1),
    ]
    for r_s, c_s in edges:
        em = fg_mask[r_s, c_s]
        if em.any():
            diff = np.abs(t_f[r_s, c_s] - c_f[r_s, c_s])[em].mean()
            if diff > thresh:
                return False
    return True


def weber_thresholds(grad, q):
    """
    Weber-Law adaptive thresholds:
      - STRICT on smooth fog/mist (prevents visible 16x16 checkerboard blocks!)
      - TOLERANT on busy high-contrast biomech steel/ribs (eye masks fine texture variance!)
    Returns (w_thresh, e_thresh, nb_pad).
    """
    if grad < 2.5:
        return 5.0 * q, 5.2 * q, 2.2 * q
    if grad < 5.0:
        return 7.5 * q, 8.2 * q, 3.3 * q
    if grad < 9.0:
        return 12.0 * q, 13.5 * q, 5.0 * q
    if grad < 14.0:
        return 16.5 * q, 19.5 * q, 7.0 * q
    return 21.0 * q, 25.0 * q, 9.0 * q


def deduplicate_layers(layers_dict, quality_scale=1.0):
    """
    Lossless occlusion culling (VIS_TY0..VIS_TY1 for L0 & Pillars) + Weber-Law
    cross-layer 16x16 deduplication with 4-flip matching and real-neighbor continuity guard.
    """
    t0 = time.time()
    atlas = [np.broadcast_to(KEY, (TILE, TILE, 3)).copy()]

    def make_pool():
        cap = 512
        return {
            "tiles": np.empty((cap, TILE, TILE, 3), dtype=np.float32),
            "descs": np.empty((cap, 48), dtype=np.float32),
            "masks": np.empty((cap, TILE, TILE), dtype=bool),
            "ids": np.empty(cap, dtype=np.int32),
            "count": 0,
            "cap": cap,
        }

    op_pool = make_pool()
    sk_pool = make_pool()

    def pool_add(pool, t_f, d, m, tid):
        if pool["count"] >= pool["cap"]:
            nc = pool["cap"] * 2
            for k, shp in [("tiles", (nc, TILE, TILE, 3)), ("descs", (nc, 48)), ("masks", (nc, TILE, TILE)), ("ids", (nc,))]:
                arr = np.empty(shp, dtype=pool[k].dtype)
                arr[:pool["count"]] = pool[k][:pool["count"]]
                pool[k] = arr
            pool["cap"] = nc
        idx = pool["count"]
        pool["tiles"][idx] = t_f
        pool["descs"][idx] = d
        pool["masks"][idx] = m
        pool["ids"][idx] = tid
        pool["count"] += 1

    tile_id_maps = {}
    flip_maps = {}
    recon = {}
    layer_uniq = {}

    total_slots = 0
    occluded_slots = 0
    empty_slots = 0
    reused_non_empty = 0

    order = ["layer0", "ceil", "floor", "pillar_0", "pillar_1", "pillar_2"]
    k_top = 32

    for name in order:
        u_before = len(atlas) - 1
        img = layers_dict[name]
        h, w = img.shape[:2]
        assert h % TILE == 0 and w % TILE == 0, f"{name} shape {img.shape} not multiple of {TILE}"
        rows, cols = h // TILE, w // TILE
        id_map = np.zeros((rows, cols), dtype=np.uint16)
        fl_map = np.zeros((rows, cols), dtype=np.uint8)
        key_all = is_key_mask(img)
        rec = np.empty_like(img)
        cull_rows = name in ("layer0", "pillar_0", "pillar_1", "pillar_2")

        for ty in range(rows):
            y0 = ty * TILE
            for tx in range(cols):
                total_slots += 1
                x0 = tx * TILE

                # Lossless occlusion culling: 100% hidden behind solid Ceil / Floor+HUD
                if cull_rows and (ty < VIS_TY0 or ty >= VIS_TY1):
                    occluded_slots += 1
                    id_map[ty, tx] = 0
                    fl_map[ty, tx] = 0
                    rec[y0:y0 + TILE, x0:x0 + TILE] = KEY
                    continue

                t_u8 = img[y0:y0 + TILE, x0:x0 + TILE]
                t_key = key_all[y0:y0 + TILE, x0:x0 + TILE]
                n_key = int(t_key.sum())

                # Pure empty #FF00FF air tile -> ID 0 (skip!)
                if n_key == TILE * TILE:
                    empty_slots += 1
                    id_map[ty, tx] = 0
                    fl_map[ty, tx] = 0
                    rec[y0:y0 + TILE, x0:x0 + TILE] = KEY
                    continue

                is_opaque = (n_key == 0)
                t_f = t_u8.astype(np.float32)
                fg = ~t_key

                grad = tile_grad_energy(t_f, fg)
                w_thresh, e_thresh, nb_pad = weber_thresholds(grad, quality_scale)

                if is_opaque:
                    t_flips_f = [flip_tile(t_f, fc) for fc in range(4)]
                    t_flips_m = None
                    d_flips = [tile_desc_4x4(tf) for tf in t_flips_f]
                    pool = op_pool
                else:
                    t_f_masked = t_f.copy()
                    t_f_masked[t_key] = 0.0
                    t_flips_f = [flip_tile(t_f, fc) for fc in range(4)]
                    t_flips_m = [flip_mask(t_key, fc) for fc in range(4)]
                    d_flips = [tile_desc_4x4(flip_tile(t_f_masked, fc)) for fc in range(4)]
                    pool = sk_pool

                # Real-neighbor boundary references (opaque tiles only)
                has_l = tx > 0 and is_opaque and (not key_all[y0:y0 + TILE, x0 - 1].any())
                has_t = (ty > (VIS_TY0 if cull_rows else 0)) and is_opaque and (not key_all[y0 - 1, x0:x0 + TILE].any())
                if has_l:
                    l_nb = rec[y0:y0 + TILE, x0 - 1].astype(np.float32)
                    orig_ld = float(np.abs(t_f[:, 0] - img[y0:y0 + TILE, x0 - 1].astype(np.float32)).mean())
                if has_t:
                    t_nb = rec[y0 - 1, x0:x0 + TILE].astype(np.float32)
                    orig_td = float(np.abs(t_f[0, :] - img[y0 - 1, x0:x0 + TILE].astype(np.float32)).mean())

                cnt = pool["count"]
                best_err = 1e18
                best_tid = -1
                best_fc = 0

                if cnt > 0:
                    descs = pool["descs"][:cnt]
                    k = min(k_top, cnt)
                    for fc in range(4):
                        d_vec = d_flips[fc]
                        diff_d = descs - d_vec
                        dists = np.einsum("ij,ij->i", diff_d, diff_d)
                        cand_idx = np.argpartition(dists, k)[:k] if cnt > k else np.arange(cnt)

                        tf_cur = t_flips_f[fc]
                        if is_opaque:
                            cands = pool["tiles"][cand_idx]
                            sq = (cands - tf_cur) ** 2
                            wmse = np.einsum("kijc,ij->k", sq, WEIGHT_M) / WEIGHT_SUM
                            wrmse = np.sqrt(wmse)
                            for jj in np.argsort(wrmse):
                                e_val = float(wrmse[jj])
                                if e_val > w_thresh or e_val >= best_err:
                                    break
                                # Orient candidate back into incoming tile frame (all 4 flips are self-inverse)
                                cand_oriented = flip_tile(cands[jj], fc)
                                if not edge_guard_ok(t_f, cand_oriented, np.ones((TILE, TILE), dtype=bool), e_thresh):
                                    continue
                                if has_l and float(np.abs(cand_oriented[:, 0] - l_nb).mean()) > orig_ld + nb_pad:
                                    continue
                                if has_t and float(np.abs(cand_oriented[0, :] - t_nb).mean()) > orig_td + nb_pad:
                                    continue
                                best_err = e_val
                                best_tid = int(pool["ids"][cand_idx[jj]])
                                best_fc = fc
                                break
                        else:
                            tm = t_flips_m[fc]
                            cmasks = pool["masks"][cand_idx]
                            mask_diff = np.abs(cmasks.astype(np.int16) - tm.astype(np.int16)).sum(axis=(1, 2))
                            valid = np.where(mask_diff <= 4)[0]
                            if valid.size == 0:
                                continue
                            cands = pool["tiles"][cand_idx[valid]]
                            cm_v = cmasks[valid]
                            fg_both = (~tm) & (~cm_v)
                            for jj in range(valid.size):
                                fgb = fg_both[jj]
                                wsum = float(WEIGHT_M[fgb].sum()) * 3.0
                                if wsum < 1.0:
                                    continue
                                sq = (cands[jj] - tf_cur) ** 2
                                wmse = float((sq * WEIGHT_M[:, :, None])[fgb].sum()) / wsum
                                e_val = float(np.sqrt(wmse))
                                if e_val <= w_thresh and e_val < best_err:
                                    if edge_guard_ok(tf_cur, cands[jj], fgb, e_thresh):
                                        best_err = e_val
                                        best_tid = int(pool["ids"][cand_idx[valid[jj]]])
                                        best_fc = fc

                if best_tid >= 0:
                    id_map[ty, tx] = best_tid
                    fl_map[ty, tx] = best_fc
                    rec[y0:y0 + TILE, x0:x0 + TILE] = flip_tile(atlas[best_tid], best_fc)
                    reused_non_empty += 1
                else:
                    tid = len(atlas)
                    atlas.append(t_u8.copy())
                    pool_add(pool, t_f, d_flips[0], t_key, tid)
                    id_map[ty, tx] = tid
                    fl_map[ty, tx] = 0
                    rec[y0:y0 + TILE, x0:x0 + TILE] = t_u8

        tile_id_maps[name] = id_map
        flip_maps[name] = fl_map
        recon[name] = rec
        layer_uniq[name] = (len(atlas) - 1) - u_before
        print(f"  dedup {name:9s}: {rows:2d}x{cols:3d} ({rows*cols:4d} slots) | +{layer_uniq[name]:4d} uniq (total={len(atlas)-1}) ({time.time()-t0:.1f}s)")

    unique_non_empty = len(atlas) - 1
    non_empty_slots = total_slots - occluded_slots - empty_slots
    total_skipped = occluded_slots + empty_slots
    reuse_overall = (total_skipped + reused_non_empty) / total_slots * 100.0
    dedup_non_empty = reused_non_empty / non_empty_slots * 100.0 if non_empty_slots else 0.0

    # Quality metrics strictly over visible non-occluded, non-colorkey pixels
    se_sum = 0.0
    px_cnt = 0
    border_diffs = []
    interior_diffs = []
    layer_psnr = {}
    for name in order:
        orig = layers_dict[name]
        rec = recon[name]
        vis_mask = np.ones(orig.shape[:2], dtype=bool)
        if name in ("layer0", "pillar_0", "pillar_1", "pillar_2"):
            vis_mask[:VIS_TY0 * TILE, :] = False
            vis_mask[VIS_TY1 * TILE:, :] = False
        ok = vis_mask & (~is_key_mask(orig)) & (~is_key_mask(rec))
        diff = rec.astype(np.float32) - orig.astype(np.float32)
        if ok.any():
            mse_l = float((diff[ok] ** 2).mean())
            layer_psnr[name] = 10.0 * np.log10(255.0 ** 2 / max(1e-9, mse_l))
            se_sum += float((diff[ok] ** 2).sum())
            px_cnt += int(ok.sum()) * 3

        r_f = rec.astype(np.float32)
        rk = (~vis_mask) | is_key_mask(rec)
        # Vertical edges
        h_valid = (~rk[:, 1:]) & (~rk[:, :-1])
        h_d = np.abs(r_f[:, 1:, :] - r_f[:, :-1, :]).mean(axis=2)
        xs = np.arange(rec.shape[1] - 1)
        is_tb = (xs % TILE) == (TILE - 1)
        bm = h_valid & is_tb[None, :]
        im = h_valid & (~is_tb[None, :])
        if bm.any():
            border_diffs.append(float(h_d[bm].mean()))
        if im.any():
            interior_diffs.append(float(h_d[im].mean()))
        # Horizontal edges
        v_valid = (~rk[1:, :]) & (~rk[:-1, :])
        v_d = np.abs(r_f[1:, :, :] - r_f[:-1, :, :]).mean(axis=2)
        ys = np.arange(rec.shape[0] - 1)
        is_tb_y = (ys % TILE) == (TILE - 1)
        bm_y = v_valid & is_tb_y[:, None]
        im_y = v_valid & (~is_tb_y[:, None])
        if bm_y.any():
            border_diffs.append(float(v_d[bm_y].mean()))
        if im_y.any():
            interior_diffs.append(float(v_d[im_y].mean()))

    global_mse = se_sum / max(1, px_cnt)
    global_psnr = 10.0 * np.log10(255.0 ** 2 / max(1e-9, global_mse))
    mean_b = float(np.mean(border_diffs)) if border_diffs else 0.0
    mean_i = float(np.mean(interior_diffs)) if interior_diffs else 1.0
    border_ratio = mean_b / max(1e-6, mean_i)

    stats = {
        "quality_scale": quality_scale,
        "total_slots": total_slots,
        "occluded_slots": occluded_slots,
        "empty_slots": empty_slots,
        "non_empty_slots": non_empty_slots,
        "unique_tiles": unique_non_empty,
        "layer_uniq": layer_uniq,
        "op_unique": op_pool["count"],
        "sk_unique": sk_pool["count"],
        "reuse_overall_pct": reuse_overall,
        "dedup_non_empty_pct": dedup_non_empty,
        "psnr_db": global_psnr,
        "layer_psnr": layer_psnr,
        "border_delta": mean_b,
        "interior_delta": mean_i,
        "border_ratio": border_ratio,
        "atlas_bytes": unique_non_empty * TILE * TILE * 3,
        "maps_bytes": total_slots * 2,
    }
    return atlas, tile_id_maps, flip_maps, recon, stats


def dilate_bool(mask, iters=2):
    d = mask.copy()
    for _ in range(iters):
        n = d.copy()
        n[1:, :] |= d[:-1, :]
        n[:-1, :] |= d[1:, :]
        n[:, 1:] |= d[:, :-1]
        n[:, :-1] |= d[:, 1:]
        d = n
    return d


def box_blur_2d(arr, passes=2):
    out = arr.astype(np.float32).copy()
    for _ in range(passes):
        p = np.pad(out, 1, mode="edge")
        out = (
            p[:-2, :-2] + p[:-2, 1:-1] + p[:-2, 2:]
            + p[1:-1, :-2] + p[1:-1, 1:-1] + p[1:-1, 2:]
            + p[2:, :-2] + p[2:, 1:-1] + p[2:, 2:]
        ) / 9.0
    return out


def assign_cluster_phases(entries):
    """
    Group adjacent animated tiles of the same (layer, cat) into connected components
    and greedily balance cluster assignments across stagger phases 0, 1, 2 so
    ~1/3 of all animated tiles update per frame with ZERO mid-object tearing!
    """
    by_coord = {}
    for idx, e in enumerate(entries):
        by_coord[(e["layer"], e["cat"], e["ty"], e["tx"])] = idx

    visited = set()
    clusters = []
    for idx, e in enumerate(entries):
        if idx in visited:
            continue
        q = deque([idx])
        visited.add(idx)
        comp = []
        while q:
            cur = q.popleft()
            comp.append(cur)
            ce = entries[cur]
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if dy == 0 and dx == 0:
                        continue
                    key = (ce["layer"], ce["cat"], ce["ty"] + dy, ce["tx"] + dx)
                    ni = by_coord.get(key)
                    if ni is not None and ni not in visited:
                        visited.add(ni)
                        q.append(ni)
        clusters.append(comp)

    # Greedy bin packing (largest clusters first) balances phases 0, 1, 2 accurately
    clusters.sort(key=lambda c: -len(c))
    phase_loads = [0, 0, 0]
    for cid, comp in enumerate(clusters):
        ph = int(np.argmin(phase_loads))
        phase_loads[ph] += len(comp)
        for idx in comp:
            entries[idx]["cluster_id"] = cid
            entries[idx]["stagger_phase"] = ph
    return len(clusters), phase_loads


def build_animations(recon):
    """
    Silky-smooth multi-step animations strictly within visible rows:
      1. Layer 1 Warm Bio-Pods & Pillar Eyes: 8 stored sinusoidal frames -> 14-step ping-pong (1.68s)
      2. Layer 0 Distant Reactors / Pilot Lights: 8 stored sinusoidal frames -> 14-step ping-pong (2.24s)
      3. Layer 0 Volumetric Cyan Light-Shafts: 12 cyclic feathered drift frames (1.44s, <= 90 tiles)
      4. Layer 1 Hanging Cable Arcs: 8 cinematic electric arc + falling spark frames (~2.2s burst cycle)
    Cluster-aligned 3-phase staggering: entire objects update on the exact same frame (~1/3 per frame).
    """
    entries = []
    used_coords = set()
    counts = {
        "l1_biopod": 0, "l0_reactor": 0, "l0_cyan_mist": 0, "l1_spark": 0,
        "l0_turbine": 0, "l1_slime": 0, "l0_steam": 0,
    }
    cos_t8 = [0.5 - 0.5 * np.cos(np.pi * f / 7.0) for f in range(8)]

    def make_smooth_warm_frames(patch, pm, is_layer1):
        fg = ~pm
        base_f = patch.astype(np.float32)
        r, g, b = base_f[:, :, 0], base_f[:, :, 1], base_f[:, :, 2]
        if is_layer1:
            w_core = (
                np.clip((r - 115.0) / 45.0, 0.0, 1.0)
                * np.clip((r - b - 32.0) / 30.0, 0.0, 1.0)
                * np.clip((r - g - 4.0) / 18.0, 0.0, 1.0)
            )
        else:
            w_core = (
                np.clip((r - 88.0) / 42.0, 0.0, 1.0)
                * np.clip((r - b - 12.0) / 26.0, 0.0, 1.0)
                * np.clip((r - g - 2.0) / 16.0, 0.0, 1.0)
            )
        w_core = w_core * fg.astype(np.float32)
        blurred = box_blur_2d(w_core, passes=2) * fg.astype(np.float32)
        w_halo = np.clip(blurred * 0.65, 0.0, 1.0) * (1.0 - w_core)
        hi_mask = np.clip((w_core - 0.6) / 0.4, 0.0, 1.0)

        frames = []
        for t in cos_t8:
            gain = 0.74 + 0.58 * t  # smooth 0.74 -> 1.32
            fr = base_f.copy()
            # Continuous weighted core breathing
            mult = 1.0 + (gain - 1.0) * w_core[:, :, None]
            fr = fr * mult
            # Subtle warm luminescence lift on brightest center (w_core > 0.6)
            fr[:, :, 0] += 24.0 * t * hi_mask
            fr[:, :, 1] += 16.0 * t * hi_mask
            fr[:, :, 2] += 4.0 * t * hi_mask
            # Soft radial halo warm bleed onto surrounding dark foreground pixels
            hb = (t - 0.35) * w_halo
            fr[:, :, 0] += 34.0 * hb
            fr[:, :, 1] += 18.0 * hb
            fr[:, :, 2] += 5.0 * hb
            u = np.clip(fr, 0, 255).astype(np.uint8)
            frames.append(enforce_colorkey(u, pm) if is_layer1 else u)
        return frames

    # --- 1) Layer 1 Warm Bio-Pods & visible Pillar Reactor Eyes (8 frames -> 14-step ping-pong) ---
    l1_layers = ["ceil", "floor", "pillar_0", "pillar_1", "pillar_2"]
    for name in l1_layers:
        img = recon[name]
        h, w = img.shape[:2]
        rows, cols = h // TILE, w // TILE
        key_all = is_key_mask(img)
        ty_start = VIS_TY0 if name.startswith("pillar_") else 0
        ty_end = VIS_TY1 if name.startswith("pillar_") else rows
        for ty in range(ty_start, ty_end):
            for tx in range(cols):
                y0, x0 = ty * TILE, tx * TILE
                patch = img[y0:y0 + TILE, x0:x0 + TILE]
                pm = key_all[y0:y0 + TILE, x0:x0 + TILE]
                if pm.all():
                    continue
                fg = ~pm
                r = patch[:, :, 0].astype(np.int16)
                g = patch[:, :, 1].astype(np.int16)
                b = patch[:, :, 2].astype(np.int16)
                warm = fg & (r > 130) & ((r - b) > 42) & (r > g + 8)
                if int(warm.sum()) >= 10:
                    frames = make_smooth_warm_frames(patch, pm, is_layer1=True)
                    phase_off = ((tx // 3) + (ty // 3) * 3 + (0 if name == "ceil" else 5)) % 14
                    entries.append({
                        "layer": name, "ty": ty, "tx": tx, "cat": "l1_biopod",
                        "frames": frames, "phase_off": phase_off, "cadence": 6, "mode": "pingpong",
                    })
                    used_coords.add((name, ty, tx))
                    counts["l1_biopod"] += 1

    # --- 2) Layer 0 Distant Reactor / Amber Pilot Lights (8 frames -> 14-step ping-pong) ---
    l0 = recon["layer0"]
    h0, w0 = l0.shape[:2]
    cols0 = w0 // TILE
    rows0 = h0 // TILE
    no_key_tile = np.zeros((TILE, TILE), dtype=bool)
    for ty in range(VIS_TY0, VIS_TY1):
        for tx in range(cols0):
            y0, x0 = ty * TILE, tx * TILE
            patch = l0[y0:y0 + TILE, x0:x0 + TILE]
            r = patch[:, :, 0].astype(np.int16)
            g = patch[:, :, 1].astype(np.int16)
            b = patch[:, :, 2].astype(np.int16)
            warm = (r > 95) & ((r - b) > 15) & (r > g + 4)
            if int(warm.sum()) >= 6:
                frames = make_smooth_warm_frames(patch, no_key_tile, is_layer1=False)
                phase_off = ((tx // 4) + (ty // 4) * 5) % 14
                entries.append({
                    "layer": "layer0", "ty": ty, "tx": tx, "cat": "l0_reactor",
                    "frames": frames, "phase_off": phase_off, "cadence": 8, "mode": "pingpong",
                })
                used_coords.add(("layer0", ty, tx))
                counts["l0_reactor"] += 1

    # --- 3) Layer 0 Volumetric Cyan Light-Shafts (12 cyclic feathered drift frames, <= 90 tiles) ---
    l0_f = l0.astype(np.float32)
    r0, g0, b0 = l0_f[:, :, 0], l0_f[:, :, 1], l0_f[:, :, 2]
    lum0 = 0.299 * r0 + 0.587 * g0 + 0.114 * b0
    wt_full = (
        np.clip((b0 - r0 - 8.0) / 18.0, 0.0, 1.0)
        * np.clip((lum0 - 72.0) / 28.0, 0.0, 1.0)
        * np.clip((220.0 - lum0) / 25.0, 0.0, 1.0)
    )
    # Zero out occluded rows
    wt_full[:VIS_TY0 * TILE, :] = 0.0
    wt_full[VIS_TY1 * TILE:, :] = 0.0

    # Find qualifying tiles (mean wt_full >= 0.14) and keep connected components >= 4 tiles
    qual = np.zeros((rows0, cols0), dtype=bool)
    tile_scores = {}
    for ty in range(VIS_TY0, VIS_TY1):
        for tx in range(cols0):
            if ("layer0", ty, tx) in used_coords:
                continue
            y0, x0 = ty * TILE, tx * TILE
            wsub = wt_full[y0:y0 + TILE, x0:x0 + TILE]
            wm = float(wsub.mean())
            if wm >= 0.14:
                qual[ty, tx] = True
                tile_scores[(ty, tx)] = float(wsub.sum())

    # Connected components (4-connected) >= 4 tiles, then pick brightest tiles up to max_cyan=90
    seen_q = set()
    cyan_pool = []
    for (ty, tx) in list(tile_scores.keys()):
        if (ty, tx) in seen_q:
            continue
        q = deque([(ty, tx)])
        seen_q.add((ty, tx))
        comp = []
        while q:
            cy, cx = q.popleft()
            comp.append((cy, cx))
            for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                ny, nx = cy + dy, cx + dx
                if (ny, nx) in tile_scores and (ny, nx) not in seen_q:
                    seen_q.add((ny, nx))
                    q.append((ny, nx))
        if len(comp) >= 4:
            comp_score = sum(tile_scores[c] for c in comp)
            cyan_pool.append((comp_score, comp))

    # Sort clusters by total intensity and select coherent sub-clusters up to max_cyan = 90
    cyan_pool.sort(key=lambda x: -x[0])
    max_cyan = 90
    selected_cyan = []
    for _, comp in cyan_pool:
        if len(selected_cyan) >= max_cyan:
            break
        remaining = max_cyan - len(selected_cyan)
        if len(comp) <= remaining:
            selected_cyan.extend(comp)
        else:
            # Grow a compact contiguous seed from the brightest tile in this cluster
            seed = max(comp, key=lambda c: tile_scores[c])
            comp_set = set(comp)
            grown = [seed]
            gset = {seed}
            frontier = deque([seed])
            while frontier and len(grown) < remaining:
                cy, cx = frontier.popleft()
                nbs = [(cy + dy, cx + dx) for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)) if (cy + dy, cx + dx) in comp_set and (cy + dy, cx + dx) not in gset]
                nbs.sort(key=lambda c: -tile_scores[c])
                for nb in nbs:
                    if len(grown) >= remaining:
                        break
                    gset.add(nb)
                    grown.append(nb)
                    frontier.append(nb)
            selected_cyan.extend(grown)

    # Full-image spatial feathering so wave amplitude smoothly tapers to 0.0 at every cluster edge!
    sel_mask_px = np.zeros((h0, w0), dtype=np.uint8)
    for ty, tx in selected_cyan:
        sel_mask_px[ty * TILE:(ty + 1) * TILE, tx * TILE:(tx + 1) * TILE] = 255
    feather_u8 = np.array(Image.fromarray(sel_mask_px, "L").filter(ImageFilter.GaussianBlur(radius=9.0)), dtype=np.float32) / 255.0
    # Erode outer edge gently so border of selected tile approaches 0 instead of 0.5!
    feather = np.clip((feather_u8 - 0.35) / 0.65, 0.0, 1.0)
    wt_feathered = wt_full * feather

    yy, xx = np.mgrid[0:TILE, 0:TILE].astype(np.float32)
    for ty, tx in selected_cyan:
        y0, x0 = ty * TILE, tx * TILE
        base_f = l0_f[y0:y0 + TILE, x0:x0 + TILE]
        wt_tile = wt_feathered[y0:y0 + TILE, x0:x0 + TILE]
        wx = float(x0) + xx
        wy = float(y0) + yy
        frames = []
        for f in range(12):
            phase = 2.0 * np.pi * ((wx + wy * 0.72) / 180.0 - f / 12.0)
            wave = 16.0 * np.sin(phase) * wt_tile
            fr = base_f.copy()
            fr[:, :, 0] += wave * 0.55
            fr[:, :, 1] += wave * 0.95
            fr[:, :, 2] += wave * 1.15
            frames.append(np.clip(fr, 0, 255).astype(np.uint8))
        entries.append({
            "layer": "layer0", "ty": ty, "tx": tx, "cat": "l0_cyan_mist",
            "frames": frames, "phase_off": 0, "cadence": 6, "mode": "loop12",
        })
        used_coords.add(("layer0", ty, tx))
        counts["l0_cyan_mist"] += 1

    # --- 4) Layer 1 Hanging Cable / Pipe Micro-Sparks (8 cinematic electric arc frames!) ---
    ceil = recon["ceil"]
    ch, cw = ceil.shape[:2]
    c_rows, c_cols = ch // TILE, cw // TILE
    c_key = is_key_mask(ceil)
    tip_cands = []
    for ty in range(3, c_rows - 1):
        for tx in range(c_cols):
            if ("ceil", ty, tx) in used_coords:
                continue
            y0, x0 = ty * TILE, tx * TILE
            pm = c_key[y0:y0 + TILE, x0:x0 + TILE]
            n_key = int(pm.sum())
            fg_cnt = TILE * TILE - n_key
            if not (25 <= fg_cnt <= 155):
                continue
            top_fg = int((~pm[:4, :]).sum())
            bot_key = int(pm[12:, :].sum())
            if top_fg < 8 or bot_key < 46:
                continue
            if int(c_key[y0 + TILE:y0 + TILE + 6, x0:x0 + TILE].sum()) < 80:
                continue
            patch = ceil[y0:y0 + TILE, x0:x0 + TILE]
            fg_coords = np.argwhere(~pm)
            max_y = int(fg_coords[:, 0].max())
            # Prefer tips with at least 4px open air below inside the 16x16 tile for crisp arc/falling spark!
            if max_y > 12:
                continue
            tip_xs = fg_coords[fg_coords[:, 0] == max_y, 1]
            tip_x = int(np.median(tip_xs))
            width_at_tip = len(tip_xs)
            if width_at_tip > 8:
                continue
            contrast = float(patch[~pm].std())
            score = contrast + (8 - width_at_tip) * 4.0 + max_y * 1.2
            tip_cands.append((score, ty, tx, max_y, tip_x))

    tip_cands.sort(key=lambda x: -x[0])
    chosen_tips = []
    for item in tip_cands:
        _, ty, tx, max_y, tip_x = item
        if all(abs(tx - c[1]) * TILE >= 140 and (1920 - abs(tx - c[1]) * TILE) >= 140 for c in chosen_tips):
            chosen_tips.append((ty, tx, max_y, tip_x))
        if len(chosen_tips) >= 10:
            break

    yy_s, xx_s = np.mgrid[0:TILE, 0:TILE].astype(np.float32)

    def put_px(arr, y, x, rgb):
        if 0 <= y < TILE and 0 <= x < TILE:
            arr[y, x] = np.array(rgb, dtype=np.uint8)

    def add_fg_glow(base_f, fg, cy, cx, radius2, color_rgb):
        d2 = (yy_s - cy) ** 2 + (xx_s - cx) ** 2
        m = fg & (d2 <= radius2)
        out = base_f.copy()
        if m.any():
            gw = np.exp(-d2[m] / max(1.0, radius2 * 0.45))
            out[m, 0] += color_rgb[0] * gw
            out[m, 1] += color_rgb[1] * gw
            out[m, 2] += color_rgb[2] * gw
        return np.clip(out, 0, 255).astype(np.uint8)

    for k_idx, (ty, tx, max_y, tip_x) in enumerate(chosen_tips):
        y0, x0 = ty * TILE, tx * TILE
        patch = ceil[y0:y0 + TILE, x0:x0 + TILE]
        pm = c_key[y0:y0 + TILE, x0:x0 + TILE]
        fg = ~pm
        base_f = patch.astype(np.float32)
        dx_dir = 1 if (k_idx % 2 == 0) else -1

        def finalize(arr_u8, air_mask):
            out = arr_u8.copy()
            # Keep original #FF00FF where neither foreground nor explicit spark arc pixel!
            final_fg = fg | air_mask
            acc = final_fg & is_key_mask(out)
            if acc.any():
                out[acc, 1] = 4
            out[~final_fg] = KEY
            return out

        def draw_sparks(arr_u8, pts):
            am = np.zeros((TILE, TILE), dtype=bool)
            out = arr_u8.copy()
            for py, px, col in pts:
                if 0 <= py < TILE and 0 <= px < TILE:
                    out[py, px] = np.array(col, dtype=np.uint8)
                    am[py, px] = True
            return finalize(out, am)

        # f0: resting base
        f0 = patch.copy()
        # f1: faint blue-cyan charge buildup on cable tip (fg pixels only)
        f1 = finalize(add_fg_glow(base_f, fg, max_y, tip_x, 9.0, (45.0, 125.0, 185.0)), np.zeros((TILE, TILE), dtype=bool))
        # f2: bright white-cyan electric flash at tip + 2px downward arc spark
        b2 = add_fg_glow(base_f, fg, max_y, tip_x, 12.0, (110.0, 200.0, 245.0))
        f2 = draw_sparks(b2, [
            (max_y, tip_x, (240, 252, 255)),
            (max_y + 1, tip_x, (185, 240, 255)),
            (max_y + 2, tip_x + dx_dir, (90, 210, 255)),
        ])
        # f3: peak forked micro-arc (2-4px below tip + soft blue glow on metal)
        b3 = add_fg_glow(base_f, fg, max_y, tip_x, 16.0, (130.0, 215.0, 255.0))
        f3 = draw_sparks(b3, [
            (max_y, tip_x, (255, 255, 255)),
            (max_y + 1, tip_x, (220, 248, 255)),
            (max_y + 2, tip_x - dx_dir, (140, 225, 255)),
            (max_y + 2, tip_x + dx_dir, (195, 242, 255)),
            (max_y + 3, tip_x + dx_dir, (110, 195, 255)),
            (max_y + 4, tip_x, (255, 225, 160)),
        ])
        # f4: secondary crackle + 2 tiny falling amber-white spark dots (3-5px below tip)
        b4 = add_fg_glow(base_f, fg, max_y, tip_x, 10.0, (165.0, 145.0, 85.0))
        f4 = draw_sparks(b4, [
            (max_y, tip_x, (255, 238, 185)),
            (max_y + 1, tip_x - dx_dir, (210, 235, 255)),
            (max_y + 3, tip_x - dx_dir, (255, 235, 165)),
            (max_y + 4, tip_x + dx_dir * 2, (255, 195, 95)),
            (max_y + 5, tip_x + dx_dir, (245, 160, 65)),
        ])
        # f5: warm bright amber tip glow + falling ember dot (5-7px below tip, clamped inside tile)
        b5 = add_fg_glow(base_f, fg, max_y, tip_x, 9.0, (165.0, 95.0, 28.0))
        f5 = draw_sparks(b5, [
            (max_y, tip_x, (255, 200, 95)),
            (min(TILE - 1, max_y + 5), tip_x - dx_dir, (255, 165, 65)),
            (min(TILE - 1, max_y + 6), tip_x + dx_dir * 2, (220, 115, 35)),
        ])
        # f6: fading orange ember glow on tip
        f6 = draw_sparks(add_fg_glow(base_f, fg, max_y, tip_x, 7.0, (115.0, 58.0, 14.0)), [
            (min(TILE - 1, max_y + 6), tip_x + dx_dir * 2, (160, 72, 20)),
        ])
        # f7: dim warm residual glow before returning to f0
        f7 = finalize(add_fg_glow(base_f, fg, max_y, tip_x, 6.0, (58.0, 28.0, 8.0)), np.zeros((TILE, TILE), dtype=bool))

        entries.append({
            "layer": "ceil", "ty": ty, "tx": tx, "cat": "l1_spark",
            "frames": [f0, f1, f2, f3, f4, f5, f6, f7],
            "phase_off": (k_idx * 27) % 110,
            "cadence": 3, "mode": "spark8", "tip": (max_y, tip_x),
        })
        used_coords.add(("ceil", ty, tx))
        counts["l1_spark"] += 1

    # --- 5) Layer 0 Slowly Rotating / Shimmering Turbine Vents (12 cyclic frames) ---
    turb_cands = []
    l0_gray = 0.299 * l0_f[:, :, 0] + 0.587 * l0_f[:, :, 1] + 0.114 * l0_f[:, :, 2]
    for ty in range(VIS_TY0 + 1, VIS_TY1 - 4, 2):
        for tx in range(1, cols0 - 4, 2):
            # Must not overlap any already-used L0 anim tiles in 3x3 block
            if any(("layer0", ty + dy, tx + dx) in used_coords for dy in range(3) for dx in range(3)):
                continue
            patch = l0_gray[ty * TILE:(ty + 3) * TILE, tx * TILE:(tx + 3) * TILE]
            turb_cands.append((float(patch.std()), ty, tx))
    turb_cands.sort(key=lambda x: -x[0])
    chosen_turbs = []
    for _, ty, tx in turb_cands:
        if all(abs(tx - c[1]) * TILE >= 280 and (2560 - abs(tx - c[1]) * TILE) >= 280 for c in chosen_turbs):
            chosen_turbs.append((ty, tx))
        if len(chosen_turbs) >= 5:
            break

    by48, bx48 = np.mgrid[0:48, 0:48].astype(np.float32)
    rx48 = bx48 - 23.5
    ry48 = by48 - 23.5
    rad48 = np.sqrt(rx48 ** 2 + ry48 ** 2)
    ang48 = np.arctan2(ry48, rx48)
    # Smooth radial ring mask (tapers cleanly to 0.0 at center & outer edge -> ZERO block seams!)
    ring_w = np.clip((rad48 - 3.5) / 5.0, 0.0, 1.0) * np.clip((23.0 - rad48) / 5.5, 0.0, 1.0)

    for k_idx, (ty, tx) in enumerate(chosen_turbs):
        base48 = l0_f[ty * TILE:(ty + 3) * TILE, tx * TILE:(tx + 3) * TILE]
        # Subtle 6-blade rotating highlight modulated into metallic blue-amber turbine tone
        frames48 = []
        for f in range(12):
            spin = 2.0 * np.pi * f / 12.0
            blade = np.sin(6.0 * ang48 - spin)
            # Soft metallic sheen wave (±18 on bright steel ridges, gentle ±9 on dark gaps)
            lum_loc = (0.299 * base48[:, :, 0] + 0.587 * base48[:, :, 1] + 0.114 * base48[:, :, 2]) / 255.0
            amp = (12.0 + 16.0 * lum_loc) * ring_w
            w = blade * amp
            fr = base48.copy()
            fr[:, :, 0] += w * 0.72
            fr[:, :, 1] += w * 0.92
            fr[:, :, 2] += w * 1.15
            frames48.append(np.clip(fr, 0, 255).astype(np.uint8))
        for dy in range(3):
            for dx in range(3):
                t_frames = [fr[dy * TILE:(dy + 1) * TILE, dx * TILE:(dx + 1) * TILE].copy() for fr in frames48]
                entries.append({
                    "layer": "layer0", "ty": ty + dy, "tx": tx + dx, "cat": "l0_turbine",
                    "frames": t_frames, "phase_off": (k_idx * 4) % 12,
                    "cadence": 5, "mode": "loop12",
                })
                used_coords.add(("layer0", ty + dy, tx + dx))
                counts["l0_turbine"] += 1

    # --- 6) Layer 1 Ceiling Dripping Bio-Slime (8 smooth dripping frames) ---
    slime_cands = []
    for ty in range(6, c_rows - 1):
        for tx in range(c_cols):
            if ("ceil", ty, tx) in used_coords:
                continue
            y0, x0 = ty * TILE, tx * TILE
            pm = c_key[y0:y0 + TILE, x0:x0 + TILE]
            fg_cnt = TILE * TILE - int(pm.sum())
            if not (35 <= fg_cnt <= 165):
                continue
            if int((~pm[:4, :]).sum()) < 10 or int(pm[10:, :].sum()) < 64:
                continue
            patch = ceil[y0:y0 + TILE, x0:x0 + TILE]
            r = patch[:, :, 0].astype(np.int16)
            b = patch[:, :, 2].astype(np.int16)
            # Prefer warm brownish/organic rib tips
            org_cnt = int(((~pm) & (r > b + 10) & (r > 50)).sum())
            if org_cnt < 18:
                continue
            fg_coords = np.argwhere(~pm)
            max_y = int(fg_coords[:, 0].max())
            if max_y > 9:
                continue
            tip_xs = fg_coords[fg_coords[:, 0] == max_y, 1]
            tip_x = int(np.median(tip_xs))
            slime_cands.append((org_cnt + (9 - max_y) * 5, ty, tx, max_y, tip_x))

    slime_cands.sort(key=lambda x: -x[0])
    chosen_slime = []
    for item in slime_cands:
        _, ty, tx, max_y, tip_x = item
        if all(abs(tx - c[1]) * TILE >= 150 and (1920 - abs(tx - c[1]) * TILE) >= 150 for c in chosen_slime):
            chosen_slime.append((ty, tx, max_y, tip_x))
        if len(chosen_slime) >= 9:
            break

    for k_idx, (ty, tx, max_y, tip_x) in enumerate(chosen_slime):
        y0, x0 = ty * TILE, tx * TILE
        patch = ceil[y0:y0 + TILE, x0:x0 + TILE]
        pm = c_key[y0:y0 + TILE, x0:x0 + TILE]
        fg = ~pm
        base_f = patch.astype(np.float32)

        def make_drip_frame(pts, tip_sheen=0.0):
            out = base_f.copy()
            if tip_sheen > 0.0:
                d2 = (yy_s - max_y) ** 2 + (xx_s - tip_x) ** 2
                m = fg & (d2 <= 6.0)
                if m.any():
                    gw = np.exp(-d2[m] / 3.0) * tip_sheen
                    out[m, 0] += 55.0 * gw
                    out[m, 1] += 78.0 * gw
                    out[m, 2] += 28.0 * gw
            u8 = np.clip(out, 0, 255).astype(np.uint8)
            am = np.zeros((TILE, TILE), dtype=bool)
            for py, px, col in pts:
                if 0 <= py < TILE and 0 <= px < TILE:
                    u8[py, px] = np.array(col, dtype=np.uint8)
                    am[py, px] = True
            final_fg = fg | am
            acc = final_fg & is_key_mask(u8)
            if acc.any():
                u8[acc, 1] = 4
            u8[~final_fg] = KEY
            return u8

        # Glossy wet amber-olive bio-slime drop descending smoothly from rib tip
        col_dark = (108, 128, 52)
        col_mid = (158, 186, 78)
        col_hi = (224, 245, 148)
        s_frames = [
            patch.copy(),
            make_drip_frame([(max_y + 1, tip_x, col_mid)], 0.35),
            make_drip_frame([(max_y + 1, tip_x, col_dark), (max_y + 2, tip_x, col_hi)], 0.55),
            make_drip_frame([(max_y + 1, tip_x, col_dark), (max_y + 3, tip_x, col_mid), (max_y + 4, tip_x, col_hi)], 0.65),
            make_drip_frame([(max_y + 4, tip_x, col_mid), (max_y + 5, tip_x, col_hi)], 0.35),
            make_drip_frame([(max_y + 6, tip_x, col_mid), (max_y + 7, tip_x, col_hi)], 0.20),
            make_drip_frame([(min(TILE - 1, max_y + 8), tip_x, col_dark), (min(TILE - 1, max_y + 9), tip_x, col_mid)], 0.10),
            make_drip_frame([], 0.18),
        ]
        entries.append({
            "layer": "ceil", "ty": ty, "tx": tx, "cat": "l1_slime",
            "frames": s_frames, "phase_off": (k_idx * 19) % 110,
            "cadence": 5, "mode": "spark8", "tip": (max_y, tip_x),
        })
        used_coords.add(("ceil", ty, tx))
        counts["l1_slime"] += 1

    # --- 7) Layer 0 Rising Soft Steam Plumes (12 cyclic full-RGB feathered frames) ---
    steam_cols = [14, 42, 74, 108, 136]  # evenly spaced across 160 L0 cols
    sy48, sx48 = np.mgrid[0:48, 0:32].astype(np.float32)
    # Soft teardrop/plume envelope tapering smoothly to 0.0 on all 4 edges!
    env_x = np.sin(np.pi * (sx48 + 0.5) / 32.0) ** 1.6
    env_y = np.sin(np.pi * (sy48 + 0.5) / 48.0) ** 1.3
    steam_env = env_x * env_y

    for k_idx, tx in enumerate(steam_cols):
        ty = VIS_TY1 - 5  # lower corridor, rising cleanly behind floor grates!
        if any(("layer0", ty + dy, tx + dx) in used_coords for dy in range(3) for dx in range(2)):
            ty = VIS_TY1 - 8
        if any(("layer0", ty + dy, tx + dx) in used_coords for dy in range(3) for dx in range(2)):
            continue
        base_st = l0_f[ty * TILE:(ty + 3) * TILE, tx * TILE:(tx + 2) * TILE]
        st_frames = []
        for f in range(12):
            ph = 2.0 * np.pi * f / 12.0
            # Two overlapping upward-drifting wispy sine puffs
            w1 = 0.5 + 0.5 * np.sin((sy48 / 12.0) + ph + 0.25 * np.sin(sx48 / 5.0 - ph))
            w2 = 0.5 + 0.5 * np.cos((sy48 / 8.5) + ph * 1.0 - 0.35 * np.sin(sx48 / 6.0))
            puff = (0.62 * w1 + 0.38 * w2) * steam_env
            alpha = np.clip(puff * 0.26, 0.0, 0.28)[:, :, None]
            mist_col = np.array([150.0, 185.0, 200.0], dtype=np.float32)
            fr = base_st * (1.0 - alpha) + mist_col * alpha
            st_frames.append(np.clip(fr, 0, 255).astype(np.uint8))
        for dy in range(3):
            for dx in range(2):
                t_frames = [fr[dy * TILE:(dy + 1) * TILE, dx * TILE:(dx + 1) * TILE].copy() for fr in st_frames]
                entries.append({
                    "layer": "layer0", "ty": ty + dy, "tx": tx + dx, "cat": "l0_steam",
                    "frames": t_frames, "phase_off": (k_idx * 3) % 12,
                    "cadence": 5, "mode": "loop12",
                })
                used_coords.add(("layer0", ty + dy, tx + dx))
                counts["l0_steam"] += 1

    # Cluster-aligned 3-phase staggering: entire objects update on the exact same frame!
    for idx, e in enumerate(entries):
        e["slot_idx"] = idx
    n_clusters, phase_loads = assign_cluster_phases(entries)

    total_anim_slots = len(entries)
    # Exact RAM: each animated tile stores (len(frames) - 1) extra 16x16x3 delta frames
    anim_bytes = sum((len(e["frames"]) - 1) * TILE * TILE * 3 for e in entries)
    astats = {
        "counts": counts,
        "total_anim_slots": total_anim_slots,
        "n_clusters": n_clusters,
        "phase_loads": phase_loads,
        "updates_per_frame": int(max(phase_loads)) if phase_loads else 0,
        "avg_updates_per_frame": int(np.ceil(total_anim_slots / 3.0)) if total_anim_slots else 0,
        "anim_bytes": anim_bytes,
    }
    return entries, astats


PINGPONG_14 = [0, 1, 2, 3, 4, 5, 6, 7, 6, 5, 4, 3, 2, 1]


def target_anim_frame(entry, frame_idx):
    mode = entry["mode"]
    if mode == "pingpong":
        step = ((frame_idx // entry["cadence"]) + entry["phase_off"]) % len(PINGPONG_14)
        return PINGPONG_14[step]
    if mode == "loop12":
        return ((frame_idx // entry["cadence"]) + entry["phase_off"]) % 12
    # spark8: crisp 7-step burst (~0.42s) every 110 frames (~2.2s), staggered per cable
    t = (frame_idx + entry["phase_off"]) % 110
    step = t // entry["cadence"]
    if 0 <= step < 7:
        return step + 1  # f1..f7
    return 0


def blit_colorkey(dst, src, x, y):
    sh, sw = src.shape[:2]
    dh, dw = dst.shape[:2]
    dx0, dx1 = max(0, x), min(dw, x + sw)
    dy0, dy1 = max(0, y), min(dh, y + sh)
    if dx0 >= dx1 or dy0 >= dy1:
        return
    sx0, sy0 = dx0 - x, dy0 - y
    sub = src[sy0:sy0 + (dy1 - dy0), sx0:sx0 + (dx1 - dx0)]
    mask = ~is_key_mask(sub)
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
    mask = ~is_key_mask(sub)
    roi = dst[dst_y:dst_y + sh, :]
    roi[mask] = sub[mask]


def render_composite(cam_x, layers, floor_y, ship, force, hud, frame_idx=0, check_no_key_leak=False):
    frame = np.empty((SCR_H, SCR_W, 3), dtype=np.uint8)
    l0 = layers["layer0"]
    x0 = (cam_x // 2) % 2560
    if x0 + SCR_W <= 2560:
        frame[:] = l0[:, x0:x0 + SCR_W]
    else:
        p1 = l0[:, x0:]
        p2 = l0[:, :SCR_W - p1.shape[1]]
        frame[:, :p1.shape[1]] = p1
        frame[:, p1.shape[1]:] = p2

    pillar_pos = [(380, "pillar_0"), (1490, "pillar_1"), (2610, "pillar_2"), (3890, "pillar_0"), (5140, "pillar_1"), (6480, "pillar_2")]
    for wx, pname in pillar_pos:
        sx = (wx - (cam_x % 7680))
        if sx < -300:
            sx += 7680
        elif sx > 7680 - 300:
            sx -= 7680
        if -256 < sx < SCR_W:
            blit_colorkey(frame, layers[pname], sx, 0)

    x1 = cam_x % 1920
    blit_wrap_colorkey(frame, layers["ceil"], x1, 0)
    blit_wrap_colorkey(frame, layers["floor"], x1, floor_y)

    bob = int(round(18.0 * np.sin(frame_idx * 0.045)))
    blit_colorkey(frame, ship, 240, 326 + bob)
    blit_colorkey(frame, force, 376, 330 + bob)
    frame[HUD_Y:HUD_Y + 40, :] = hud

    if check_no_key_leak:
        leaks = int(is_key_mask(frame).sum())
        assert leaks == 0, f"Occlusion leak detected at cam_x={cam_x}: {leaks} #FF00FF pixels visible!"
    return frame


def make_compare_image(raw_layers, recon_layers, ship, force, hud, stats, astats, raw_bytes):
    cam_x = 1280
    fr_raw = render_composite(cam_x, raw_layers, FLOOR_Y, ship, force, hud, frame_idx=0)
    fr_rec = render_composite(cam_x, recon_layers, FLOOR_Y_PADDED, ship, force, hud, frame_idx=0, check_no_key_leak=True)

    atlas_mb = stats["atlas_bytes"] / 1048576
    maps_kb = stats["maps_bytes"] / 1024
    anim_mb = astats["anim_bytes"] / 1048576
    total_mb = (stats["atlas_bytes"] + stats["maps_bytes"] + astats["anim_bytes"]) / 1048576
    raw_mb = raw_bytes / 1048576
    saved_pct = (1.0 - total_mb / raw_mb) * 100.0
    occ_pct = stats["occluded_slots"] / stats["total_slots"] * 100.0
    emp_pct = stats["empty_slots"] / stats["total_slots"] * 100.0

    cw, ch = 1280, 820
    canvas = Image.new("RGB", (cw, ch), (12, 16, 24))
    dr = ImageDraw.Draw(canvas)

    dr.rectangle([0, 0, cw, 56], fill=(18, 25, 38))
    dr.text((14, 10), f"A6000 WEBER-LAW 16x16 TILE REUSE + OCCLUSION CULLING   |   Raw: {raw_mb:.2f} MiB -> Atlas: {atlas_mb:.2f} + Maps: {maps_kb:.1f} KB + Anims: {anim_mb:.2f} = {total_mb:.2f} MiB (-{saved_pct:.1f}% RAM!)", fill=(120, 255, 165))
    dr.text((14, 32), f"Slots: {stats['total_slots']} | Occluded Skip: {stats['occluded_slots']} ({occ_pct:.1f}%) | Air Skip: {stats['empty_slots']} ({emp_pct:.1f}%) | Unique: {stats['unique_tiles']} | Reuse: {stats['reuse_overall_pct']:.1f}% | PSNR: {stats['psnr_db']:.2f} dB | Border: {stats['border_ratio']:.3f}", fill=(205, 225, 250))

    top_h = 420
    raw_top = Image.fromarray(fr_raw[:680, :]).resize((cw, top_h), Image.LANCZOS)
    rec_top = Image.fromarray(fr_rec[:680, :]).resize((cw, top_h), Image.LANCZOS)
    split = raw_top.copy()
    split.paste(rec_top.crop((cw // 2, 0, cw, top_h)), (cw // 2, 0))
    canvas.paste(split, (0, 56))
    dr.line([(cw // 2, 56), (cw // 2, 56 + top_h)], fill=(255, 220, 80), width=3)
    dr.rectangle([10, 66, 265, 92], fill=(0, 0, 0))
    dr.text((18, 72), f"LEFT: ORIGINAL RAW ({raw_mb:.2f} MiB)", fill=(255, 220, 120))
    dr.rectangle([cw // 2 + 12, 66, cw // 2 + 370, 92], fill=(0, 0, 0))
    dr.text((cw // 2 + 20, 72), f"RIGHT: WEBER-LAW TILES + CULL ({total_mb:.2f} MiB)", fill=(120, 255, 165))

    # 3 side-by-side 3x zoomed inspection crops (crop 3 checks smooth fog + faint gear directly!)
    crops = [
        ("L0 Cathedral & Mist (3x)", 520, 250),
        ("L1 Ceil Silhouette & Bio-Pod (3x)", 420, 70),
        ("L0 Smooth Fog & Faint Gear (3x)", 180, 470),
    ]
    y_row = 56 + top_h + 26
    dr.text((14, 56 + top_h + 6), "3x ZOOMED NEAREST-NEIGHBOR INSPECTION (Left = Original Raw, Right = Reconstructed strictly from shared 16x16 Tile Atlas, #FF00FF leaks = 0)", fill=(180, 210, 245))
    panel_w = 406
    for i, (label, cx, cy) in enumerate(crops):
        ox = 14 + i * (panel_w + 17)
        c_raw = fr_raw[cy:cy + 72, cx:cx + 64]
        c_rec = fr_rec[cy:cy + 72, cx:cx + 64]
        z_raw = Image.fromarray(c_raw).resize((198, 224), Image.NEAREST)
        z_rec = Image.fromarray(c_rec).resize((198, 224), Image.NEAREST)
        dr.rectangle([ox, y_row, ox + panel_w, y_row + 258], fill=(22, 30, 44), outline=(70, 95, 130))
        dr.text((ox + 8, y_row + 7), label, fill=(255, 225, 120))
        canvas.paste(z_raw, (ox + 3, y_row + 28))
        canvas.paste(z_rec, (ox + 205, y_row + 28))
        dr.line([(ox + 203, y_row + 28), (ox + 203, y_row + 252)], fill=(255, 220, 80), width=2)
        dr.rectangle([ox + 6, y_row + 32, ox + 56, y_row + 48], fill=(0, 0, 0))
        dr.text((ox + 10, y_row + 34), "ORIG", fill=(255, 220, 120))
        dr.rectangle([ox + 208, y_row + 32, ox + 266, y_row + 48], fill=(0, 0, 0))
        dr.text((ox + 212, y_row + 34), "TILES", fill=(120, 255, 165))

    out_path = os.path.join(ART, "parallax_tile_reuse_compare.png")
    canvas.save(out_path)
    print(f"Saved {out_path}")


def make_anim_closeup(recon_layers, entries):
    """3 rows x 8 columns (all 8 distinct progression steps) 2.5x zoomed filmstrip."""
    def pick_best_patch(cat):
        subset = [e for e in entries if e["cat"] == cat]
        if not subset:
            return None
        if cat == "l1_biopod":
            subset.sort(key=lambda e: -float(e["frames"][7].astype(np.float32).std()))
            return subset[0]
        if cat == "l0_cyan_mist":
            subset.sort(key=lambda e: -float(np.abs(e["frames"][6].astype(np.float32) - e["frames"][0].astype(np.float32)).mean()))
            return subset[0]
        return subset[0]

    rows_spec = [
        ("Row 1: L1 Bio-Pod Breathing (8 keyf -> 14-step ping-pong, 1.68s)", "l1_biopod", list(range(8))),
        ("Row 2: L0 Cyan Light-Shaft Drift (12 cyclic feathered frames, 1.44s)", "l0_cyan_mist", [0, 1, 3, 5, 6, 8, 10, 11]),
        ("Row 3: L1 Hanging Cable Electric Arc (8 arcade frames, 0.42s burst)", "l1_spark", list(range(8))),
    ]
    zw = 148
    cw, ch = 16 + 8 * (zw + 8) + 8, 46 + 3 * (zw + 42) + 8
    canvas = Image.new("RGB", (cw, ch), (12, 16, 24))
    dr = ImageDraw.Draw(canvas)
    dr.rectangle([0, 0, cw, 40], fill=(18, 25, 38))
    dr.text((14, 12), "SMOOTH MULTI-STEP BACKGROUND ANIMATION FILMSTRIP (8 progression steps per row, tile-aligned 16x16 patches)", fill=(120, 255, 165))

    row_h = zw + 42
    for r_idx, (title, cat, idxs) in enumerate(rows_spec):
        oy = 46 + r_idx * row_h
        dr.text((16, oy + 2), title, fill=(255, 225, 120))
        pick = pick_best_patch(cat)
        if pick is None:
            dr.text((24, oy + 60), f"No tiles found for {cat}", fill=(255, 100, 100))
            continue
        lname = pick["layer"]
        base_img = recon_layers[lname]
        h, w = base_img.shape[:2]
        min_cy = VIS_TY0 * TILE if lname == "layer0" else 0
        max_cy = (VIS_TY1 * TILE - 64) if lname == "layer0" else (h - 64)
        cx0 = max(0, min(w - 64, (pick["tx"] - 1) * TILE))
        cy0 = max(min_cy, min(max_cy, (pick["ty"] - 1) * TILE))

        local_entries = [
            e for e in entries
            if e["layer"] == lname
            and (0 <= e["tx"] * TILE - cx0 <= 48)
            and (0 <= e["ty"] * TILE - cy0 <= 48)
        ]

        for col, fi in enumerate(idxs):
            ctx = base_img[cy0:cy0 + 64, cx0:cx0 + 64].copy()
            for e in local_entries:
                lx = e["tx"] * TILE - cx0
                ly = e["ty"] * TILE - cy0
                ctx[ly:ly + TILE, lx:lx + TILE] = e["frames"][fi]
            km = is_key_mask(ctx)
            ctx[km] = np.array([22, 34, 52], dtype=np.uint8)
            zoom = Image.fromarray(ctx).resize((zw, zw), Image.NEAREST)
            ox = 16 + col * (zw + 8)
            canvas.paste(zoom, (ox, oy + 24))
            dr.rectangle([ox - 1, oy + 23, ox + zw, oy + 24 + zw], outline=(80, 110, 150))
            dr.rectangle([ox + 2, oy + 26, ox + 58, oy + 42], fill=(0, 0, 0))
            dr.text((ox + 6, oy + 28), f"f={fi:02d}", fill=(160, 235, 255))

    out_path = os.path.join(ART, "parallax_anim_smooth_closeup.png")
    canvas.save(out_path)
    print(f"Saved {out_path}")


def main():
    t_start = time.time()
    print(f"=== sim_parallax_tiles_anim.py (Weber-Law + Occlusion Culling, QUALITY_SCALE={QUALITY_SCALE}) ===")

    raw_layers = {
        "layer0": load_rgb(os.path.join(SC, "layer0_2560x720.png")),
        "ceil": load_rgb(os.path.join(SC, "layer1_ceil_1920x220.png")),
        "floor": load_rgb(os.path.join(SC, "layer1_floor_1920x200.png")),
        "pillar_0": load_rgb(os.path.join(SC, "layer1_pillar_0.png")),
        "pillar_1": load_rgb(os.path.join(SC, "layer1_pillar_1.png")),
        "pillar_2": load_rgb(os.path.join(SC, "layer1_pillar_2.png")),
    }
    raw_bytes = sum(v.nbytes for v in raw_layers.values())
    print(f"Loaded 6 seamless layers, raw size = {raw_bytes / 1048576:.2f} MiB")

    padded_layers = {
        "layer0": raw_layers["layer0"],
        "ceil": pad_layer(raw_layers["ceil"], top=0, bottom=4),     # 220 -> 224 (14 rows)
        "floor": pad_layer(raw_layers["floor"], top=8, bottom=0),   # 200 -> 208 (13 rows), blit at y=476
        "pillar_0": raw_layers["pillar_0"],
        "pillar_1": raw_layers["pillar_1"],
        "pillar_2": raw_layers["pillar_2"],
    }

    ship = load_bin_sprite(os.path.join(ASSETS, "ship_mid.bin"), 128, 64)
    force = load_bin_sprite(os.path.join(ASSETS, "force.bin"), 56, 56)
    hud = load_bin_sprite(os.path.join(ASSETS, "hud.bin"), 1280, 40)

    print("\n--- Part A: Lossless Occlusion Culling + Weber-Law 16x16 Deduplication ---")
    atlas, id_maps, fl_maps, recon_layers, stats = deduplicate_layers(padded_layers, quality_scale=QUALITY_SCALE)

    print("\n--- Part B: Focused 3-Phase Staggered Background Animations ---")
    anim_entries, astats = build_animations(recon_layers)

    atlas_mb = stats["atlas_bytes"] / 1048576
    maps_kb = stats["maps_bytes"] / 1024
    anim_mb = astats["anim_bytes"] / 1048576
    total_mb = (stats["atlas_bytes"] + stats["maps_bytes"] + astats["anim_bytes"]) / 1048576
    raw_mb = raw_bytes / 1048576
    saved_pct = (1.0 - total_mb / raw_mb) * 100.0
    atlas_saved_pct = (1.0 - (stats["atlas_bytes"] + stats["maps_bytes"]) / raw_bytes) * 100.0
    anim_pct = astats["total_anim_slots"] / stats["total_slots"] * 100.0

    print("\n=== DEDUPLICATION & MEMORY SUMMARY ===")
    print(f"Total 16x16 slots:        {stats['total_slots']} (L0 7200, Ceil 1680, Floor 1560, 3x Pillars 2160)")
    print(f"Occluded ID 0 skipped:    {stats['occluded_slots']} ({stats['occluded_slots']/stats['total_slots']*100:.1f}%) [ty<7 or ty>=36 behind Ceil/Floor+HUD]")
    print(f"Empty air ID 0 skipped:   {stats['empty_slots']} ({stats['empty_slots']/stats['total_slots']*100:.1f}%) [#FF00FF air in Layer 1]")
    print(f"Non-empty visible slots:  {stats['non_empty_slots']}")
    print(f"Unique tiles stored:      {stats['unique_tiles']} (Opaque: {stats['op_unique']}, Colorkey: {stats['sk_unique']})")
    print(f"  Per layer unique added: L0={stats['layer_uniq']['layer0']} Ceil={stats['layer_uniq']['ceil']} Floor={stats['layer_uniq']['floor']} Pillars={stats['layer_uniq']['pillar_0']+stats['layer_uniq']['pillar_1']+stats['layer_uniq']['pillar_2']}")
    print(f"Overall tile reuse:       {stats['reuse_overall_pct']:.1f}% | Non-empty dedup: {stats['dedup_non_empty_pct']:.1f}%")
    print(f"PSNR (visible non-key):   {stats['psnr_db']:.2f} dB")
    for k, v in stats["layer_psnr"].items():
        print(f"   PSNR {k:9s}:        {v:.2f} dB")
    print(f"16px Border Delta Ratio:  {stats['border_ratio']:.3f} (border={stats['border_delta']:.2f}, interior={stats['interior_delta']:.2f})")
    print(f"\n=== SMOOTH ANIMATION SUMMARY (Cluster-Aligned 3-Phase FrameCount % 3) ===")
    print(f"L1 Bio-Pods / Pillars:    {astats['counts']['l1_biopod']} tiles (8 keyf -> 14-step ping-pong, 1.68s)")
    print(f"L0 Reactor Pilot Lights:  {astats['counts']['l0_reactor']} tiles (8 keyf -> 14-step ping-pong, 2.24s)")
    print(f"L0 Cyan Light-Shafts:     {astats['counts']['l0_cyan_mist']} tiles (12 cyclic feathered frames, 1.44s)")
    print(f"L1 Hanging Cable Arcs:    {astats['counts']['l1_spark']} tiles (8 electric arc frames, 0.42s burst)")
    print(f"L0 Rotating Turbines:     {astats['counts']['l0_turbine']} tiles (12 cyclic spin-shimmer frames)")
    print(f"L1 Dripping Bio-Slime:    {astats['counts']['l1_slime']} tiles (8 dripping droplet frames)")
    print(f"L0 Rising Steam Plumes:   {astats['counts']['l0_steam']} tiles (12 cyclic upward mist frames)")
    print(f"Total animated slots:     {astats['total_anim_slots']} ({anim_pct:.2f}% of all slots, {astats['n_clusters']} clusters)")
    print(f"Stagger phase loads:      P0={astats['phase_loads'][0]}, P1={astats['phase_loads'][1]}, P2={astats['phase_loads'][2]} tiles (max {astats['updates_per_frame']}/frame, avg ~{astats['avg_updates_per_frame']}/frame)")
    print(f"\n=== A6000 RAM FOOTPRINT ===")
    print(f"Raw paintings:            {raw_mb:.2f} MiB")
    print(f"Shared Tile Atlas:        {atlas_mb:.2f} MiB")
    print(f"Tilemaps (16-bit IDs):    {maps_kb:.1f} KiB (Atlas+Maps saved {atlas_saved_pct:.1f}%)")
    print(f"Smooth Anim delta frames: {anim_mb:.2f} MiB")
    print(f"TOTAL COMPRESSED + ANIM:  {total_mb:.2f} MiB  (Saved {saved_pct:.1f}% vs Raw!)")

    make_compare_image(raw_layers, recon_layers, ship, force, hud, stats, astats, raw_bytes)
    make_anim_closeup(recon_layers, anim_entries)

    # Live cluster-aligned staggered animation update state
    live_layers = {k: v.copy() for k, v in recon_layers.items()}
    cur_state = [0] * len(anim_entries)

    def apply_staggered_anims(frame_idx):
        phase = frame_idx % 3
        for e in anim_entries:
            if e["stagger_phase"] != phase:
                continue
            si = e["slot_idx"]
            tf = target_anim_frame(e, frame_idx)
            if tf != cur_state[si]:
                cur_state[si] = tf
                ly = e["ty"] * TILE
                lx = e["tx"] * TILE
                live_layers[e["layer"]][ly:ly + TILE, lx:lx + TILE] = e["frames"][tf]

    # Contact sheet: 2x3 across cam_x = [0, 1280, 2560, 3840, 5120, 6400] with strict zero-leak assertion
    cams = [0, 1280, 2560, 3840, 5120, 6400]
    sheet = Image.new("RGB", (1280, 1080), (10, 12, 18))
    dr = ImageDraw.Draw(sheet)
    for k, cx in enumerate(cams):
        snap_fi = k * 36
        for sub in range(3):
            apply_staggered_anims(snap_fi + sub)
        fr = render_composite(cx, live_layers, FLOOR_Y_PADDED, ship, force, hud, frame_idx=snap_fi, check_no_key_leak=True)
        c, r = k % 2, k // 2
        sheet.paste(Image.fromarray(fr).resize((640, 360), Image.LANCZOS), (c * 640, r * 360))
        dr.rectangle([c * 640 + 4, r * 360 + 4, c * 640 + 385, r * 360 + 28], fill=(0, 0, 0))
        dr.text((c * 640 + 10, r * 360 + 9), f"cam_x={cx}px | {total_mb:.2f} MiB (-{saved_pct:.0f}%) + Smooth Anims", fill=(120, 255, 165))
    sp = os.path.join(ART, "parallax_anim_sheet.png")
    sheet.save(sp)
    print(f"Saved {sp} (verified 0 #FF00FF leaks across all 6 keyframes!)")

    # Reset animation state & render Drive-friendly 750 frames (15.0s @ 50 fps) H.264 Main + silent AAC
    live_layers = {k: v.copy() for k, v in recon_layers.items()}
    cur_state = [0] * len(anim_entries)
    mp4_path = os.path.join(ART, "parallax_anim_smooth_50fps.mp4")
    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    cmd = [
        ffmpeg_exe, "-y",
        "-f", "rawvideo", "-pix_fmt", "rgb24",
        "-s", "1280x720", "-r", "50", "-i", "-",
        "-f", "lavfi", "-i", "anullsrc=channel_layout=stereo:sample_rate=44100",
        "-c:v", "libx264", "-profile:v", "main", "-level", "4.0",
        "-pix_fmt", "yuv420p", "-g", "50", "-crf", "18",
        "-c:a", "aac", "-b:a", "64k",
        "-shortest", "-movflags", "+faststart",
        mp4_path,
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.PIPE)
    n_frames = 750
    for fi in range(n_frames):
        apply_staggered_anims(fi)
        fr = render_composite(fi * 2, live_layers, FLOOR_Y_PADDED, ship, force, hud, frame_idx=fi)
        proc.stdin.write(fr.tobytes())
    proc.stdin.close()
    err = proc.stderr.read().decode("utf-8", errors="replace")
    ret = proc.wait()
    if ret != 0:
        raise RuntimeError(f"ffmpeg failed ({ret}): {err[-500:]}")
    print(f"Saved {mp4_path} ({os.path.getsize(mp4_path)/1048576:.2f} MiB, {n_frames} frames @ 50fps)")
    print(f"Done in {time.time() - t_start:.1f}s.")


if __name__ == "__main__":
    main()
