# 68080 Best-Practice-Datenbank & Performance-Archiv

[Core 11350 · BFLYW und 154 Vektortests](v7/migration/VECTORS.md)

[Core 11350 · weitere 18 C-Prüfungen und 72 Messläufe](v7/migration/scalar18.md)

[Core 11350 · 46 C-Gegenproben und 188 v7-Messläufe](v7/migration/11350-20270102.md)

[Core-Wechsel, v7-Katalog und getrennte Hardwarefreigaben](v7/migration/CORE-CHANGE.md)

**Aktuell:** [V7 ×1 für einzeln geprüfte Sequenzen, V5 als historischer Vergleich](v7/migration/README.md)

[Harness v7, korrigierte Kontrollen und C-Vergleich auf Core 11350](v7/README.md)

[Hardwarevergleich v5/v6 auf Core 11350 und Grenzen der PERF-Zähler](tests/harness-comparison/README.md)

[V4 Core 11350 – FFT-901 bis FFT-903, PADDW/PSUBW und isolierter BFLYW-Nachtest](tests/butterfly/README.md)

[A6000 ADPCM auf Core 12900 – MEM-978 und MEM-979](47-a6000-adpcm.md)

Kuratierte, quellenbelegte und auf echter Hardware gemessene Optimierungsmuster für den Apollo-Core **68080** (Vampire V4) – mit dem historischen **Harness v5**, das jeden Eintrag mit vasm baut, unter `Forbid()` 100-mal misst (nach 100 Warmup-Läufen) und die Rohdaten über stdout, SAGA und die direkte UART (`SERDAT`/`SERPER`, 115200 8N1) ausgibt.

> **Serielle Verbindung ist optional.** Kanonisch sind die Dateilogs unter
> `Ram Disk:LOGS/<ID>.runNN.log`; die UART ist nur ein zweiter Diagnosekanal.
> Der externe 770-Log-Test lief ohne serielle Verbindung.
>
> **Kanonischer Mess- und Hardware-Stand:**
> - **Core-Version:** **Apollo 68080 Core 11350** (Vampire V4 Standalone @ **92 MHz**; PCR 1088/1, VCoreRev 0).
> - **Kanonisches Einzeltest-Harness:** **Harness v5** (harness-v5.asm) für 100 isolierte Einzelmessungen.
> - **Kanonisches Hochpräzisions-Harness:** **Harness v6** (harness-v6.asm) mit 10-fach unrolled innerer Schleife (amortisiert movec-Serialisierung auf 0,5 Zyklen; 100% vorzeichenstabile Netto-Zyklen; vollständige Suiten in [suites_v6/](cores/core-11350/suites_v6/)).
> - **Zähler-Vollständigkeit:** Jedes Log erfasst den **Clock Cycle Counter (CCC)** sowie die **Instruction Execution Pipeline Slots (IEP1, IEP2, IEP3)** zur genauen Analyse der internen Doppel-Pipeline-Auslastung.
> - **Multi-Core-Architektur:** Messungen sind modular nach Cores strukturiert in [`cores/`](cores/). Aktuell validiert: [`cores/core-11350/`](cores/core-11350/).
> - **Validierung:** 100% aller Einträge wurden auf echter Hardware verifiziert und durch `tools/check_log.py` validiert (`FILESTAT;1;0`).

---

