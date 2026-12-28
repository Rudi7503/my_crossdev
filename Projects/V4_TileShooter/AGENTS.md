# V4_TileShooter – A6000 Deployment & Architecture Notes

## A6000 Connection & Power
- **IP:** `192.168.178.51` (NOT `192.168.178.50`, which is a different target/old `amiagent` host).
- **Power relay (Windows COM4, NC Normally Closed):**
  - `python '\\wsl.localhost\Ubuntu\home\papa\relay.py' on` → idle / Power ON
  - `python '\\wsl.localhost\Ubuntu\home\papa\relay.py' off` → active / Power OFF
  - `python '\\wsl.localhost\Ubuntu\home\papa\relay.py' reboot` → 3s power cycle
- **File transfer & shell (use ApolloExplorer CLI, NOT `amiga_tool.py` which fails with `bad token` on `.51`):**
  - Copy: `/home/papa/.local/bin/acp <local> 192.168.178.51:RAM:<name>`
  - Shell: `/home/papa/.local/bin/ash 192.168.178.51 '<AmigaShell cmd>'`
  - **AmigaShell does not support `&&`:** run separate `ash` commands instead.

## Build
- Cross-assemble & link via WSL:
  `wsl -d Ubuntu -- bash -lc "cd /home/papa/Vampire_V4/ApolloCrossDev/Projects/V4_TileShooter && make"`
- `vasmm68k_mot` local label scope: do not place a global label between a function entry and its `.local` labels.

## Required `RAM:` Files & Launch
- `RAM:V4_TileShooter` (set `Protect RAM:V4_TileShooter +rwed`)
- `RAM:parallax1.bin`
- `RAM:title.raw`
- `RAM:bgm.mp3` (decoded on load via `LIBS:mpega.library`, already installed as `mpega 2.7` on A6000)
- Launch detached: `Run >NIL: <NIL: RAM:V4_TileShooter` (with `Stack 65536` if needed).

## Audio (`audio16.s`)
- `AUD0..AUD14`: 15-channel round-robin 16-bit OneShot stereo SFX.
- `AUD15`: dedicated endless-loop BGM hardware DMA (`CTRL = $0005`, `PER = 3546895 / dec_frequency`).
- **Load order:** prefers `RAM:bgm.mp3` decoded once into FastRAM via `mpega.library` v2 (interleaved big-endian 16-bit stereo PCM, no byte-swap); closes stream & library before gameplay; falls back to `RAM:bgm.wav`.
- Tip: strip embedded cover art losslessly (`ffmpeg -i in.mp3 -vn -c:a copy out.mp3`) to save RAM/transfer time.
- Remember m68k classic struct alignment (2-byte aligned `LONG`/`APTR`) for `MPEGA_CTRL` and `MPEGA_STREAM`.

## Stage 1 Timeline (`enemies.s`, 50 Hz)
- Configured via `equ` constants at top of `enemies.s` for ~3:00 min (9,000 frames):
  - `ACT2_TIME = 1750` (0:35), `MIDBOSS_TIME = 3750` (1:15, `MIDBOSS_MAX_HP = 90`)
  - `ACT3_TIME = 5250` (1:45), `BOSS_TIME = 7750` (2:35, `BOSS_MAX_HP = 200`, `BOSS_RAGE_HP = 80`)
- End-boss still waits for `MidBossDefeated != 0`.
