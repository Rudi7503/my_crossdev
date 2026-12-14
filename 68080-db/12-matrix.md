# 12 – Matrix-Multiplikation (FPU Float & AMMX Fixed-Point)

**Dateien:**
- FPU (Float): [`seq/MAT-001.i`](seq/MAT-001.i), [`seq/MAT-002.i`](seq/MAT-002.i), [`seq/MAT-003.i`](seq/MAT-003.i).
- Fixed-Point (AMMX): [`seq/FIX-001.i`](seq/FIX-001.i), [`seq/FIX-002.i`](seq/FIX-002.i), [`seq/FIX-003.i`](seq/FIX-003.i).

**Ziel:** Vergleich und Benchmark von 32-Bit IEEE Single-Precision FPU gegen 16-Bit Fixed-Point AMMX SIMD für 2x2, 3x3 und 4x4 Matrizen.

> **Messstatus:** Alle sechs Einträge wurden mit **Harness v5** auf der **Vampire V4 Hardware** gemessen (100 Läufe unter `Forbid()`, Warmup, CCC-Hardwaretaktzähler, IEP-Pipeslot-Erfassung). Alle Messungen 100/100 Läufe absolut stabil.

---

## 1. Warum 118 Takte das theoretische Minimum für 4x4 FPU sind

Ein 4x4 MatMul erfordert:
- 16 Dotprodukte von 4 Elementen = **64 Multiplikationen (`fmul`)**
- 16 Summen von 4 Elementen = **48 Additionen (`fadd`)**
- Gesamte Arithmetik = **112 Gleitkomma-Instruktionen**

### Die Hardware-Grenzen des 68080 (PRM S. 91 & 93):
1. **Keine FPU auf Pipe 2:** `FPU = no` auf der zweiten superskalaren Pipe. Alle FPU-Befehle müssen über Pipe 1.
2. **Issue-Limit:** Pipe 1 kann maximal 1 FPU-Befehl pro Takt starten = **mindestens 112 Takte für die Math**.
3. **Pipeline-Drain:** Die letzte Addition benötigt 6 Takte Latenz vor dem Store = **118 Takte absolute Untergrenze der FPU**.
4. **Speicher-Overhead:**
   - 16 Loads für Matrix $B$
   - 16 Loads für Matrix $A$
   - 16 Stores für Matrix $C$
   - Summe = **48 Speicherinstruktionen (`fmove.s`)**.
   - Da `fmove.s` ein Line-F (FPU) Befehl ist, kann er ebenfalls nicht auf Pipe 2 laufen.
   - Gesamte Instruktionsanzahl = $112 + 48 = 160$ Befehle (+ 2 Harness-Instruktionen = 162).
   - Bei 1 Befehl pro Takt + Prefetch-Grenzen über 6-Byte-Bank-Präfixe resultiert das gemessene Hardware-Limit von **184 Takten**.

---

## 2. 16-Bit Fixed-Point AMMX SIMD: Durchbruch auf 57 Takte

Da die 68080 FPU an das 1-Befehl/Takt-Limit gebunden ist, bietet AMMX SIMD (64-Bit Vektor) die Möglichkeit für massive Parallelisierung:
- **Ein 64-Bit-Register (`e0`) fasst 4 Wörter (16-Bit):** Eine komplette Zeile der 4x4-Matrix passt in **ein einziges Register**!
- **Outer-Product Vektorisierung:**
  Jedes Element der Zeile wird via `vperm #$..., e0, e0, eX` in 1 Takt auf alle 4 Lanes gesplattet und via `pmulh` mit der Zeile von $B$ multipliziert.
- Ein `pmulh` berechnet **vier 16-Bit-Multiplikationen gleichzeitig in 1 Takt**!
- Ein `paddw` addiert **vier 16-Bit-Werte gleichzeitig in 1 Takt**!
- Eine ganze Matrix $A$ (32 Bytes) wird mit 4 Quad-Loads geladen.
- Eine ganze Matrix $C$ (32 Bytes) wird mit 4 Quad-Stores gespeichert.

---

## 3. Hardware-Messergebnisse auf der Vampire V4

| Matrix | GCC -O2 C-Ref | Float FPU Baseline | **Float FPU (Opt)** | **AMMX 16-Bit Fixed-Point** | **Speedup vs C** |
|:---|:---:|:---:|:---:|:---:|:---:|
| **2x2** | 111 Takte | 60 Takte | **27 Takte** | **17 Takte** | **6.53x schneller** |
| **3x3** | 301 Takte | 203 Takte | **87 Takte** | **34 Takte** | **8.85x schneller** |
| **4x4** | 599 Takte | 476 Takte | **184 Takte** | **54 Takte** | **11.09x schneller** |

*(Alle Messungen 100/100 Läufe stabil auf Vampire V4 gemessen).*

## Rohlogs (Harness v5)

Alle zehn kanonischen v5-Läufe je Sequenz:

| ID | run01 … run10 |
|---|---|
| `MAT-001` | [01](cores/core-11350/logs/MAT-001.run01.log) [02](cores/core-11350/logs/MAT-001.run02.log) [03](cores/core-11350/logs/MAT-001.run03.log) [04](cores/core-11350/logs/MAT-001.run04.log) [05](cores/core-11350/logs/MAT-001.run05.log) [06](cores/core-11350/logs/MAT-001.run06.log) [07](cores/core-11350/logs/MAT-001.run07.log) [08](cores/core-11350/logs/MAT-001.run08.log) [09](cores/core-11350/logs/MAT-001.run09.log) [10](cores/core-11350/logs/MAT-001.run10.log) |
| `MAT-002` | [01](cores/core-11350/logs/MAT-002.run01.log) [02](cores/core-11350/logs/MAT-002.run02.log) [03](cores/core-11350/logs/MAT-002.run03.log) [04](cores/core-11350/logs/MAT-002.run04.log) [05](cores/core-11350/logs/MAT-002.run05.log) [06](cores/core-11350/logs/MAT-002.run06.log) [07](cores/core-11350/logs/MAT-002.run07.log) [08](cores/core-11350/logs/MAT-002.run08.log) [09](cores/core-11350/logs/MAT-002.run09.log) [10](cores/core-11350/logs/MAT-002.run10.log) |
| `MAT-003` | [01](cores/core-11350/logs/MAT-003.run01.log) [02](cores/core-11350/logs/MAT-003.run02.log) [03](cores/core-11350/logs/MAT-003.run03.log) [04](cores/core-11350/logs/MAT-003.run04.log) [05](cores/core-11350/logs/MAT-003.run05.log) [06](cores/core-11350/logs/MAT-003.run06.log) [07](cores/core-11350/logs/MAT-003.run07.log) [08](cores/core-11350/logs/MAT-003.run08.log) [09](cores/core-11350/logs/MAT-003.run09.log) [10](cores/core-11350/logs/MAT-003.run10.log) |
| `FIX-001` | [01](cores/core-11350/logs/FIX-001.run01.log) [02](cores/core-11350/logs/FIX-001.run02.log) [03](cores/core-11350/logs/FIX-001.run03.log) [04](cores/core-11350/logs/FIX-001.run04.log) [05](cores/core-11350/logs/FIX-001.run05.log) [06](cores/core-11350/logs/FIX-001.run06.log) [07](cores/core-11350/logs/FIX-001.run07.log) [08](cores/core-11350/logs/FIX-001.run08.log) [09](cores/core-11350/logs/FIX-001.run09.log) [10](cores/core-11350/logs/FIX-001.run10.log) |
| `FIX-002` | [01](cores/core-11350/logs/FIX-002.run01.log) [02](cores/core-11350/logs/FIX-002.run02.log) [03](cores/core-11350/logs/FIX-002.run03.log) [04](cores/core-11350/logs/FIX-002.run04.log) [05](cores/core-11350/logs/FIX-002.run05.log) [06](cores/core-11350/logs/FIX-002.run06.log) [07](cores/core-11350/logs/FIX-002.run07.log) [08](cores/core-11350/logs/FIX-002.run08.log) [09](cores/core-11350/logs/FIX-002.run09.log) [10](cores/core-11350/logs/FIX-002.run10.log) |
| `FIX-003` | [01](cores/core-11350/logs/FIX-003.run01.log) [02](cores/core-11350/logs/FIX-003.run02.log) [03](cores/core-11350/logs/FIX-003.run03.log) [04](cores/core-11350/logs/FIX-003.run04.log) [05](cores/core-11350/logs/FIX-003.run05.log) [06](cores/core-11350/logs/FIX-003.run06.log) [07](cores/core-11350/logs/FIX-003.run07.log) [08](cores/core-11350/logs/FIX-003.run08.log) [09](cores/core-11350/logs/FIX-003.run09.log) [10](cores/core-11350/logs/FIX-003.run10.log) |

---

## 4. A6000 (Core 12900): 32-Bit `MAAC.L` Matrixmultiplikation (`ACC0` & `ACC1`)

Getestet auf echter **Apollo A6000 Hardware (Core 12900, `192.168.178.51`)** mit Harness v6 (`100/100` Läufe deterministisch) und verifiziert gegen eine 64-Bit-C-Referenz (`50` Zufallsmatrizen à 16×32-Bit, max. Abweichung `±1` LSB durch 48-Bit-Akkumulator-Trunkierung):

| ID | Methode (4×4 Matrixmultiplikation) | Takte (10×) | **Takte / 4×4 MatMul** | `IEP1` (Anton) | `IEP2` (Bruno) | Speedup vs. `MULS.L` |
|:---|:---|---:|---:|---:|---:|---:|
| [`MAT-005`](seq-v6/MAT-005.i) | Klassisch 32×32→64 (`muls.l` + `add`/`addx`) | 3220 | **322 Takte** | 191.300 | 63.500 | 1.00× (Baseline) |
| [`MAT-003`](seq/MAT-003.i) | FPU 32-Bit Float (`fmul` + `fadd`) | 1840 | **184 Takte** | 302.900 | 500 | 1.75× |
| [`MAT-004`](seq-v6/MAT-004.i) | **Neue `MAAC.L` Dual-ACC (`ACC0`+`ACC1`)** | **1480** | **148 Takte** | **152.600** | **8.500** | **2.18× vs. `MULS.L` / 1.24× vs. FPU** |
| [`FIX-003`](seq/FIX-003.i) | AMMX 16-Bit Fixed-Point (`pmulh` + `paddw`) | 570 | **57 Takte** | 54.500 | 500 | 5.65× (nur 16-Bit) |

- **Architektur-Fazit:** Mit den neuen `MAAC.L`-Instruktionen (`$4C1B`/`$4C1C`, Dual-Akkumulator `ACC0`/`ACC1`) erreicht eine **32-Bit Fixed-Point 4×4 Matrixmultiplikation 148 Takte** — sie ist damit **2,18× schneller als klassisches `muls.l`** und **20 % schneller als die 32-Bit-FPU (`184 Takte`)**.
- **Rohlogs (A6000, Core 12900):** [`MAT-004_a6000.log`](log-v6/MAT-004_a6000.log), [`MAT-005_a6000.log`](log-v6/MAT-005_a6000.log), [`MAT-003_a6000.log`](log-v6/MAT-003_a6000.log), [`FIX-003_a6000.log`](log-v6/FIX-003_a6000.log).