> **Neu hier oder eine fremde KI?** Der vollständige Einstieg, die Regeln für Beiträge ohne V4-Hardware und die Checkliste stehen in [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Die Community- & KI-Challenge: *„Beat Our Cycle Counts!“*

Wir fordern jeden Entwickler, Apollo-Experten und jede Programmier-KI heraus:
> **Kannst du unsere Implementierungen auf der Apollo 68080 schlagen?**  
> Finde eine schnellere Sequenz oder teste die Suite auf deinem eigenen Apollo-Core!

### Regeln der Challenge:
1. **Bit-Exakte Parität (diff = 0):** Mathematisch identische Ergebnisse gegen verifizierte C-Referenz.
2. **Echte Hardware-Messung:** Unter `Forbid()` auf echter Vampire (kein Emulator) mit 100 Warmup- und 100 Test-Läufen.
3. **Reproduzierbarkeit & Logs:** Bereitstellung von `seq/<ID>.i` und des Rohdaten-Logs mit `BASELINE`, `RES` und `PERF`-Zählern.
4. **Multi-Core Aufruf:** Besitzt du einen anderen Core (z. B. Core 11900, Core x89, Vampire V2 oder V4+)? Erstelle ein Verzeichnis `cores/core-<ID>-<REV>/`, lasse die Testsuite laufen und vergleiche die Zyklen und Pipe-Slots!

Details und Einreichungsanleitung stehen in [`cores/README.md`](cores/README.md).
Für fremde Hardware ist eine **Core-Identität** Pflicht: `ApolloControl CORE`,
PCR, VCoreRev, Takt und OS als `CORE-INFO.md` plus `CORE-IDENTITY.txt` im
jeweiligen `cores/core-<ApolloCore>/` ablegen. Die `CORE;…`-Zeile im Log ist
nur die PCR, nicht die Apollo-Core-Buildnummer. Vorlage:
[`templates/CORE-INFO.md`](templates/CORE-INFO.md).

---

## Inhalt

| Datei | Kategorie | Einträge & Fokus |
|---|---|---|
| [`01-fusing.md`](01-fusing.md) | Instruction Fusing | 5 (3-Operanden ALU-Fusion, Quad-Clear) |
| [`02-bonding.md`](02-bonding.md) | Instruction Bonding / Superscalar | 5 (Duale Integer-Pipes 0 & 1, Parallel-ALU) |
| [`03-ammx.md`](03-ammx.md) | AMMX (64-Bit-SIMD) | 11 (PADD, PMULH, VPERM, PACKUSWB, PAVGB, BFLYW-Status) |
| [`04-register.md`](04-register.md) | Registermodell & Allokation | 5 (E-Register, Adressarithmetik, 64-Bit Transfers) |
| [`05-timing.md`](05-timing.md) | Instruktions-Timing & Fallstricke | 5 (Shift vs. Div, LEA-Latenzen, MOVEM-Effizienz) |
| [`06-memory.md`](06-memory.md) | 64-Bit-Speicherbus, Prefetch, Cache | 5 (Quad-Alignment, TOUCH-Vorlauf, Bursts) |
| [`07-patterns.md`](07-patterns.md) | Übergreifende Idiome | 5 (Branchless Blend, 32-Byte-Burst-Kopieren) |
| [`08-antipatterns.md`](08-antipatterns.md) | Was den 68080 bremst | 7 (NOP-Bremsen, 060-Scheduling, Loop-Unrolling) |
| [`09-harness.md`](09-harness.md) | Mess-Harness: Aufbau, Build, Fallstricke | – (Harness v5 Aufbau, CCC-Zähler, Jitter-Prävention) |
| [`12-matrix.md`](12-matrix.md) | Matrix-Multiplikation (FPU Float & AMMX Fixed) | 6 (2x2, 3x3, 4x4 Matrizen in Float & AMMX SIMD) |
| [`13-fft.md`](13-fft.md) | Fast Fourier Transform (FPU Float & AMMX Fixed) | 6 (Radix-2 Schmetterlinge, Bit-Reversal, SIMD) |
| [`14-dct.md`](14-dct.md) | Discrete Cosine Transform (1D & 2D Float FPU & AMMX SIMD) | 8 (1D/2D DCT, Loeffler-Kern, Transposition, Quantisierung) |
| [`15-mdct.md`](15-mdct.md) | Audio MDCT / IMDCT Engine (MP3 / AAC / Vorbis) | 1 (18-Sample 50% Overlap-Add Kernel in 1.00 Takt/Sample) |
| [`16-jpeg.md`](16-jpeg.md) | JPEG End-to-End Decoding Pipeline | 1 (Fused Transpose + Level-Shift + PACKUSWB Direct Store) |
| [`17-mpeg.md`](17-mpeg.md) | MPEG-1/2 Video Motion Compensation & Fused Residual IDCT | 1 (Fused IDCT+MC, Sparse DC-Only, VCD in 52.7% CPU) |
| [`18-h264.md`](18-h264.md) | H.264 / AVC 4x4 Core IDCT, Hadamard & Fused MC | 1 (AMMX Hadamard in 27 Netto-Takten, Bit-Exact 4x4 IDCT) |
| [`19-sprite-blit.md`](19-sprite-blit.md) | 2D Sprite Blitting & 256-Bit Aligned Rectangle Copy / Tiling | 1 (BLT-001; zusätzlich separate Suite 84/84) |
| [`20-sprite-transparency.md`](20-sprite-transparency.md) | AMMX Transparent Sprite Blitting & PRM Store Variants | 1 (BLT-002: Color-Key + storeilm; Rawlogs) |
| [`21-sprite-alpha-pmula.md`](21-sprite-alpha-pmula.md) | Sprite-Alpha-Blending mit PMULA | 1 (BLT-003: premultiplied Alpha, 5 Takte MIN) |
| [`22-sprite-alpha-pmula-golden.md`](22-sprite-alpha-pmula-golden.md) | PMULA-Alpha-Golden-Test | – (Golden-Test, kein Kanon-Eintrag) |
| [`23-rgb565-alpha.md`](23-rgb565-alpha.md) | RGB565-Alpha (exakter Skalar-Test) | – (Golden-Test, kein Kanon-Eintrag) |
| [`24-pmula-unroll-256.md`](24-pmula-unroll-256.md) | PMULA 4×/Memory-VEA + 256×256-Alpha | 2 (BLT-004/005; Projektbenchmark separat) |
| [`25-pmula-fullhd.md`](25-pmula-fullhd.md) | PMULA Full-HD-Alpha + Load-Einsparung | – (Projektbenchmark, kein Kanon-Eintrag) |
| [`26-coding-guidelines.md`](26-coding-guidelines.md) | Simply 68080 Coding Guidelines | – (Architekturregeln, Ausführungseinheiten, 9 goldene Regeln) |
| [`27-hurrican-blitting.md`](27-hurrican-blitting.md) | Hurrican AMMX Blitting & Shading Suite | – (Projektbenchmark: Tail-Store, Flashlight 3/8, MSCALE; Harness v5) |
| [30-memory-string-sorting.md](30-memory-string-sorting.md) | Memory, String & Sorting AMMX Suiten | 21 (MEM, STR, SRT Suiten unter Harness v5 & v6) |
| [31-branchless-bst.md](31-branchless-bst.md) | Branchless Binary Search Trees & Eytzinger | 6 (BST-001..006: 3× Speedup via flache Array-Bäume) |
| [32-harness-v6-and-bfly.md](32-harness-v6-and-bfly.md) | Harness v6 & AMMX Butterfly Benchmarks | 6 (BFLY-001..006: bflyw/bflyb 2.6 Cyc, Memory-VEA Folding) |
| [33-nop-calibration-and-pipelines.md](33-nop-calibration-and-pipelines.md) | NOP-Kalibrierung (1-9 NOPs) & Pipe 1-3 | 9 (NOP-001..009: 6.0 Cyc/NOP Lineare Hardware-Barriere) |
| [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) | Gesamtreferenz Harness v6 (10x Loop) | Alle Suiten verifiziert (MEM MByte/s, STR, SRT, DWT, DCT, FFT, BLT) |

Alle Messungen und Detail-Logs sind verlinkt in [`cores/core-11350/`](cores/core-11350/).
Der alphabetische Index aller Sequenzen steht in [`index.md`](index.md).
2.0d/2.0f-Reproduzierbarkeit: [`REPRODUCIBILITY-2.0f.md`](REPRODUCIBILITY-2.0f.md).

## Quellenhierarchie

1. **Apollo 68080 Programmer's Reference Manual (PRM)**, Stand Juni 2026,
   insbesondere S. 29 (MOVEC/CCC), S. 42–77 (AMMX), S. 83–90
   (Superscalar/Fusing/Timing/Optimizing), S. 92 (Spezifikationen).
   <http://www.apollo-core.com/documentation/AC68080PRM.pdf>
2. **Offizielle Apollo-Wiki-Seiten** (Original-URLs sind heute nicht mehr
   erreichbar; die zitierten Fassungen liegen im Internet Archive):
   - Instruction Fusing:
     <https://web.archive.org/web/20200925054412/https://wiki.apollo-accelerators.com/doku.php/apollo_core:fusing>
   - Instruction Bonding:
     <https://web.archive.org/web/20200925062239/https://wiki.apollo-accelerators.com/doku.php/apollo_core:bonding>
   - Superscalar:
     <https://web.archive.org/web/20200925071951/https://wiki.apollo-accelerators.com/doku.php/apollo_core:superscalar>
3. **Verifizierter Open-Source-68080-Code**:
   Henryk Richters `blitapollo.asm` (libSDL12_Amiga68k), u. a. mit
   `load`/`store`/`vperm`/`pack3216` und der Begründung „less strain on the
   write buffers due to 64 Bit transfers“:
   <https://github.com/HenrykRichter/libSDL12_Amiga68k/blob/master/video/apollo/blitapollo.asm>
4. **Werkzeug- und Registerbelege**:
   - vasm M68k-Backend (getestet: vasm 2.0d, 1.8c), 68080/AMMX-Support.
   - MOVEC-Registerliste (CCC = `$809`):
     <http://adevnoo.wikidot.com/movec-080>
   - Apollo-Instruktionsübersicht:
     <http://www.apollo-core.com/instructions.html>

## Status-Legende

| Status | Bedeutung |
|---|---|
| `VERIFIZIERT (gemessen)` | Ein vollständiges Log `measurements/v5-files/<ID>.runNN.log` mit `BEGIN`, `FILESTAT`, `CORE`, `BASELINE`, 100×`RES`, `SUMMARY`, `PERF`, `END` liegt vor und wurde mit diesem Harness erzeugt. |
| `VERIFIZIERT (Literatur)` | Der Mechanismus ist im PRM bzw. in einer offiziellen Apollo-Quelle belegt; die Sequenz baut mit vasm. **Kein** Hardware-Messwert. |
| `UNVERIFIZIERT (nicht gemessen)` | Wie oben, aber ohne Hardwarelauf. Für künftige neue Einträge; der aktuelle Korpus ist vollständig gemessen. |
| `gemessen` | Kurzform für `VERIFIZIERT (gemessen)` in `index.md`. |
| `NICHT ZULÄSSIG (Guard)` | Sequenz berührt `d5`, `d6`, `d7`, `a5`, `a6` oder `a7`; `check_sequences.py` lehnt sie ab, es entsteht kein Eintrag. |

Jeder Eintrag trennt deshalb sauber:

- **Status** – Messstatus,
- **Beleg** – Literaturquelle,
- **Messergebnis** – Rohdaten aus `measurements/v5-files/<ID>.runNN.log` (770/770 vorhanden),
- **Literaturwert** – was PRM/Wiki aussagen (kein Messwert).

## Schnellstart

> **ApolloExplorer:** aktuelle Version verwenden (getestet: **1.4.0**).
> Alte ASH-Versionen können `C:Execute`/`RUN-ALL` nicht starten.


Toolchain und vasm: [`TOOLCHAIN.md`](TOOLCHAIN.md). Entry-/Sequence-Vorlagen: [`templates/`](templates/). Maschinenlesbares Manifest: [`entries.yaml`](entries.yaml). Externer V4-Ablauf: [`EXTERNAL-V4.md`](EXTERNAL-V4.md).

Der Zugriff auf die V4 (Windows-ACP, IP, Pfad-Syntax, Troubleshooting) steht
in [`V4-ACCESS.md`](V4-ACCESS.md). Das Linux-ACP aus WSL erreicht die V4
wegen des WSL-NAT nicht.

```bash
cd 68080-db

# 1. v5 bauen
HARNESS=harness-v5.asm BUILD_DIR=build-v5 BIN_DIR=bin-v5 ./tools/build_all.sh

# 2. Auf der Vampire starten, z. B. bin-v5/FUS-001, und auf dem PC mitschneiden
#    Linux:
python3 -m pip install -r tools/requirements.txt
python3 tools/serial_capture.py --port /dev/ttyUSB0 --baud 115200 --out measurements/v5-serial
#    Windows (getesteter Fall, CH340 an COM9):
#    python tools/serial_capture.py --port COM9 --baud 115200 --out measurements/v5-serial

# 3. Log validieren (100 RES-Zeilen, SUMMARY konsistent)
python3 tools/check_log.py measurements/v5-files/FUS-001.run01.log
```

### 10×-Lauf (v5)

```bash
# Alle Binaries + RUN-ALL auf die V4 kopieren
for f in bin-v5/*; do ../Projects/ApolloExplorer/acp/acp "$f" "$AMIGAHOST:Ram Disk/"; done
../Projects/ApolloExplorer/acp/acp RUN-ALL "$AMIGAHOST:Ram Disk/"

# Auf der V4:  Execute "Ram Disk:RUN-ALL"
#   -> 77 Eintraege x 10 Laeufe, Dateilogs in Ram Disk:LOGS/<ID>.runNN.log

# Seriell mitschneiden (zweiter, unabhaengiger Kanal)
python3 tools/serial_capture.py --port /dev/ttyUSB0 --baud 115200 --out measurements/v5-serial

# V4-Dateilogs herunterladen und mit dem Serial-Mitschnitt vergleichen
AMIGAHOST=apollo ./tools/download_logs.sh measurements/v5-files
python3 tools/repeat_report.py measurements/v5-files
```

Der Build braucht **keine NDK-Includes**: `harness-v5.asm` ist self-contained und
enthält die wenigen benötigten exec/dos/serial-Offsets mit Quellenangabe im
Kommentar. Dadurch ist der Vergleich aller Einträge methodisch identisch.
Das Harness setzt zu Beginn das Apollo-Bit (`ori #$800,sr`), damit die
E-Register als Task-Zustand behandelt werden (PRM S. 8).

## Messprotokoll (Kurzfassung)

1. Init: `exec_base`, DOS-Output.
2. `Forbid()`.
3. **Warmup: 10 × 10 = 100 volle Messblöcke** in `cycle_buffer+4`; identischer
   Code wie die Messung (`MOVEC`, Sequenz, `MOVEC`, Sub, Store). Die Werte
   werden nicht ausgewertet.
4. Scratch-Register und Zeiger zurücksetzen (`init_scratch`).
5. Baseline: zwei `MOVEC CCC`-Reads, Delta → `cycle_buffer[0]`.
6. **10 × 10** Messläufe; pro Lauf `MOVEC d5`, Sequenz inline, `MOVEC d6`,
   `sub.l d5,d6`, `move.l d6,(a5)+`.
7. `Permit()`.
8. `calc_stats` über `cycle_buffer[1..100]`: MIN, MAX, SUM, AVG.
9. Ausgabe an stdout, `LOGS/<ID>.log` und die direkte UART
   (`SERDAT`/`SERPER`, 115200 8N1), **nach** `Permit()`. Nach `BEGIN` folgt
   die `CORE;…`-Zeile mit PCR-ID/Revision und optional `ENV:VCoreRev`.

**Referenzwert ist MIN**, nicht AVG: `Forbid()` verhindert Task-Wechsel, aber
keine Interrupts. AVG ist nur informativ. Die Baseline wird nach dem Warmup
gemessen, ist aber weiterhin einmalig; sie geht nicht in die Statistik ein.

## Register-Konvention

| Register | Rolle im Messblock | Sequenz darf es benutzen? |
|---|---|---|
| `d5` | MOVEC Startwert | **nein** |
| `d6` | MOVEC Stoppwert / Delta | **nein** |
| `d7` | äußerer Zähler (10) | **nein** |
| `a5` | Schreibzeiger `cycle_buffer` | **nein** |
| `a6` | `exec_base` | **nein** |
| `a7` | Stack | **nein** |
| `d0`–`d4` | Scratch | ja |
| `a0`–`a4` | Scratch | ja |
| `e0`–`e23` | AMMX-Scratch | ja (nur AMMX/E-fähige Befehle) |

Der Guard prüft die Sequenzen statisch. Ein Verstoß ist ein Build-Fehler, kein
„UNVERIFIZIERT“-Eintrag.

## Werkzeuge

| Werkzeug | Zweck |
|---|---|
| `tools/build_all.sh` | alle 77 Einträge mit vasm bauen |
| `tools/check_sequences.py` | Register-/Label-Guard für Sequenzen |
| `tools/serial_capture.py` | seriellen Strom mitschneiden; schreibt `<ID>.runNN.log` (kein Überschreiben bei Wiederholungen) |
| `tools/download_logs.sh` | V4-Dateilogs aus `Ram Disk:LOGS` per ACP herunterladen |
| `tools/repeat_report.py` | 10 Wiederholungen je Eintrag auswerten; optional V4- und Serial-Logs vergleichen |
| `tools/check_log.py` | Log-Format, `CORE`-Zeile und SUMMARY gegen RES prüfen |
| `tools/check_docs.py` | Doku-/Zähler-Konsistenz: 77 Entries, 770 Logs, Index, Links |
| `tools/check_manifest.py` | `entries.yaml` gegen seq/index/core-Logs prüfen |
| `RUN-ALL` | AmigaDOS-Batch: jedes der 77 Programme 10× (770 Läufe), Dateilog in `Ram Disk:LOGS` |
| `RUN-ALL-ONCE` | Einzellauf aller 77 Programme (für schnelle Tests) |

## Reproduzierbarkeit und Grenzen

- **Hardware:** Alle 77 Einträge wurden mit Harness v5 auf einer Vampire V4
  gemessen (10 × 100 Läufe, COM9, 115200 8N1). Die Streuung **über die 10
  Läufe** (Median, Stdabw., p95) steht in
  [`cores/core-11350/CYCLE-SUMMARY.md`](cores/core-11350/CYCLE-SUMMARY.md); sie sagt nichts über
  die Streuung zwischen Boots/Core-Revisionen.
- **Direkte UART statt `serial.device`:** Der getestete USB-Serial-Adapter
  hängt am SERDAT/SERPER-Pfad. `serial.device` lieferte keine Ausgabe; die
  direkte Registeransteuerung funktioniert (siehe
  `Projects/ApolloLib/ApolloCrossDev_Debug.c`).
- **Core-Revision beachten:** Das PRM (Juni 2026) beschreibt ab Core ~11350
  drei Pipes; ältere V4-Cores haben zwei. Die Wiki-Seiten von 2020 beschreiben
  SILVER2 (zwei Pipes). Einträge, die davon abhängen, sind markiert.
- **CCC-Breite** ist im PRM nicht dokumentiert. Das Harness rechnet mit
  32-Bit-Deltas; ein Überlauf über 2³² Takte ist bei diesen Sequenzen
  ausgeschlossen, aber nicht formal belegt.
- **AMMX-Verfügbarkeit:** Das Harness setzt einen 68080 mit AMMX voraus.
  Portabler Code prüft zur Laufzeit `_Apollo_AMMXon` (siehe `blitapollo.asm`).
- **68060-Vergleich:** Es wurden keine 68060-Messungen durchgeführt. Aussagen
  wie „auf dem 68060 wäre das langsamer“ sind in den Einträgen als
  Literatur/Mechanismus begründet, nicht als gemessene Differenz.

## Lizenz

- **Code, Harness, Sequenzen, Tools:** MIT → [`LICENSE`](LICENSE)
- **Doku, Tabellen, Messlogs, Summaries:** CC BY 4.0 → [`LICENSE-DOCS`](LICENSE-DOCS)
- **Third-Party-Ausnahmen und Attribution:** [`NOTICE`](NOTICE)

Die Lizenzierung gilt nur für `68080-db/`; `Projects/`, `Compilers/` und
`Docs/` bleiben unter ihren jeweiligen Bedingungen.

## Offene Punkte

1. Wiederholungsläufe über mehrere Boots/Core-Revisionen durchführen und
   die Streuung **zwischen** Läufen dokumentieren (die Streuung **innerhalb**
   eines Laufs steht bereits in `cores/core-11350/CYCLE-SUMMARY.md`).
2. Core-Revision, Firmware und Taktrate pro Log dokumentieren.
3. CCC-Breite und Überlaufverhalten experimentell prüfen.
4. 68060-Vergleichsmessungen mit identischen Sequenzen (separater Harness)
   ergänzen.
5. Prüfen, ob `TOUCH (An)` in neueren vasm-Versionen akzeptiert wird; aktuell
   wird die indexierte Form `(An,Xn.w)` verwendet.
6. AMMX-Laufzeitdetektion in den Harness aufnehmen, damit derselbe Build auf
   Nicht-AMMX-68080-Cores sauber abbricht statt undefiniert zu laufen.

- [10-adpcm.md](10-adpcm.md) – verifizierte ADPCM-4-Bit-Case-Study (gut/schlecht, Messwerte)

- [11-adpcm-candidates.md](11-adpcm-candidates.md) – ADPCM-Instruktionskandidaten, gemessen vs. geschätzt

- [37. AMMX-Wasser mit RGB565 auf Core 12900](37-water-ammx.md)

- [38. AMMX-Wasser mit TOUCH und Zeilenabstand](38-water-touch.md)

- [39. AMMX-Wasser mit wiederverwendeten Texturdaten](39-water-reuse.md)

- [40. MOVE16 und AMMX-Befehlsbreite auf Core 12900](40-ammx-128.md)

- [41. MOVE8, MOVE16 und MOVE32 auf Core 12900](41-move-family.md)

- [42. AMMX64 und vorgemischte Wassertexturen auf Core 12900](42-water-premix.md)

- [43. AMMX64 und geteilte Wasserstreifen auf Core 12900](43-water-strips.md)

- [45. Weiche Taschenlampe mit PMULA auf Core 12900](45-soft-lamp-pmula.md)

- [46. MP2 und MP3 auf dem A6000, Core 12900 – MEM-901 bis MEM-977, Q16-Fenster und Musiktest](46-a6000-audio.md)
