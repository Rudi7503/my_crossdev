r"""
export_parallax_bin.py - Export PRX2 binary pack for Apollo A6000 (parallax24.s)
Reuses Weber-Law 16x16 deduplication, lossless occlusion culling (VIS_TY0=7..35),
and smooth 14/12/8-step cluster-aligned animations directly from sim_parallax_tiles_anim.py.

Pre-orients ALL tiles (zero runtime flip overhead in 68080 inner loop!) and partitions IDs:
  - ID 0                     : empty/occluded skip tile (768 zero bytes at slot 0)
  - ID 1 .. NumOpaque        : 100% opaque tiles (3x MOVE16 fast path!)
  - ID NumOpaque+1 .. Total-1: colorkey tiles (AMMX STOREILM fast path!)

Output: \\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\assets\parallax1.bin
r"""
import os
import sys
import struct
import numpy as np

PROJ = r"\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter"
sys.path.insert(0, os.path.join(PROJ, "tools"))
import sim_parallax_tiles_anim as sim

OUT_PATH = os.path.join(PROJ, "assets", "parallax1.bin")
TILE = sim.TILE
VIS_TY0 = sim.VIS_TY0
VIS_TY1 = sim.VIS_TY1
MODE_MAP = {"pingpong": 0, "loop12": 1, "spark8": 2}


def align16(b):
    rem = len(b) & 15
    return b if rem == 0 else b + b"\x00" * (16 - rem)


