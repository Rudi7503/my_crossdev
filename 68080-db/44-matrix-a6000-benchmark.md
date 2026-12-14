# 44 – Matrixmultiplikation Komplettvergleich auf Apollo A6000 (Core 12900)

**Hardware-Target:** Apollo A6000 (`192.168.178.51`, Core 12900, PCR `1088/1`)  
**Messharness:** Harness v6 (`100` Messläufe à `10` entrollte Durchläufe, `Forbid()`-Isolation, `CCC`/`IEP1`/`IEP2` Performance-Counter)  
**Vergleichs-Referenz:** Vampire V4 Standalone (Core 11350) aus [`12-matrix.md`](12-matrix.md)

---

## 1. 4×4 Matrixmultiplikation ($C = A \cdot B$) — Alle Verfahren im direkten Vergleich

| Methode / ID | Format & Präzision | Takte (A6000 Core 12900) | Takte (V4 Core 11350) | `IEP1` / `IEP2` (1000 Läufe, A6000) | Speedup vs. GCC (A6000) | Speedup vs. `MULS.L` (`>>32`) |
|:---|:---|---:|---:|---:|---:|---:|
| [`MAT-GCC`](seq-v6/MAT-GCC.i) (`GCC -O2 -m68040 -m68881`) | 32-Bit IEEE Float (3 Schleifen) | **856,6 Takte** | *(599,0 Takte)* | 425.200 / 159.500 | 1,00× | 0,38× |
| [`MAT-FPU0`](seq-v6/MAT-FPU0.i) (FPU Baseline, 2 Schleifen) | 32-Bit IEEE Float | **543,6 Takte** | *(476,0 Takte)* | 236.200 / 24.500 | 1,58× | 0,59× |
| [`MAT-006`](seq-v6/MAT-006.i) (`muls.l` + `swap`) | **16.16 Fixed-Point** (`>>16`, bit-exakt 64-Bit) | **354,0 Takte** | — | 223.300 / 79.500 | 2,42× | 0,91× |
| [`MAT-005`](seq-v6/MAT-005.i) (`muls.l` + `add`/`addx`) | **32-Bit Fixed-Point** (`>>32`, bit-exakt 64-Bit) | **322,0 Takte** | — | 191.300 / 63.500 | 2,66× | 1,00× |
| [`MAT-003`](seq/MAT-003.i) (FPU entrollt) | **32-Bit IEEE Float** | **184,0 Takte** | **184,0 Takte** | 302.900 / 500 | 4,66× | 1,75× |
| [`MAT-004`](seq-v6/MAT-004.i) (**Neue `MAAC.L` Dual-ACC**) | **32-Bit Fixed-Point** (`Q32`/`Q31` oder `Q16.16 × Q2.30`) | **148,0 Takte** | *(nur Core ≥12900)* | 152.600 / 8.500 | **5,79×** | **2,18×** *(1,24× vs. FPU)* |
| [`FIX-003`](seq/FIX-003.i) (AMMX SIMD `pmulh`+`paddw`) | **16-Bit Fixed-Point** (4×16-Bit parallel) | **57,0 Takte** | **54,0 Takte** | 54.500 / 500 | **15,03×** | **5,65×** |

---

## 2. Skalierung über Matrixgrößen (2×2, 3×3, 4×4 — live auf A6000 Core 12900)

| Größe | FPU Float (`MAT-001..003`) | `IEP1` / `IEP2` (FPU) | AMMX 16-Bit (`FIX-001..003`) | `IEP1` / `IEP2` (AMMX) | Speedup AMMX vs. FPU |
|:---:|---:|---:|---:|---:|---:|
| **2×2** | **28,0 Takte** ([`MAT-001`](seq/MAT-001.i)) | 46.900 / 500 | **17,0 Takte** ([`FIX-001`](seq/FIX-001.i)) | 14.500 / 500 | **1,65×** |
| **3×3** | **86,9 Takte** ([`MAT-002`](seq/MAT-002.i)) | 133.900 / 500 | **34,0 Takte** ([`FIX-002`](seq/FIX-002.i)) | 31.500 / 500 | **2,56×** |
| **4×4** | **184,0 Takte** ([`MAT-003`](seq/MAT-003.i)) | 302.900 / 500 | **57,0 Takte** ([`FIX-003`](seq/FIX-003.i)) | 54.500 / 500 | **3,23×** |

*(Alle A6000-Messungen liefen über 100 Messdurchläufe; bei entrollten Sequenzen durchweg `MIN == MAX == AVG`.)*

---

## 3. Hardware-Erkenntnisse & Einsatzempfehlung

1. **AMMX 16-Bit (`FIX-001`..`FIX-003` — `17` / `34` / `57` Takte):**
   - **15,03× schneller** als GCC `-O2` Float auf dem A6000 — unschlagbar, wenn 16-Bit-Genauigkeit ausreicht (2D-Rotationen, Farben, kurze Vektoren, Audio-Bänder).
