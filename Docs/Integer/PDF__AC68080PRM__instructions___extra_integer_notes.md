## PDF (AC68080PRM) instructions + extra integer notes
This file contains the **instruction pages from the PDF** and appends, **under each instruction**, an optional section
“Extra notes (Integer reference)” sourced from `integer.txt`.

---


## Update: Dec 2026 PRM (`AC68080PRM.pdf`)

### 1. Neue MAC-Instruktionen (S. 25–26, 37)
- **`MAAC <nea>,dn,accA`**: `Acc + (source1 * source2) -> accA` (32×32 signed, 8-Bit Upper/Lower Extension, optional 1-Bit Shift up/down)
- **`MSAC <nea>,dn,accA`**: `Acc - (source1 * source2) -> accA`
- **`MAAAC` / `MASAC` / `MSSAC <nea>,dn,accA,accB`**: Dual-Accumulator (`accA` & `accB`)
- **Auslesen & Löschen:** `MOVEC $81C,Rn` (`ACC0`) / `MOVEC $81D,Rn` (`ACC1`) — **Register wird beim Lesen automatisch gelöscht (`cleared after reading`)**.

### 2. Superscalar & Pipeline (S. 102–109, 111)
- **3 Pipes (ab Core ~11350):** `Anton` (alle CPU/FPU/AMMX/Multicycle), `Bruno` (bis 8-Byte EA/ALU/Branch), `Cesar` (bis 8-Byte EA/Branch; ALU in Arbeit).
- **Conditional Skip (S. 4, 109):** `bcc.s skip` + `<one_single_cycle_instruction>` (z. B. für Clamping ohne `bra.s`).
- **Cache-Regel (S. 109):** *„Do not unroll loops. Stay in cache.“*
- **Memory/Cache (S. 111):** 32 KB ICache (32 Byte/Cycle), 128 KB 3-Port DCache (ab Core 13000: 128-Bit DCache/ICache Data-Bus).