def smooth_wrap_seam(img, width=64):
    """Eliminate brightness/color jump at the horizontal wrap boundary (x=W-1 -> x=0)
    by smoothly distributing half the edge delta across both outer bands (cosine falloff).
    Preserves crisp texture detail (zero ghosting) and leaves #FF00FF colorkey untouched."""
    out = img.astype(np.float32).copy()
    h, w, _ = out.shape
    span = min(width, w // 4)
    key = sim.is_key_mask(img)
    # Cosine ramp from 1.0 at the seam edge to 0.0 at distance=span
    t = np.linspace(0.0, 1.0, span, dtype=np.float32)
    weight = 0.5 * (1.0 + np.cos(np.pi * t))  # 1.0 -> 0.0
    valid_edge = (~key[:, 0]) & (~key[:, -1])
    delta = np.zeros((h, 3), dtype=np.float32)
    delta[valid_edge] = out[valid_edge, 0] - out[valid_edge, -1]
    for i in range(span):
        wi = 0.5 * weight[i]
        # Left band: subtract wi * delta
        ml = ~key[:, i]
        out[ml, i] -= wi * delta[ml]
        # Right band: add wi * delta
        rx = w - 1 - i
        mr = ~key[:, rx]
        out[mr, rx] += wi * delta[mr]
    out = np.clip(np.rint(out), 0, 255).astype(np.uint8)
    # Guarantee colorkey pixels remain exact #FF00FF
    out[key] = sim.KEY
    return out


def main():
    print("=== export_parallax_bin.py (PRX2 for Apollo A6000) ===")
    sc = sim.SC
    raw_layers = {
        "layer0": sim.load_rgb(os.path.join(sc, "layer0_2560x720.png")),
        "ceil": sim.load_rgb(os.path.join(sc, "layer1_ceil_1920x220.png")),
        "floor": sim.load_rgb(os.path.join(sc, "layer1_floor_1920x200.png")),
        "pillar_0": sim.load_rgb(os.path.join(sc, "layer1_pillar_0.png")),
        "pillar_1": sim.load_rgb(os.path.join(sc, "layer1_pillar_1.png")),
        "pillar_2": sim.load_rgb(os.path.join(sc, "layer1_pillar_2.png")),
    }
    # Smooth horizontal wrap boundaries before padding/deduplication
    for lname in ("layer0", "ceil", "floor"):
        raw_layers[lname] = smooth_wrap_seam(raw_layers[lname], width=64)
    padded = {
        "layer0": raw_layers["layer0"],
        "ceil": sim.pad_layer(raw_layers["ceil"], top=0, bottom=4),     # 224 (14 rows)
        "floor": sim.pad_layer(raw_layers["floor"], top=8, bottom=0),   # 208 (13 rows)
        "pillar_0": raw_layers["pillar_0"],
        "pillar_1": raw_layers["pillar_1"],
        "pillar_2": raw_layers["pillar_2"],
    }

    atlas, id_maps, fl_maps, recon_layers, stats = sim.deduplicate_layers(padded, quality_scale=1.0)
    anim_entries, astats = sim.build_animations(recon_layers)

    # Deduplicate pre-oriented exact 16x16x3 byte blocks across ALL base maps + ALL anim frames
    op_list = []
    op_dict = {}
    ck_list = []
    ck_dict = {}

    def register_tile(tile_u8):
        key_px = sim.is_key_mask(tile_u8)
        n_key = int(key_px.sum())
        if n_key == TILE * TILE:
            return ("zero", 0)
        raw_b = tile_u8.tobytes()
        if n_key == 0:
            idx = op_dict.get(raw_b)
            if idx is None:
                idx = len(op_list)
                op_dict[raw_b] = idx
                op_list.append(raw_b)
            return ("op", idx)
        else:
            idx = ck_dict.get(raw_b)
            if idx is None:
                idx = len(ck_list)
                ck_dict[raw_b] = idx
                ck_list.append(raw_b)
            return ("ck", idx)

    def resolve_id(ref, num_opaque):
        kind, idx = ref
        if kind == "zero":
            return 0
        if kind == "op":
            return 1 + idx
        return 1 + num_opaque + idx

    # Build visible-sliced maps storing temporary refs
    layer_slices = [
        ("layer0", VIS_TY0, VIS_TY1, 160),
        ("ceil", 0, 14, 120),
        ("floor", 0, 13, 120),
        ("pillar_0", VIS_TY0, VIS_TY1, 16),
        ("pillar_1", VIS_TY0, VIS_TY1, 16),
        ("pillar_2", VIS_TY0, VIS_TY1, 16),
    ]
    map_refs = {}
    map_byte_base = {}
    cur_map_off = 0
    for lname, ty0, ty1, cols in layer_slices:
        id_m = id_maps[lname]
        fl_m = fl_maps[lname]
        rows = ty1 - ty0
        assert id_m.shape[1] == cols
        # Build oriented tiles for this layer so we can snap outer wrap edges to exact 0.0 delta
        # (prevents Weber-Law deduplication from re-introducing brightness steps at x=W-1 -> x=0)
        grid = []
        for ty in range(ty0, ty1):
            row_tiles = []
            for tx in range(cols):
                tid = int(id_m[ty, tx])
                fc = int(fl_m[ty, tx])
                row_tiles.append(None if tid == 0 else sim.flip_tile(atlas[tid], fc))
            grid.append(row_tiles)
        if lname in ("layer0", "ceil", "floor"):
            t_ramp = np.linspace(0.0, 1.0, TILE, dtype=np.float32)
            w_ramp = 0.5 * (1.0 + np.cos(np.pi * t_ramp))
            for r_i in range(rows):
                tL = grid[r_i][0]
                tR = grid[r_i][cols - 1]
                if tL is None or tR is None:
                    continue
                kL = sim.is_key_mask(tL)
                kR = sim.is_key_mask(tR)
                valid = (~kL[:, 0]) & (~kR[:, TILE - 1])
                if not valid.any():
                    continue
                oL = tL.astype(np.float32)
                oR = tR.astype(np.float32)
                delta = np.zeros((TILE, 3), dtype=np.float32)
                delta[valid] = oL[valid, 0] - oR[valid, TILE - 1]
                for i in range(TILE):
                    wi = 0.5 * w_ramp[i]
                    ml = ~kL[:, i]
                    oL[ml, i] -= wi * delta[ml]
                    rx = TILE - 1 - i
                    mr = ~kR[:, rx]
                    oR[mr, rx] += wi * delta[mr]
                outL = np.clip(np.rint(oL), 0, 255).astype(np.uint8)
                outR = np.clip(np.rint(oR), 0, 255).astype(np.uint8)
                outL[kL] = sim.KEY
                outR[kR] = sim.KEY
                grid[r_i][0] = outL
                grid[r_i][cols - 1] = outR
        refs = []
        for r_i in range(rows):
            for tx in range(cols):
                tile_u8 = grid[r_i][tx]
                refs.append(("zero", 0) if tile_u8 is None else register_tile(tile_u8))
        map_refs[lname] = refs
        map_byte_base[lname] = (cur_map_off, ty0, cols)
        cur_map_off += rows * cols * 2

    # Register all animation frames
    anim_refs = []
    for e in anim_entries:
        frefs = [register_tile(fr) for fr in e["frames"]]
        anim_refs.append((e, frefs))

    num_opaque = len(op_list)
    num_ck = len(ck_list)
    total_tiles = 1 + num_opaque + num_ck
    assert total_tiles < 65536, f"Too many tiles: {total_tiles}"

    # Serialize maps (big-endian uint16)
    maps_buf = bytearray()
    for lname, _, _, _ in layer_slices:
        for ref in map_refs[lname]:
            maps_buf += struct.pack(">H", resolve_id(ref, num_opaque))
    maps_bytes = align16(bytes(maps_buf))

    # Serialize anim descriptors (32 bytes each, big-endian)
    anims_buf = bytearray()
    for e, frefs in anim_refs:
        base_off, ty0, cols = map_byte_base[e["layer"]]
        rel_ty = e["ty"] - ty0
        assert rel_ty >= 0, f"Anim outside visible band: {e['layer']} ty={e['ty']}"
        slot_off = base_off + (rel_ty * cols + e["tx"]) * 2
        fids = [resolve_id(r, num_opaque) for r in frefs]
        assert len(fids) <= 12
        while len(fids) < 12:
            fids.append(fids[0])
        mode_id = MODE_MAP[e["mode"]]
        anims_buf += struct.pack(
            ">IBBBB12H",
            slot_off,
            int(e["stagger_phase"]),
            mode_id,
            int(e["cadence"]),
            int(e["phase_off"]),
            *fids,
        )
    anims_bytes = align16(bytes(anims_buf))

    # Serialize tile atlas: slot 0 = 768 zeros, 1..num_opaque, num_opaque+1..total_tiles-1
    tiles_buf = bytearray(768)
    for b in op_list:
        tiles_buf += b
    for b in ck_list:
        tiles_buf += b

    off_maps = 64
    off_anims = off_maps + len(maps_bytes)
    off_tiles = off_anims + len(anims_bytes)
    assert (off_maps & 15) == 0 and (off_anims & 15) == 0 and (off_tiles & 15) == 0

    header = struct.pack(
        ">4s12H3I24x",
        b"PRX2",
        total_tiles,
        num_opaque,
        160, 29,     # L0
        120, 14,     # Ceil
        120, 13,     # Floor
        16, 29,      # Pillar
        3, len(anim_refs),
        off_maps, off_anims, off_tiles,
    )
    assert len(header) == 64

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "wb") as f:
        f.write(header)
        f.write(maps_bytes)
        f.write(anims_bytes)
        f.write(tiles_buf)

    fsize = os.path.getsize(OUT_PATH)
    print(f"\nWrote {OUT_PATH}")
    print(f"  Total size:   {fsize / 1048576:.2f} MiB ({fsize:,} bytes)")
    print(f"  TotalTiles:   {total_tiles} (slot 0 + {num_opaque} opaque + {num_ck} colorkey)")
    print(f"  Maps:         {len(maps_bytes):,} bytes @ {off_maps}")
    print(f"  Anims:        {len(anim_refs)} entries ({len(anims_bytes):,} bytes) @ {off_anims}")
    print(f"  TileData:     {len(tiles_buf) / 1048576:.2f} MiB @ {off_tiles}")

    # --- Self-Verification: read PRX2 back & render cam_x=1280 ---
    print("\n--- Self-Verification (read back PRX2) ---")
    blob = open(OUT_PATH, "rb").read()
    magic, tot_t, n_op, l0c, l0r, cc, cr, fc, fr, pc, pr, npil, nanim, om, oa, ot = struct.unpack(">4s12H3I", blob[:40])
    assert magic == b"PRX2"
    assert tot_t == total_tiles and n_op == num_opaque and nanim == len(anim_refs)
    tiles_arr = np.frombuffer(blob[ot:ot + tot_t * 768], dtype=np.uint8).reshape((tot_t, 16, 16, 3))

    def read_map(off, rows, cols):
        return np.frombuffer(blob[off:off + rows * cols * 2], dtype=">u2").reshape((rows, cols))

    m_off = om
    m_l0 = read_map(m_off, l0r, l0c); m_off += l0r * l0c * 2
    m_ce = read_map(m_off, cr, cc);   m_off += cr * cc * 2
    m_fl = read_map(m_off, fr, fc);   m_off += fr * fc * 2
    m_ps = []
    for _ in range(npil):
        m_ps.append(read_map(m_off, pr, pc))
        m_off += pr * pc * 2

    # Validate every anim entry & target offset
    max_map_off = (l0r * l0c + cr * cc + fr * fc + npil * pr * pc) * 2
    for i in range(nanim):
        soff, sph, mod, cad, poff, *fids = struct.unpack(">IBBBB12H", blob[oa + i * 32:oa + (i + 1) * 32])
        assert 0 <= soff <= max_map_off - 2 and (soff & 1) == 0
        assert sph in (0, 1, 2) and mod in (0, 1, 2)
        assert all(0 < fid < tot_t for fid in fids)

    # Check opaque classification holds
    assert int((sim.is_key_mask(tiles_arr[1:n_op + 1].reshape(-1, 16, 3))).sum()) == 0

    # Reconstruct cam_x = 1280 and verify ZERO #FF00FF leaks
    def expand(m):
        R, C = m.shape
        out = np.empty((R * 16, C * 16, 3), dtype=np.uint8)
        out[:] = sim.KEY
        for ty in range(R):
            for tx in range(C):
                tid = int(m[ty, tx])
                if tid != 0:
                    out[ty * 16:(ty + 1) * 16, tx * 16:(tx + 1) * 16] = tiles_arr[tid]
        return out

    l0_full = np.full((720, 2560, 3), sim.KEY, dtype=np.uint8)
    l0_full[VIS_TY0 * 16:VIS_TY1 * 16, :] = expand(m_l0)
    pil_full = []
    for mp in m_ps:
        pf = np.full((720, 256, 3), sim.KEY, dtype=np.uint8)
        pf[VIS_TY0 * 16:VIS_TY1 * 16, :] = expand(mp)
        pil_full.append(pf)
    vlayers = {
        "layer0": l0_full,
        "ceil": expand(m_ce),
        "floor": expand(m_fl),
        "pillar_0": pil_full[0],
        "pillar_1": pil_full[1],
        "pillar_2": pil_full[2],
    }
    ship = sim.load_bin_sprite(os.path.join(sim.ASSETS, "ship_mid.bin"), 128, 64)
    force = sim.load_bin_sprite(os.path.join(sim.ASSETS, "force.bin"), 56, 56)
    hud = sim.load_bin_sprite(os.path.join(sim.ASSETS, "hud.bin"), 1280, 40)
    for cx in (0, 1280, 2560, 3840, 5120, 6400):
        sim.render_composite(cx, vlayers, sim.FLOOR_Y_PADDED, ship, force, hud, frame_idx=0, check_no_key_leak=True)
    print("Self-verification PASSED: magic OK, anims OK, opaque invariant OK, 0 #FF00FF leaks across 6 cam_x positions!")


if __name__ == "__main__":
    main()
