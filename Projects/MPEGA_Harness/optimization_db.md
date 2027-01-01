# MPEGA_Harness Optimization DB (FreeLLMAPI 3-Agent Rotation)

- **P1 (`p1_synth.s`)** by Agent A (claude-sonnet-4-5), reviewed by Agent B:
- STATUS: NEEDS_FIX
- `muls.l` überschreibt das Zielregisterpaar; Akkumulation erfordert explizite `add.l/addx.l`.
- Bitgenauigkeit fehlt: Rundung (`$0800000

- **P2 (`p2_imdct.s`)** by Agent B (auto), reviewed by Agent C:
- STATUS: PASS
- Die Stack-Offsets und die Scratch-Register-Konventionen (gcc-kompatibel) sind absolut korrekt eingehalten.
- Das Sample-Stride von 128 Bytes (`32 * sizeof(int32_t)`) und die Index

- **P3 (`p3_pcm.s`)** by Agent C (auto), reviewed by Agent A:
STATUS: NEEDS_FIX

- **Rounding und Clamping Bugs**: In `.process_stereo_pair` wird fälschlicherweise `12` statt `4096` (`1 << 12`) addiert und die untere Sättigungsgrenze ist fe