2. **Neue `MAAC.L` (`MAT-004` — `148` Takte für 4×4):**
   - **5,79× schneller** als GCC `-O2` Float, **2,18× schneller als `muls.l` (`>>32`)** und **20 % schneller als entrollte 32-Bit-FPU (`184` Takte)**.
   - Ideal für Q31/Q32 oder `Q16.16 × Q2.30`.
   - Hardware-Modi auf Core 12900 verifiziert: `bits[3:2]=0/2` (`>>32`), `bits[3:2]=1` (`>>31` Scale-Up), `bits[3:2]=3` (`>>33` Scale-Down); 48-Bit-Akkumulator (max. `±1` LSB Differenz bei vollen 32-Bit-Zufallszahlen).
3. **FPU 32-Bit Float (`MAT-003` — `184` Takte):**
   - **4,66× schneller** als GCC `-O2` (und **2,95× schneller** als die 2-Schleifen-FPU-Baseline `543,6`). Beste Wahl für beliebige Dynamikbereiche, Matrix-Inversionen oder ältere Cores vor Core 12900.
4. **Klassisch `MULS.L` 16.16 (`MAT-006` — `354` Takte):**
   - Nötig, wenn **unskaliertes `16.16 × 16.16 → 16.16`** (Bits `[47:16]`) exakt ohne FPU berechnet werden muss.

---

## 4. A6000 Rohlogs (`log-v6/`)

- [`MAT-GCC_a6000.log`](log-v6/MAT-GCC_a6000.log) | [`MAT-FPU0_a6000.log`](log-v6/MAT-FPU0_a6000.log)
- [`MAT-001_a6000.log`](log-v6/MAT-001_a6000.log) | [`MAT-002_a6000.log`](log-v6/MAT-002_a6000.log) | [`MAT-003_a6000.log`](log-v6/MAT-003_a6000.log)
- [`MAT-004_a6000.log`](log-v6/MAT-004_a6000.log) | [`MAT-005_a6000.log`](log-v6/MAT-005_a6000.log) | [`MAT-006_a6000.log`](log-v6/MAT-006_a6000.log)
- [`FIX-001_a6000.log`](log-v6/FIX-001_a6000.log) | [`FIX-002_a6000.log`](log-v6/FIX-002_a6000.log) | [`FIX-003_a6000.log`](log-v6/FIX-003_a6000.log)

---

## 5. Verschränkung auf dem A6000 (Core 12900): AMMX + `MAAC.L` / `MULS.L` / `FPU`

Test mit je zwei parallelen 2×2-Matrizen (nacheinander vs. instruktionsweise verschränkt):

| Kombination | Modus | Loop-Takte (`SUMMARY` Min / Avg) | `PERF` CCC | `IEP1` (Pipe 1) | `IEP2` (Pipe 2) | Gewinn durch Verschränkung |
|:---|:---|---:|---:|---:|---:|:---|
| **AMMX + `MAAC.L`** | Nacheinander | 57,5 / 58,8 | 56.264 | 46.500 | 2.500 | — |
| **AMMX + `MAAC.L`** | **Verschränkt** | **49,5 / 50,7** | **48.510** | **38.500** | **8.500** | **-13,9 % Takte (+3,4× Pipe 2)** |
| **AMMX + `MULS.L`** | Nacheinander | 168,4 / 181,8 | 156.409 | 39.400 | 7.500 | — |
| **AMMX + `MULS.L`** | **Verschränkt** | **145,0 / 154,6** | **132.492** | **38.500** | **8.500** | **-13,9 % Takte** |
| **2× AMMX (`E0..E7` + `E8..E15`)** | Nacheinander | **139,7 / 148,1** | 127.641 | 30.400 | 500 | — |
| **2× AMMX (`E0..E7` + `E8..E15`)** | Verschränkt | 140,4 / 153,5 | 109.628 | 30.400 | 500 | 0 % (reine Pipe-1-Konkurrenz) |
| **FPU + AMMX** | Nacheinander vs. Verschränkt | **140,4** vs. 155,3 | 127.771 vs. 146.294 | 62.900 / 62.600 | 500 / 500 | **-10,6 % langsamer** |
| **FPU + `MULS.L`** | Nacheinander vs. Verschränkt | **201,7** vs. 336,1 | 177.671 vs. 160.004 | 71.900 / 66.700 | 7.500 / 12.500 | **-66 % langsamer** (Ressourcen-Stall) |
| **3-Wege: AMMX + `MAAC.L` + `MULS.L`** | Nacheinander | 158,9 / 170,5 | 111.427 | 69.500 | 7.500 | — |
| **3-Wege: AMMX + `MAAC.L` + `MULS.L`** | **Verschränkt** | **150,3 / 159,1** | **99.047** | **57.500** | **12.500** | **-6,7 % Loop (-11,1 % PERF)** |

### Fazit zur Verschränkung
- **Gewinner: `AMMX` + `MAAC.L` verschränkt (`49,5 Takte` für beide Matrizen zusammen!)**  
  Da AMMX (`E`-Register) und `MAAC.L` (`D`-Register + `ACC0/ACC1`) auf völlig getrennten Registersätzen arbeiten, paart Pipe 2 (Bruno) die Integer-Loads/`lea` von `MAAC.L` mit den AMMX-Befehlen auf Pipe 1 (`IEP2` steigt von `2.500` auf `8.500`), während beide Recheneinheiten latenzfrei überlappen.
- **Verlierer: `FPU + AMMX` und `FPU + MULS.L`** — diese sollten auf dem 68080 immer sauber getrennt (nacheinander) ausgeführt werden.

---

## 6. 3×3 & 4×4 `AMMX + MAAC.L` sowie konstante 4×4 Transformationsmatrix (A6000 Core 12900)

### A. 3×3 und 4×4 `AMMX + MAAC.L` (nacheinander vs. verschränkt)

| Test | Modus | Takte (`SUMMARY`) | `IEP1` / `IEP2` | Ersparnis |
|:---|:---|---:|---:|:---|
| **3×3 `MAAC.L` alleine** | Einzel-MatMul | **84,0 Takte** *(vs. 86,9 FPU)* | 84.600 / 6.500 | **-2,9 Takte vs. FPU** |
| **3×3 `AMMX + MAAC.L`** | Nacheinander (`34,0 + 84,0`) | 118,0 Takte | 116.100 / 7.000 | — |
| **3×3 `AMMX + MAAC.L`** | **Verschränkt** | **111,0 Takte** | **109.500 / 12.500** | **-7,0 Takte (-5,9 %)** |
| **4×4 `AMMX + MAAC.L`** | Nacheinander (`57,0 + 148,0`) | 205,0 Takte | 207.100 / 9.000 | — |
| **4×4 `AMMX + MAAC.L`** | **Verschränkt** | **192,0 Takte** | **196.500 / 12.500** | **-13,0 Takte (-6,3 %)** |

### B. Typischer 3D-Fall: Konstante 4×4 Transformationsmatrix × 4 Vektoren

| Methode | Format | Takte für 4 Vektoren | **Takte pro 4D-Vektor** | `IEP1` / `IEP2` | Hinweis |
|:---|:---|---:|---:|---:|:---|
| **AMMX 16-Bit** ($M$ fest in `E0..E3`) | 16-Bit Fixed | **57,0 Takte** (`PERF`) | **14,25 Takte** | 54.500 / 500 | `E0..E3` bleiben geladen, 0 Matrix-Reloads |
| **`MAAC.L` 32-Bit** (2 Vektoren in `ACC0/1`) | 32-Bit Fixed | **163,0 Takte** | **40,75 Takte** | 160.500 / 3.600 | Jeder Matrix-Wert 1× je Vektorpaar geladen |
| **FPU 32-Bit Float** ([`MAT-003`](seq/MAT-003.i)) | 32-Bit Float | **184,0 Takte** *(inkl. Load)* | **46,00 Takte** *(~42 ohne Load)* | 302.900 / 500 | Bei fester Matrix in `E0..E15` ~16 Takte weniger |

---

## 7. Skalarprodukt (4D Dot-Product) & Kreuzprodukt (3D Cross-Product) auf A6000 (Core 12900)

| Operation | Methode | Format | **Takte (A6000)** | `IEP1` / `IEP2` | Speedup vs. FPU |
|:---|:---|:---|---:|---:|---:|
| **4D-Skalarprodukt** | FPU Float (`4×fmul` + `3×fadd`) | 32-Bit Float | **25,9 Takte** | 10.500 / 500 | 1,00× |
| **4D-Skalarprodukt** | **`MAAC.L`** (`4×maac` → `ACC0`) | 32-Bit Fixed | **17,0 Takte** | 14.500 / 500 | **1,52× (-34 %)** |
| **4D-Skalarprodukt** | **AMMX SIMD** (`pmulh` + `vperm`/`paddw`) | 16-Bit Fixed | **12,0 Takte** | 7.500 / 500 | **2,16×** |
| **3D-Kreuzprodukt** | **`MAAC.L` + `MSAC.L`** (`ACC0` & `ACC1`) | 32-Bit Fixed | **30,0 Takte** | 28.600 / 1.500 | 0,80× |
| **3D-Kreuzprodukt** | FPU Float (`6×fmul` + `3×fsub`) | 32-Bit Float | **23,9 Takte** | 31.900 / 500 | 1,00× |
| **3D-Kreuzprodukt** | **AMMX SIMD** (`vperm` + `2×pmulh` + `psubw`) | 16-Bit Fixed | **11,0 Takte** | 8.500 / 500 | **2,17×** |

- **Skalarprodukt-Sieger (32-Bit):** **`MAAC.L` (`17,0 Takte`)** ist **34 % schneller** als die FPU (`25,9`), weil die 4 Multiplikationen direkt in `ACC0` aufsummieren ohne FPU-Add-Latenzkette.
- **Kreuzprodukt-Sieger (32-Bit):** **FPU (`23,9 Takte`)** schlägt `MAAC/MSAC` (`30,0`), da die FPU alle 6 Produkte + 3 Subtraktionen ohne `ACC`-Auslese-Zwischenschritt überlappt.
- **Gesamtsieger (16-Bit):** **AMMX SIMD** (`12,0 Takte` Dot / **`11,0 Takte` Cross**), da alle 3 Kreuzprodukt-Komponenten gleichzeitig in 4 Lanes berechnet werden.

