<!-- 68080-db markdown v1 -->
# 68080 Best Practices

**117 Wissens-IDs · 128 Fassungen**

Automatisch aus den [Einzelartikeln](knowledge/) erstellt. Änderungen dort pflegen. Dokumentierte Messwerte gelten für den jeweiligen Versuchsaufbau. Bei Konflikten haben die [Sicherheitsregeln](../AGENTS.md) Vorrang.

## Inhalt

- [Aktuelle Befunde](#gruppe-0) · 102

[AMMX](#fach-0-ammx) · [Audio](#fach-0-audio) · [EMAC](#fach-0-emac) · [FPU und Transformationen](#fach-0-fpu) · [Grafik](#fach-0-graphics) · [Speicher](#fach-0-memory) · [Pipeline](#fach-0-pipeline) · [Sicherheit und Messung](#fach-0-safety)

- [Offene Widersprüche](#gruppe-1) · 4

- [Entwürfe](#gruppe-2) · 11

- [Historische und ersetzte Fassungen](#gruppe-3) · 11

[Wiederherstellung](#wiederherstellung)

## Sicherheits- und Warnhinweise

- **Warnung** · [BP-AMX-009 v1](#bp-amx-009-v1) · PAVGB und die abweichende Zuordnung von AMX-009 (Core 11350 · v4-standalone) · Offene Widersprüche
- **Warnung** · [BP-AMX-011 v5](#bp-amx-011-v5) · BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5 (Core 11350 · v4-standalone) · Aktuelle Befunde
- **Warnung** · [BP-EMAC-147 v1](#bp-emac-147-v1) · ACC2 und ACC3 vor Verwendung prüfen (Core 12900 · v4-unicorn) · Entwürfe
- **Warnung** · [BP-FPU-105 v1](#bp-fpu-105-v1) · FFT-Schmetterlinge ohne BFLYW (Core 11350 · v4-standalone) · Aktuelle Befunde
- **Warnung** · [BP-GRAPHICS-109 v1](#bp-graphics-109-v1) · MPEG-Vollblock hat eine Fehlertoleranz (Core 11350 · v4-standalone) · Aktuelle Befunde
- **Warnung** · [BP-MEMORY-121 v1](#bp-memory-121-v1) · Negative Nettozeit bei STR-001 (Core 11350 · v4-standalone) · Offene Widersprüche
- **Warnung** · [BP-MEMORY-132 v1](#bp-memory-132-v1) · MOVE32 kopiert in den geprüften Formen 16 Bytes (Core 12900 · v4-unicorn) · Aktuelle Befunde
- **Warnung** · [BP-SAFETY-100 v4](#bp-safety-100-v4) · Harness v7 für validierte Sequenzen, v5 als historischer Vergleich (Übergreifend) · Aktuelle Befunde
- **Warnung** · [BP-SAFETY-101 v5](#bp-safety-101-v5) · Harness v5, v6 und v7 getrennt auswerten (Übergreifend) · Offene Widersprüche
- **Warnung** · [BP-SAFETY-129 v1](#bp-safety-129-v1) · W3-T16 braucht einen neuen Hardwarelauf (Core 12900 · v4-unicorn) · Offene Widersprüche
- **Warnung** · [BP-SAFETY-149 v1](#bp-safety-149-v1) · Skalierte Indizes in Huffman und Dequant prüfen (Core 12900 · v4-unicorn) · Entwürfe
- **Warnung** · [BP-SAFETY-152 v1](#bp-safety-152-v1) · E-Register über Taskwechsel schützen (Core 12900 · v4-unicorn · os-friendly · A6000-Testumgebung der Kapitel 46 und 47) · Aktuelle Befunde
- **Warnung** · [BP-SAFETY-153 v1](#bp-safety-153-v1) · Nullwerte der PMU richtig lesen (Übergreifend) · Aktuelle Befunde
- **Warnung** · [BP-SAFETY-156 v1](#bp-safety-156-v1) · C und AMMX getrennt übersetzen (Übergreifend) · Aktuelle Befunde
- **Warnung** · [BP-SAFETY-157 v1](#bp-safety-157-v1) · V4 und A6000 vor dem Test unterscheiden (Core 12900 · v4-unicorn) · Aktuelle Befunde

<a id="gruppe-0"></a>

## Aktuelle Befunde

<a id="fach-0-ammx"></a>

### AMMX

<a id="bp-ammx-120-v1"></a>

#### Wavelet-Schleifen getrennt entrollen

[BP-AMMX-120 v1](knowledge/ammx/bp-ammx-120-v1.md) · **Core 11350 · v4-standalone · documented**

DWT-011 verschlechtert Haar von 1,00 auf 1,25 Takte je Sample. Beim CDF-5/3-Lifting sinkt der Wert mit DWT-012 leicht von etwa 2,12 auf 2,06. Für 2D-Haar zusätzlich den Zeilenabstand festhalten.

Quellen · [29-wavelet-dwt.md](29-wavelet-dwt.md) · [cores/core-11350/suites/dwt_opt_logs/DWT-011.run01.log](cores/core-11350/suites/dwt_opt_logs/DWT-011.run01.log) · [cores/core-11350/suites/dwt_opt_logs/DWT-012.run01.log](cores/core-11350/suites/dwt_opt_logs/DWT-012.run01.log)

<a id="bp-ammx-131-v1"></a>

#### PAVGB und PADDUSB ändern acht Bytes

[BP-AMMX-131 v1](knowledge/ammx/bp-ammx-131-v1.md) · **Core 12900 · v4-unicorn · documented**

Das Ziel E4 änderte sich, E5 blieb erhalten. Postinkrement betrug acht Bytes. Das Suffix .q erzeugte dieselben Maschinenwörter. Zwei getrennte Hälften lieferten in jeweils 1.024 Fällen korrekte 16 Bytes. Für PMULA und PMULL/MULLW hält die bisherige Hurrican-Sammlung ebenfalls 64 Bit je geprüfter Codierung fest. MOVE16 belegt nur die Transferbreite.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [40-ammx-128.md](40-ammx-128.md) · [log-v6/V128-DUAL.run01.log](log-v6/V128-DUAL.run01.log) · [KNOWLEDGE-MAP.md](KNOWLEDGE-MAP.md)

<a id="bp-ammx-155-v1"></a>

#### Farben der Decoder-Tabelle einordnen

[BP-AMMX-155 v1](knowledge/ammx/bp-ammx-155-v1.md) · **Core 12900 · v4-unicorn · documented**

Nach der lokalen Legende schließt Rot in Spalte 128 die entsprechende Breite aus. Rot markiert sind SPLATB, SPLATW, SPLATL, PACKPIX, PAND, POR, PEOR, PANDN, MULA, C2P, BSEL und LSR.Q. Ein leeres Feld belegt keine Unterstützung. Für jede Codierung unterschiedliche Muster in beiden Hälften verwenden, Zeigeränderung, Nachbarregister und Schutzbytes prüfen. Die Tabelle und Firmware verbleiben lokal.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

Quellen · [40-ammx-128.md](40-ammx-128.md) · [41-move-family.md](41-move-family.md) · [KNOWLEDGE-MAP.md](KNOWLEDGE-MAP.md)

<a id="bp-amx-001-v1"></a>

#### 64-Bit-LOAD/STORE statt zwei 32-Bit-Moves

[BP-AMX-001 v1](knowledge/ammx/bp-amx-001-v1.md) · **Core 11350 · v4-standalone · documented**

Ein LOAD/STORE-Paar bewegt acht Bytes. Zwei verschiedene 32-Bit-Muster pro Block und Schutzbytes hinter dem Rest prüfen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-001.i](seq/AMX-001.i) · [cores/core-11350/logs/AMX-001.run01.log](cores/core-11350/logs/AMX-001.run01.log)

<a id="bp-amx-002-v1"></a>

#### Acht Byte-Additionen mit PADDB

[BP-AMX-002 v1](knowledge/ammx/bp-amx-002-v1.md) · **Core 11350 · v4-standalone · documented**

PADDB addiert acht Bytepaare getrennt. Bei Überlauf wird das Ergebnis je Lane gekürzt. Für begrenzte Farbwerte zusätzlich PADDUSB vergleichen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-002.i](seq/AMX-002.i) · [cores/core-11350/logs/AMX-002.run01.log](cores/core-11350/logs/AMX-002.run01.log)

<a id="bp-amx-003-v1"></a>

#### Sättigende unsigned Byte-Adds mit PADDUSB

[BP-AMX-003 v1](knowledge/ammx/bp-amx-003-v1.md) · **Core 11350 · v4-standalone · documented**

PADDUSB begrenzt die Summe pro vorzeichenlosem Byte auf 255. Testfälle mit 254 + 1 und 255 + 1 unterscheiden Sättigung von Überlauf.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-003.i](seq/AMX-003.i) · [cores/core-11350/logs/AMX-003.run01.log](cores/core-11350/logs/AMX-003.run01.log)

<a id="bp-amx-004-v1"></a>

#### Branchless Byte-Auswahl mit PCMPGTB + BSEL

[BP-AMX-004 v1](knowledge/ammx/bp-amx-004-v1.md) · **Core 11350 · v4-standalone · documented**

PCMPGTB erzeugt die Maske für BSEL. Ein Test mit größeren, kleineren und gleichen Werten im selben Vektor deckt vertauschte Auswahloperanden auf.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-004.i](seq/AMX-004.i) · [cores/core-11350/logs/AMX-004.run01.log](cores/core-11350/logs/AMX-004.run01.log)

<a id="bp-amx-005-v1"></a>

#### Chunky-to-Planar mit C2P

[BP-AMX-005 v1](knowledge/ammx/bp-amx-005-v1.md) · **Core 11350 · v4-standalone · documented**

C2P ordnet Chunky-Pixel in Bitplanes um. Mit einzelnen gesetzten Bits zuerst Pixelreihenfolge und Planereihenfolge prüfen, danach die Stores für die Zielbreite messen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-005.i](seq/AMX-005.i) · [cores/core-11350/logs/AMX-005.run01.log](cores/core-11350/logs/AMX-005.run01.log)

<a id="bp-amx-006-v1"></a>

#### 32-Bit-ARGB zu RGB565 mit PACK3216

[BP-AMX-006 v1](knowledge/ammx/bp-amx-006-v1.md) · **Core 11350 · v4-standalone · documented**

PACK3216 reduziert die Kanalbreite auf 5/6/5 Bit. Die Referenz muss dieselbe Kanalreihenfolge und Quantisierung verwenden. Rot und Blau separat prüfen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-006.i](seq/AMX-006.i) · [cores/core-11350/logs/AMX-006.run01.log](cores/core-11350/logs/AMX-006.run01.log)

<a id="bp-amx-007-v1"></a>

#### Vier 16-Bit-Lane-Additionen mit PADDW

[BP-AMX-007 v1](knowledge/ammx/bp-amx-007-v1.md) · **Core 11350 · v4-standalone · documented**

PADDW verarbeitet vier 16-Bit-Paare. Ein Überlauf in einer Lane darf weder in die nächste Lane tragen noch als vorzeichenbehaftete Sättigung interpretiert werden.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-007.i](seq/AMX-007.i) · [cores/core-11350/logs/AMX-007.run01.log](cores/core-11350/logs/AMX-007.run01.log)

<a id="bp-amx-008-v1"></a>

#### 16-Bit-Lane-Max mit PCMPGTW + BSEL (gemessen)

[BP-AMX-008 v1](knowledge/ammx/bp-amx-008-v1.md) · **Core 11350 · v4-standalone · documented**

PCMPGTW und BSEL wählen für jedes Wort einen der beiden Eingangswerte. Vorzeichenbereich und Gleichheit gezielt gegen den skalaren Vergleich testen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-008.i](seq/AMX-008.i) · [cores/core-11350/logs/AMX-008.run01.log](cores/core-11350/logs/AMX-008.run01.log)

<a id="bp-amx-010-v1"></a>

#### Emulation von PACKSSWB (Signed Saturation Word-zu-Byte mit PACKUSWB + Bias-Trick)

[BP-AMX-010 v1](knowledge/ammx/bp-amx-010-v1.md) · **Core 11350 · v4-standalone · documented**

Beim Übergang auf PACKUSWB die Wortwerte um 128 verschieben und den Bias anschließend in den Bytes zurücknehmen. Mit 127 als Bias kippt +128 auf −128. Auch Wortüberlauf vor dem Packen prüfen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-010.i](seq/AMX-010.i) · [cores/core-11350/logs/AMX-010.run01.log](cores/core-11350/logs/AMX-010.run01.log)

<a id="bp-amx-011-v5"></a>

#### BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5

[BP-AMX-011 v5](knowledge/ammx/bp-amx-011-v5.md) · **Warnung · Core 11350 · v4-standalone · documented**

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 im User-Modus
bei gesetztem Apollo-Bit ($0800) und ABI-konformer Registerübergabe sind diese
vier BFLYW-Formen freigegeben (BP-AMX-011):

- `e1,e0,e2:e3` (`FE098A1D`)
- `e3,e2,e12:e13` (`FE4BA41D`)
- `e5,e0,e12:e13` (`FE4D841D`)
- `e5,e6,e12:e13` (`FE4DE41D`)

Opcode im Listing prüfen. Andere Registerbelegungen, Speicheroperanden und
andere Zielprofile bleiben gesperrt. Bei unklaren Voraussetzungen oder außerhalb
der Freigabe `paddw` und `psubw` verwenden. Der frühere Fehler `0x80000008`
ist weiterhin ungeklärt.

Die Sequenz AMX-011 emuliert PACKSSWB. Sie belegt keine BFLYW-Freigabe. Die Freigabe betrifft die Funktion. FFT-903 misst nur FE098A1D.

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

Am 02.01.2027 bestanden auch FFT-003, FFT-004 und FFT-006 mit diesen Opcodes jeweils 1024 Zustandsvergleiche mit C. Auf 11350 bei 92 MHz maßen wir für die vollständigen Sequenzen 17, 15 und 14 Rohtakte je Fenster in vier v7-Läufen. Die Freigabe ist auf die vier genannten Formen begrenzt.

Quellen · [v7/migration/VECTORS.md](v7/migration/VECTORS.md) · [v7/migration/vec7-results.md](v7/migration/vec7-results.md) · [tests/butterfly/exception/range-result.txt](tests/butterfly/exception/range-result.txt) · [tests/butterfly/README.md](tests/butterfly/README.md) · [tests/butterfly/exception/function.txt](tests/butterfly/exception/function.txt) · [measurements/v5-files/FFT-903.run01.log](measurements/v5-files/FFT-903.run01.log) · [03-ammx.md](03-ammx.md) · [13-fft.md](13-fft.md) · [32-harness-v6-and-bfly.md](32-harness-v6-and-bfly.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [seq/AMX-011.i](seq/AMX-011.i)

<a id="fach-0-audio"></a>

### Audio

<a id="bp-audio-102-v1"></a>

#### ADPCM nach Kanalmodus auswerten

[BP-AUDIO-102 v1](knowledge/audio/bp-audio-102-v1.md) · **Core 11350 · v4-standalone · documented**

Fresh15 benötigt im dokumentierten 4-Bit-Vergleich 784 Takte für Stereo gegenüber 1.546 in der Ausgangsfassung. M/S liegt bei 920, Mono bei 729. Für einen Vergleich dieselbe Blockgröße und denselben Kanalmodus verwenden.

Quellen · [10-adpcm.md](10-adpcm.md)

<a id="bp-audio-103-v1"></a>

#### MOVEX im Bitstrom von geschätzten Varianten trennen

[BP-AUDIO-103 v1](knowledge/audio/bp-audio-103-v1.md) · **Core 11350 · v4-standalone · documented**

Fresh15 liest vier Bytes mit Byte-Tausch per MOVEX.L. Die drei Einsätze je Block gehören zum getesteten Decoder. Eine mögliche VPERM-Entpackung braucht einen eigenen Golden-Test. Ein Ziel unter 700 Takten ist keine Messung.

Quellen · [11-adpcm-candidates.md](11-adpcm-candidates.md)

<a id="bp-audio-107-v1"></a>

#### Overlap-Add und vollständige IMDCT auseinanderhalten

[BP-AUDIO-107 v1](knowledge/audio/bp-audio-107-v1.md) · **Core 11350 · v4-standalone · documented**

DCT-009 meldet 23 Rohtakte und nach Abzug von fünf Takten 18 für 18 Samples. Die vollständige gefensterte IMDCT samt Überlappung benötigt laut Projektlauf 795 Takte. Vor einem Vergleich mit DCT-109 die Baseline vereinheitlichen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [15-mdct.md](15-mdct.md) · [28-corpus-optimizations.md](28-corpus-optimizations.md) · [seq/DCT-009.i](seq/DCT-009.i) · [cores/core-11350/logs/DCT-009.run01.log](cores/core-11350/logs/DCT-009.run01.log) · [cores/core-11350/suites/dsp_opt_logs/DCT-109.run01.log](cores/core-11350/suites/dsp_opt_logs/DCT-109.run01.log)

<a id="bp-audio-139-v1"></a>

#### Q14 beim Packen prüfen

[BP-AUDIO-139 v1](knowledge/audio/bp-audio-139-v1.md) · **Core 12900 · v4-unicorn · documented**

Für sechs Eingaben sinkt der Ausschnitt von 46 auf 19 Takte. Bei Verletzung der Q14-Grenzen muss der Decoder neu prüfen und packen. Die Häufigkeit des Rückfalls im Gesamttest berücksichtigen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-946.i](seq/MEM-946.i) · [measurements/v5-files/MEM-946.run01.log](measurements/v5-files/MEM-946.run01.log) · [seq/MEM-947.i](seq/MEM-947.i) · [measurements/v5-files/MEM-947.run01.log](measurements/v5-files/MEM-947.run01.log)

<a id="bp-audio-140-v1"></a>

#### Tap 0 in E16 bis E23 behalten

[BP-AUDIO-140 v1](knowledge/audio/bp-audio-140-v1.md) · **Core 12900 · v4-unicorn · documented**

Die Ringverteilung liefert die Werte bereits über VPERM. Der Ausschnitt sinkt von 55 auf 51 Takte trotz niedrigerem IPC. Zusätzliche Kopien würden den Vergleich verändern. Varianten mit Abstand zwei verloren im Gesamttest.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-958.i](seq/MEM-958.i) · [measurements/v5-files/MEM-958.run01.log](measurements/v5-files/MEM-958.run01.log) · [seq/MEM-959.i](seq/MEM-959.i) · [measurements/v5-files/MEM-959.run01.log](measurements/v5-files/MEM-959.run01.log)

<a id="bp-audio-141-v1"></a>

#### MP2-Tripel bei festen Adressen nachprüfen

[BP-AUDIO-141 v1](knowledge/audio/bp-audio-141-v1.md) · **Core 12900 · v4-unicorn · documented**

Der erste Kandidat gewann nur drei von fünf Paaren einer Reihenfolge. Bei kontrollierten Adressen gewann die 9-Bit-Tabelle zehn von zehn Paaren mit rund 1,9 Prozent weniger Zyklen. Der Volltest schließt das Nachfüllen des Bitpuffers ein.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-976.i](seq/MEM-976.i) · [measurements/v5-files/MEM-976.run01.log](measurements/v5-files/MEM-976.run01.log) · [seq/MEM-977.i](seq/MEM-977.i) · [measurements/v5-files/MEM-977.run01.log](measurements/v5-files/MEM-977.run01.log)

<a id="bp-audio-142-v1"></a>

#### ADPCM-Blöcke bündeln

[BP-AUDIO-142 v1](knowledge/audio/bp-audio-142-v1.md) · **Core 12900 · v4-unicorn · documented**

Für 7.680 Frames und 7.680 Byte Puffer sinkt der Median mit demselben korrigierten Kern von 696.149 auf 414.775 Zyklen. Mit aktivierter Registersicherung ergab der Nachtest 412.649. Aus verschiedenen Builds keinen Geschwindigkeitsgewinn des SR-Bits ableiten.

Quellen · [47-a6000-adpcm.md](47-a6000-adpcm.md) · [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../Projects/ADPCM_Decoder/tests/A6000-results.txt)

<a id="bp-audio-143-v1"></a>

#### ADPCM mit direktem Speicheroperanden

[BP-AUDIO-143 v1](knowledge/audio/bp-audio-143-v1.md) · **Core 12900 · v4-unicorn · documented**

D6 hält den Bitstrom und D7 den Index. Ohne D0 als Ladehilfe sank der Stereo-Median im Wiederholungstest von 832 auf 782. Im M/S-Pfad muss die vorzeichenbehaftete Überlaufprüfung bleiben. PADDW und PSUBW allein liefern keine Sättigung.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [47-a6000-adpcm.md](47-a6000-adpcm.md) · [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../Projects/ADPCM_Decoder/tests/A6000-results.txt) · [seq/MEM-978.i](seq/MEM-978.i) · [measurements/v5-files/MEM-978.run01.log](measurements/v5-files/MEM-978.run01.log) · [seq/MEM-979.i](seq/MEM-979.i) · [measurements/v5-files/MEM-979.run01.log](measurements/v5-files/MEM-979.run01.log)

<a id="bp-audio-159-v1"></a>

#### Huffman-Präfix und Vorzeichen trennen

[BP-AUDIO-159 v1](knowledge/audio/bp-audio-159-v1.md) · **Core 12900 · v4-unicorn · documented**

Bei konstantem Präfix benötigen die 6- und 9-Bit-Folgen je acht Takte. Das längere Präfix kann bei langen Codes die verfügbaren Vorzeichenbits verdrängen. Die Prüfung umfasst 39.952 Fälle an acht Bitpositionen. Die isolierte Folge enthält keine vollständige Suche.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-907.i](seq/MEM-907.i) · [measurements/v5-files/MEM-907.run01.log](measurements/v5-files/MEM-907.run01.log) · [seq/MEM-908.i](seq/MEM-908.i) · [measurements/v5-files/MEM-908.run01.log](measurements/v5-files/MEM-908.run01.log)

<a id="bp-audio-160-v1"></a>

#### MP2 vor der Multiplikation zentrieren

[BP-AUDIO-160 v1](knowledge/audio/bp-audio-160-v1.md) · **Core 12900 · v4-unicorn · documented**

Für ungerades L ist 2x + 1 − L gleich 2(x − floor(L/2)). Nach Zentrierung genügt eine Verschiebung um 13 statt 14 Bit. Der größte Betrag war 1.908.874.352 bei 64 Skalen und 17 Quantisierern. Neue Tabellen erfordern eine neue Bereichsprüfung.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-916.i](seq/MEM-916.i) · [measurements/v5-files/MEM-916.run01.log](measurements/v5-files/MEM-916.run01.log) · [seq/MEM-917.i](seq/MEM-917.i) · [measurements/v5-files/MEM-917.run01.log](measurements/v5-files/MEM-917.run01.log)

<a id="bp-audio-162-v1"></a>

#### Rundungsrichtung bei ungeraden Taps umkehren

[BP-AUDIO-162 v1](knowledge/audio/bp-audio-162-v1.md) · **Core 12900 · v4-unicorn · documented**

PMULH rundet nach unten. Für die ungeraden Taps den negierten Q15-Koeffizienten speichern und das hohe Produktwort subtrahieren. Beide Varianten benötigen im Ausschnitt 25 Takte. Die geprüfte Koeffizientengrenze ±32767 schließt die problematische Negation von −32768 aus.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-942.i](seq/MEM-942.i) · [measurements/v5-files/MEM-942.run01.log](measurements/v5-files/MEM-942.run01.log) · [seq/MEM-943.i](seq/MEM-943.i) · [measurements/v5-files/MEM-943.run01.log](measurements/v5-files/MEM-943.run01.log)

<a id="bp-audio-164-v1"></a>

#### DCT-Spiegelung gegen Positionsrauschen prüfen

[BP-AUDIO-164 v1](knowledge/audio/bp-audio-164-v1.md) · **Core 12900 · v4-unicorn · documented**

Bei zwei um 64 Bytes versetzten Codepositionen gewann die direkte Spiegelung 18 von 20 Paaren. Die Tickmediane blieben unverändert. Bei MP3 lagen die gemeldeten 0,082 bis 0,106 Prozent nahe dem Kontrollunterschied von 0,072 Prozent. Als Versuch behandeln.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-974.i](seq/MEM-974.i) · [measurements/v5-files/MEM-974.run01.log](measurements/v5-files/MEM-974.run01.log) · [seq/MEM-975.i](seq/MEM-975.i) · [measurements/v5-files/MEM-975.run01.log](measurements/v5-files/MEM-975.run01.log)

<a id="fach-0-emac"></a>

### EMAC

<a id="bp-emac-137-v1"></a>

#### Unabhängige ADDQ mit MACL kombinieren

[BP-EMAC-137 v1](knowledge/emac/bp-emac-137-v1.md) · **Core 12900 · v4-unicorn · documented**

16 MACL benötigen im gemeinsamen Rahmen 27 Takte. Mit unabhängigen ADDQ im Wechsel bleiben es 27, in getrennten Blöcken 37. Die Unabhängigkeit vom Akkumulator ist Voraussetzung.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-919.i](seq/MEM-919.i) · [measurements/v5-files/MEM-919.run01.log](measurements/v5-files/MEM-919.run01.log) · [seq/MEM-930.i](seq/MEM-930.i) · [measurements/v5-files/MEM-930.run01.log](measurements/v5-files/MEM-930.run01.log) · [seq/MEM-935.i](seq/MEM-935.i) · [measurements/v5-files/MEM-935.run01.log](measurements/v5-files/MEM-935.run01.log)

<a id="bp-emac-138-v1"></a>

#### PMULH und MACL im Wechsel verlieren Zeit

[BP-EMAC-138 v1](knowledge/emac/bp-emac-138-v1.md) · **Core 12900 · v4-unicorn · documented**

Getrennte Blöcke brauchen 38 Takte. Wechselnde Reihenfolge kostet 42 oder 43. Die günstige Paarung mit ADDQ lässt sich hier nicht übertragen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-925.i](seq/MEM-925.i) · [measurements/v5-files/MEM-925.run01.log](measurements/v5-files/MEM-925.run01.log) · [seq/MEM-926.i](seq/MEM-926.i) · [measurements/v5-files/MEM-926.run01.log](measurements/v5-files/MEM-926.run01.log) · [seq/MEM-931.i](seq/MEM-931.i) · [measurements/v5-files/MEM-931.run01.log](measurements/v5-files/MEM-931.run01.log)

<a id="fach-0-fpu"></a>

### FPU und Transformationen

<a id="bp-fpu-104-v1"></a>

#### 4×4-FPU und Rechenuntergrenze

[BP-FPU-104 v1](knowledge/fpu/bp-fpu-104-v1.md) · **Core 11350 · v4-standalone · documented**

Für 64 Multiplikationen und 48 Additionen modelliert das Kapitel 112 Ausgabeschritte und sechs Takte bis zum letzten Ergebnis. MAT-003 benötigt tatsächlich 184 Takte. Beim Vergleich mit Festkomma die geänderte Genauigkeit ausweisen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [12-matrix.md](12-matrix.md) · [seq/MAT-003.i](seq/MAT-003.i) · [cores/core-11350/logs/MAT-003.run01.log](cores/core-11350/logs/MAT-003.run01.log)

<a id="bp-fpu-105-v1"></a>

#### FFT-Schmetterlinge ohne BFLYW

[BP-FPU-105 v1](knowledge/fpu/bp-fpu-105-v1.md) · **Warnung · Core 11350 · v4-standalone · documented**

Für Radix 2 Real- und Imaginärteile über VPERM gruppieren und Summe und Differenz mit PADDW und PSUBW bilden. Die im FFT-Kapitel genannten Zeiten einer BFLYW-Fassung sind keine Messung dieses Ersatzpfads. Die jeweilige FFT-Größe gegen die passende Referenz prüfen.

Quellen · [13-fft.md](13-fft.md) · [03-ammx.md](03-ammx.md) · [../AGENTS.md](../AGENTS.md)

<a id="bp-fpu-106-v1"></a>

#### FDCT in gerade und ungerade Beiträge zerlegen

[BP-FPU-106 v1](knowledge/fpu/bp-fpu-106-v1.md) · **Core 11350 · v4-standalone · documented**

Bei der 8×8-Transformation zuerst die symmetrischen Eingangspaare in Summen und Differenzen zerlegen. Das Kapitel berichtet für die 2D-FDCT 909 statt 1.174 Takte. Die Sequenz DCT-001 deckt nur eine Teiloperation ab.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [14-dct.md](14-dct.md) · [seq/DCT-001.i](seq/DCT-001.i) · [cores/core-11350/logs/DCT-001.run01.log](cores/core-11350/logs/DCT-001.run01.log)

<a id="bp-fpu-135-v1"></a>

#### Matrixverfahren über die geforderte Genauigkeit auswählen

[BP-FPU-135 v1](knowledge/fpu/bp-fpu-135-v1.md) · **Core 12900 · v4-unicorn · documented**

Für 4×4 nennt das Kapitel 57 Takte für 16-Bit-AMMX, 148 für Dual-ACC-Festkomma und 184 für Float. Vor dem Vergleich Skalierung und Überlaufgrenzen festlegen. Diese Formate liefern unterschiedliche numerische Verträge.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [44-matrix-a6000-benchmark.md](44-matrix-a6000-benchmark.md) · [log-v6/MAT-004_a6000.log](log-v6/MAT-004_a6000.log) · [seq-v6/MAT-004.i](seq-v6/MAT-004.i)

<a id="fach-0-graphics"></a>

### Grafik

<a id="bp-graphics-108-v1"></a>

#### JPEG mit ausschließlich DC-Anteil

[BP-GRAPHICS-108 v1](knowledge/graphics/bp-graphics-108-v1.md) · **Core 11350 · v4-standalone · documented**

Vor der vollständigen IDCT feststellen, ob alle AC-Koeffizienten null sind. Das Kapitel meldet 79 Takte für den DC-Fall und 1.043 für den allgemeinen Pfad mit PACKUSWB. Den Nutzen mit dem tatsächlichen Anteil dünn besetzter Blöcke bestimmen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [16-jpeg.md](16-jpeg.md) · [seq/DCT-010.i](seq/DCT-010.i) · [cores/core-11350/logs/DCT-010.run01.log](cores/core-11350/logs/DCT-010.run01.log)

<a id="bp-graphics-109-v1"></a>

#### MPEG-Vollblock hat eine Fehlertoleranz

[BP-GRAPHICS-109 v1](knowledge/graphics/bp-graphics-109-v1.md) · **Warnung · Core 11350 · v4-standalone · documented**

Die kombinierte IDCT mit Bewegungskompensation ist mit bis zu 15 LSB Abweichung als PASS aufgeführt. Damit scheidet sie als bitgleiche Referenz aus. Das isolierte Residual-Add und der DC-Sonderfall melden dagegen diff = 0.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [17-mpeg.md](17-mpeg.md) · [seq/DCT-011.i](seq/DCT-011.i) · [cores/core-11350/logs/DCT-011.run01.log](cores/core-11350/logs/DCT-011.run01.log)

<a id="bp-graphics-110-v1"></a>

#### H.264 mit kombinierter Bewegungskompensation

[BP-GRAPHICS-110 v1](knowledge/graphics/bp-graphics-110-v1.md) · **Core 11350 · v4-standalone · documented**

Der kombinierte 4×4-Pfad benötigt laut Kapitel 226 statt 465 Takte bei diff = 0. Die 52 Takte des Hadamard-Kerns gelten nur für diesen Teil. Für den Gesamtvergleich dieselben Referenzpixel und Residuen verwenden.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [18-h264.md](18-h264.md) · [seq/DCT-012.i](seq/DCT-012.i) · [cores/core-11350/logs/DCT-012.run01.log](cores/core-11350/logs/DCT-012.run01.log)

<a id="bp-graphics-111-v1"></a>

#### Blit-Verfahren nach Kachelgröße wählen

[BP-GRAPHICS-111 v1](knowledge/graphics/bp-graphics-111-v1.md) · **Core 11350 · v4-standalone · documented**

Bei 8×8 bis 128×128 lag die diskrete MOVE16-Kopie im Kacheltest vor der Scanline-Schleife. Für die Auswahl kleine Einzelkopien, gekachelte Flächen und Zielversatz getrennt messen. Der Durchsatz eines Vollbilds beschreibt kleine Sprites nur unzureichend.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [19-sprite-blit.md](19-sprite-blit.md) · [seq/BLT-001.i](seq/BLT-001.i) · [cores/core-11350/logs/BLT-001.run01.log](cores/core-11350/logs/BLT-001.run01.log)

<a id="bp-graphics-112-v1"></a>

#### Transparente Pixel beim Schreiben auslassen

[BP-GRAPHICS-112 v1](knowledge/graphics/bp-graphics-112-v1.md) · **Core 11350 · v4-standalone · documented**

STOREILM kann transparente Bytes vom Schreiben ausschließen. Damit entfällt im gezeigten Pfad das vorherige Lesen des Ziels. Mit gemischten Masken und kurzen Resten prüfen, ob alle ausgelassenen Zielbytes unverändert bleiben.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [20-sprite-transparency.md](20-sprite-transparency.md) · [27-hurrican-blitting.md](27-hurrican-blitting.md) · [seq/BLT-002.i](seq/BLT-002.i) · [cores/core-11350/logs/BLT-002.run01.log](cores/core-11350/logs/BLT-002.run01.log)

<a id="bp-graphics-113-v1"></a>

#### PMULA mit inverser Alpha-Konvention

[BP-GRAPHICS-113 v1](knowledge/graphics/bp-graphics-113-v1.md) · **Core 11350 · v4-standalone · documented**

Bei Alpha 0 gilt aRGB, bei 255 bRGB. Dazwischen gilt pro Kanal min(255, aRGB + ((alpha × bRGB) >> 8)). Das Ergebnis hat ein Nullbyte an der Alphaposition. Der Golden-Test umfasst alle 256 Faktoren und 10.000 Zufallsvektoren.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [21-sprite-alpha-pmula.md](21-sprite-alpha-pmula.md) · [22-sprite-alpha-pmula-golden.md](22-sprite-alpha-pmula-golden.md) · [cores/core-11350/golden/pmula_golden.log](cores/core-11350/golden/pmula_golden.log) · [seq/BLT-003.i](seq/BLT-003.i) · [cores/core-11350/logs/BLT-003.run01.log](cores/core-11350/logs/BLT-003.run01.log)

<a id="bp-graphics-114-v1"></a>

#### RGB565 benötigt eine eigene Referenz

[BP-GRAPHICS-114 v1](knowledge/graphics/bp-graphics-114-v1.md) · **Core 11350 · v4-standalone · documented**

Rot und Blau besitzen fünf Bits, Grün sechs. Die skalare Suite prüft diese Aufteilung. Direktes PMULA auf gepackten RGB565-Bytes würde Kanalgrenzen mischen. Kapitel 45 dokumentiert separat den Weg über entpackte Kanäle auf Core 12900.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [23-rgb565-alpha.md](23-rgb565-alpha.md) · [cores/core-11350/golden/rgb565_alpha.log](cores/core-11350/golden/rgb565_alpha.log)

<a id="bp-graphics-115-v1"></a>

#### PMULA mit Speicheroperand vergleichen

[BP-GRAPHICS-115 v1](knowledge/graphics/bp-graphics-115-v1.md) · **Core 11350 · v4-standalone · documented**

Für 32 Byte sinkt der Aufwand beim vierfach entrollten Kern von 16 auf 13 Takte mit Memory-VEA. Das entspricht 1,625 Takten je Pixel im Block. Für das Full-HD-Bild nennt Kapitel 25 dagegen 3,103 Takte je Pixel.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [24-pmula-unroll-256.md](24-pmula-unroll-256.md) · [25-pmula-fullhd.md](25-pmula-fullhd.md) · [seq/BLT-004.i](seq/BLT-004.i) · [cores/core-11350/logs/BLT-004.run01.log](cores/core-11350/logs/BLT-004.run01.log) · [seq/BLT-005.i](seq/BLT-005.i) · [cores/core-11350/logs/BLT-005.run01.log](cores/core-11350/logs/BLT-005.run01.log)

<a id="bp-graphics-117-v1"></a>

#### Nullblöcke nur bei teurer Zielarbeit überspringen

[BP-GRAPHICS-117 v1](knowledge/graphics/bp-graphics-117-v1.md) · **Core 11350 · v4-standalone · documented**

HUR-060 verlor beim BlitKey gegen direktes STOREILM. Bei BlitAdd vermied HUR-057 für leere Acht-Pixel-Gruppen das Lesen und Schreiben des Ziels. Die Verteilung leerer Gruppen im realen Level mitmessen.

Quellen · [27-hurrican-blitting.md](27-hurrican-blitting.md) · [log-v6/HUR-057.log](log-v6/HUR-057.log) · [log-v6/HUR-060.log](log-v6/HUR-060.log)

<a id="bp-graphics-118-v1"></a>

#### Quantisierung der Schockwelle vergleichen

[BP-GRAPHICS-118 v1](knowledge/graphics/bp-graphics-118-v1.md) · **Core 12900 · v4-unicorn · documented**

Vor dem Addieren auf RGB565 zu reduzieren ändert die Rundung. Beide Varianten stimmen mit ihrer eigenen C-Referenz überein, unterscheiden sich aber an 26.398 bis 45.544 von 307.200 Pixeln um maximal eine Kanalstufe. Der feste Ringmittelpunkt deckt bewegte Spielszenen nicht ab.

Quellen · [27-hurrican-blitting.md](27-hurrican-blitting.md) · [measurements/v5-files/Hurrican-Schockwelle-Vorberechnet-AB.csv](measurements/v5-files/Hurrican-Schockwelle-Vorberechnet-AB.csv)

<a id="bp-graphics-125-v1"></a>

#### SAGA-Bandbreite unter aktiver Ausgabe messen

[BP-GRAPHICS-125 v1](knowledge/graphics/bp-graphics-125-v1.md) · **Core 11350 · v4-standalone · documented**

Die Display-DMA konkurriert mit den Speicherzugriffen des Renderers. Modus, Farbtiefe, Quell- und Zielbereich sowie Bildausgabe beim Vergleich festhalten. Das Umschalten des Bildzeigers und das Erzeugen eines Bilds separat messen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [35-saga-display-and-bandwidth.md](35-saga-display-and-bandwidth.md) · [log-v6/SAGA-BW-001.log](log-v6/SAGA-BW-001.log)

<a id="bp-graphics-126-v1"></a>

#### VBL an den tatsächlichen Grafikmodus binden

[BP-GRAPHICS-126 v1](knowledge/graphics/bp-graphics-126-v1.md) · **Core 11350 · v4-standalone · documented**

Im dokumentierten Test lagen der native Modus bei 49,49 Hz und Modus $02 bei 59,49 Hz. Das Bildbudget aus dem gemessenen Intervall ableiten. Bei drei Puffern zwischen angezeigtem, fertigem und gerade beschriebenem Puffer unterscheiden.

Quellen · [36-vbl-frequencies-and-triple-buffering.md](36-vbl-frequencies-and-triple-buffering.md)

<a id="bp-graphics-127-v1"></a>

#### W2 tauscht Speicher gegen weniger Umwandlungen

[BP-GRAPHICS-127 v1](knowledge/graphics/bp-graphics-127-v1.md) · **Core 12900 · v4-unicorn · documented**

W2 entpackt zwei 256×256-Texturen vorab in 32-Bit-Puffer. Das kostet 524.416 zusätzliche Bytes einschließlich Reserve. Im Fischvergleich fällt DrawFrame von 14,5985 auf 13,3282 ms bei gleicher Bildrate.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [37-water-ammx.md](37-water-ammx.md) · [log-v6/W2-G16.run01.log](log-v6/W2-G16.run01.log) · [log-v6/W2-P16.run01.log](log-v6/W2-P16.run01.log)

<a id="bp-graphics-130-v1"></a>

#### W4 spart Quelldaten ohne gesicherten Zeitgewinn

[BP-GRAPHICS-130 v1](knowledge/graphics/bp-graphics-130-v1.md) · **Core 12900 · v4-unicorn · documented**

Bei fünf vollen Perioden sinkt das theoretische Lesevolumen der beiden Schichten von 5.120 auf 512 Bytes. Im Lauf A benötigt REUSE trotzdem 8,5147 statt 8,4361 ms. Die individuellen Hintergründe bleiben pro Zielblock zu bearbeiten.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [39-water-reuse.md](39-water-reuse.md) · [log-v6/W4-REUSE.run01.log](log-v6/W4-REUSE.run01.log)

<a id="bp-graphics-133-v1"></a>

#### W5a mischt die Wasserphase vorab

[BP-GRAPHICS-133 v1](knowledge/graphics/bp-graphics-133-v1.md) · **Core 12900 · v4-unicorn · documented**

Im Vergleich a sinkt die Wasserzeit von 8,3598 auf 6,4059 ms. Beide Varianten bestehen je 7.168 Fälle einschließlich 128 Phasen gegen die RGB565-Referenz. Bei dynamischen Texturen auch die Aktualisierungskosten einrechnen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [42-water-premix.md](42-water-premix.md) · [log-v6/W5-MIX.run01.log](log-v6/W5-MIX.run01.log)

<a id="bp-graphics-134-v1"></a>

#### W6 kombiniert direkten Zugriff und geteilte Oberfläche

[BP-GRAPHICS-134 v1](knowledge/graphics/bp-graphics-134-v1.md) · **Core 12900 · v4-unicorn · documented**

Modus 5 senkt DrawWater von 6,4827 auf 6,1783 ms. Die zeilenweise Variante 7 benötigt 6,6306 ms. Der isolierte SPLIT-Gewinn von 26,3 Prozent betrifft nur den Oberflächenabschnitt.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [43-water-strips.md](43-water-strips.md) · [log-v6/W6-SPLIT.run01.log](log-v6/W6-SPLIT.run01.log)

<a id="bp-graphics-136-v1"></a>

#### PMULA nach dem Entpacken von RGB565

[BP-GRAPHICS-136 v1](knowledge/graphics/bp-graphics-136-v1.md) · **Core 12900 · v4-unicorn · documented**

Kanäle durch Bitreplikation erweitern, nach der Multiplikation abschneiden und die Faktoren 0 und 255 separat nachbilden. Die C-Gegenprobe umfasst 16.384 Pixel und alle Faktoren. Die weiche und gestufte Maske unterscheiden sich optisch.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [45-soft-lamp-pmula.md](45-soft-lamp-pmula.md) · [23-rgb565-alpha.md](23-rgb565-alpha.md) · [log-v6/LAMP-PMULA.run01.log](log-v6/LAMP-PMULA.run01.log)

<a id="bp-graphics-144-v1"></a>

#### UNPACK1632 mit separatem Lesezeiger

[BP-GRAPHICS-144 v1](knowledge/graphics/bp-graphics-144-v1.md) · **Core 12900 · v4-unicorn · documented**

Auf dem A6000 verkürzt Postinkrement statt fester Versätze den Lampenpass von 6,226 auf 3,851 ms bei 640×480. Der Kern liest acht Bytes je UNPACK in zwei 64-Bit-Register. Den zusätzlichen Adressregistersatz sichern und bei In-place-Verarbeitung ungelesene Daten schützen.

Quellen · [27-hurrican-blitting.md](27-hurrican-blitting.md) · [measurements/v5-files/Hurrican-Cave-Postincrement.csv](measurements/v5-files/Hurrican-Cave-Postincrement.csv) · [measurements/v5-files/LINE0-PRE.post1.log](measurements/v5-files/LINE0-PRE.post1.log) · [measurements/v5-files/LINE0-POST.post1.log](measurements/v5-files/LINE0-POST.post1.log)

<a id="bp-graphics-154-v1"></a>

#### Spielzustand und Reihenfolge kontrollieren

[BP-GRAPHICS-154 v1](knowledge/graphics/bp-graphics-154-v1.md) · **Übergreifend · documented**

Einen reproduzierbaren Eingabeverlauf aufzeichnen. Varianten im selben Programm nach Warmup in beiden Reihenfolgen prüfen. Bildintervall, DrawFrame und den einzelnen Effekt mit Mittelwert, p95 und Ausreißern erfassen. Kontrollbilder außerhalb der Messung vergleichen. Für Stunt Car Racer zuerst Darstellung, Kopie und Spielupdate trennen.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

Quellen · [42-water-premix.md](42-water-premix.md) · [43-water-strips.md](43-water-strips.md) · [45-soft-lamp-pmula.md](45-soft-lamp-pmula.md) · [KNOWLEDGE-MAP.md](KNOWLEDGE-MAP.md)

<a id="fach-0-memory"></a>

### Speicher

<a id="bp-mem-001-v1"></a>

#### Zwei Long-Writes an einer Quad-Grenze ausrichten

[BP-MEM-001 v1](knowledge/memory/bp-mem-001-v1.md) · **Core 11350 · v4-standalone · documented**

Bei zwei Long-Stores zuerst die Zieladresse modulo acht variieren. Ein geteilter Acht-Byte-Block kann andere Kosten haben als ein ausgerichteter.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [06-memory.md](06-memory.md) · [seq/MEM-001.i](seq/MEM-001.i) · [cores/core-11350/logs/MEM-001.run01.log](cores/core-11350/logs/MEM-001.run01.log)

<a id="bp-mem-002-v1"></a>

#### TOUCH mit 12–15 Takten Vorlauf

[BP-MEM-002 v1](knowledge/memory/bp-mem-002-v1.md) · **Core 11350 · v4-standalone · documented**

Die Empfehlung von 12–15 Takten Vorlauf für TOUCH ist ein Startwert. Mit identischem Datenstrom gegen eine Schleife ohne TOUCH messen. Der Spielversuch in Kapitel 38 betrifft einen anderen Core. MEM-002 misst nur TOUCH selbst.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [06-memory.md](06-memory.md) · [seq/MEM-002.i](seq/MEM-002.i) · [cores/core-11350/logs/MEM-002.run01.log](cores/core-11350/logs/MEM-002.run01.log)

<a id="bp-mem-003-v1"></a>

#### Sequentielle Loads lösen den Auto-Prefetch aus

[BP-MEM-003 v1](knowledge/memory/bp-mem-003-v1.md) · **Core 11350 · v4-standalone · documented**

Lineare Loads dienen als Kontrolle für automatisches Prefetching. Beim Vergleich mit Sprüngen durch den Puffer Arbeitsmenge und Cachezustand konstant halten.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [06-memory.md](06-memory.md) · [seq/MEM-003.i](seq/MEM-003.i) · [cores/core-11350/logs/MEM-003.run01.log](cores/core-11350/logs/MEM-003.run01.log)

<a id="bp-mem-004-v1"></a>

#### 32-Byte-Burst mit acht Long-Loads füllen

[BP-MEM-004 v1](knowledge/memory/bp-mem-004-v1.md) · **Core 11350 · v4-standalone · documented**

Acht Long-Loads verbrauchen 32 Byte. Für die Bandbreite unterscheiden, ob die Gruppe innerhalb einer Cacheline liegt oder eine Grenze überschreitet.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [06-memory.md](06-memory.md) · [seq/MEM-004.i](seq/MEM-004.i) · [cores/core-11350/logs/MEM-004.run01.log](cores/core-11350/logs/MEM-004.run01.log)

<a id="bp-mem-005-v1"></a>

#### 64-Bit-Load/Store statt zweier 32-Bit-Zugriffe

[BP-MEM-005 v1](knowledge/memory/bp-mem-005-v1.md) · **Core 11350 · v4-standalone · documented**

Einen 64-Bit-Zugriff mit zwei Long-Zugriffen auf dieselben acht Bytes vergleichen. Die Halbierung der Befehlszahl allein belegt keine verdoppelte Datenrate.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [06-memory.md](06-memory.md) · [seq/MEM-005.i](seq/MEM-005.i) · [cores/core-11350/logs/MEM-005.run01.log](cores/core-11350/logs/MEM-005.run01.log)

<a id="bp-memory-116-v1"></a>

#### Tabelle und direkte Berechnung vergleichen

[BP-MEMORY-116 v1](knowledge/memory/bp-memory-116-v1.md) · **Übergreifend · documented**

Bei datenabhängigen Tabellenzugriffen zusätzlich eine Rechenvariante bauen. Arbeitsmenge und Zugriffsmuster variieren. Die im Kapitel genannten zehn Rechentakte sind eine Faustregel und keine feste Speicherlatenz.

Quellen · [26-coding-guidelines.md](26-coding-guidelines.md)

<a id="bp-memory-128-v1"></a>

#### TOUCH im Fischvergleich

[BP-MEMORY-128 v1](knowledge/memory/bp-memory-128-v1.md) · **Core 12900 · v4-unicorn · documented**

Im Lauf a steigt die Wasserzeit mit W3a von 8,3041 auf 8,8971 ms trotz höherem IPC. Die Zahl der Aufrufe variiert. Das Ergebnis gilt für den Spielpfad und erlaubt keine genaue Zuordnung zu einzelnen Cachezugriffen.

Quellen · [38-water-touch.md](38-water-touch.md)

<a id="bp-memory-132-v1"></a>

#### MOVE32 kopiert in den geprüften Formen 16 Bytes

[BP-MEMORY-132 v1](knowledge/memory/bp-memory-132-v1.md) · **Warnung · Core 12900 · v4-unicorn · documented**

Je 1.024 Adresskombinationen ergaben bei MOVE8, MOVE16 und MOVE32 die Breiten 8, 16 und 16 Bytes. Auch die Zeiger stiegen entsprechend. Eine Schleifenrechnung mit 32 Bytes würde bei der letzten Codierung die Hälfte auslassen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [41-move-family.md](41-move-family.md) · [log-v6/MF-M32.run01.log](log-v6/MF-M32.run01.log) · [log-v6/MF-R32.run01.log](log-v6/MF-R32.run01.log)

<a id="bp-memory-158-v1"></a>

#### Zwei kurze Datenströme beim Löschen vergleichen

[BP-MEMORY-158 v1](knowledge/memory/bp-memory-158-v1.md) · **Core 12900 · v4-unicorn · documented**

Acht Stores auf zwei Bereiche von je 32 Bytes liefern in beiden Anordnungen einen Median von zehn Takten. Beim Wechsel der Bereiche steigt das Maximum auf 51. Die Ursache ist offen. Der kurze Test entscheidet die Apollo-Empfehlung zu getrennten großen Schleifen nicht.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-901.i](seq/MEM-901.i) · [measurements/v5-files/MEM-901.run01.log](measurements/v5-files/MEM-901.run01.log) · [seq/MEM-902.i](seq/MEM-902.i) · [measurements/v5-files/MEM-902.run01.log](measurements/v5-files/MEM-902.run01.log)

<a id="bp-memory-161-v1"></a>

#### Nächste Ringadresse zwischen Vektoroperationen bilden

[BP-MEMORY-161 v1](knowledge/memory/bp-memory-161-v1.md) · **Core 12900 · v4-unicorn · documented**

Dieselben Befehle brauchen mit der Adresse am Ende 32, zwischen Gruppen 29 und zwischen Einzelbefehlen 28 Takte. Nach dem ersten LOAD ist der Versatz für den Folgeblock unabhängig. Den Effekt mit sämtlichen 16 Blöcken kontrollieren.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-936.i](seq/MEM-936.i) · [measurements/v5-files/MEM-936.run01.log](measurements/v5-files/MEM-936.run01.log) · [seq/MEM-937.i](seq/MEM-937.i) · [measurements/v5-files/MEM-937.run01.log](measurements/v5-files/MEM-937.run01.log) · [seq/MEM-938.i](seq/MEM-938.i) · [measurements/v5-files/MEM-938.run01.log](measurements/v5-files/MEM-938.run01.log)

<a id="bp-memory-163-v1"></a>

#### Ringzeile im Acht-Byte-Raster schreiben

[BP-MEMORY-163 v1](knowledge/memory/bp-memory-163-v1.md) · **Core 12900 · v4-unicorn · documented**

Die Stores sinken von 45 auf 42 Takte. Im Volltest spart MP3 mit der geänderten Ringverwaltung 0,30 bis 0,38 Prozent. Alle 819.200 geprüften Wörter stimmen mit C überein. Aus dem Store-Ausschnitt allein folgt dieser Gesamtgewinn nicht.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [seq/MEM-954.i](seq/MEM-954.i) · [measurements/v5-files/MEM-954.run01.log](measurements/v5-files/MEM-954.run01.log) · [seq/MEM-955.i](seq/MEM-955.i) · [measurements/v5-files/MEM-955.run01.log](measurements/v5-files/MEM-955.run01.log)

<a id="bp-pat-001-v1"></a>

#### Kopierschleife mit 16 Byte pro Iteration

[BP-PAT-001 v1](knowledge/memory/bp-pat-001-v1.md) · **Core 11350 · v4-standalone · documented**

Für den 16-Byte-Kopierkern zuerst vollständige Gruppen zählen. Bei Länge null die Schleife überspringen und 1 bis 15 Restbytes separat übertragen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [07-patterns.md](07-patterns.md) · [seq/PAT-001.i](seq/PAT-001.i) · [cores/core-11350/logs/PAT-001.run01.log](cores/core-11350/logs/PAT-001.run01.log)

<a id="bp-pat-002-v1"></a>

#### Clear-Schleife mit 8 Byte pro Iteration

[BP-PAT-002 v1](knowledge/memory/bp-pat-002-v1.md) · **Core 11350 · v4-standalone · documented**

Die Löschschleife schreibt acht Bytes je Schritt. Ein Schutzmuster nach der Zielfläche deckt überzählige Stores am Schleifenende auf.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [07-patterns.md](07-patterns.md) · [seq/PAT-002.i](seq/PAT-002.i) · [cores/core-11350/logs/PAT-002.run01.log](cores/core-11350/logs/PAT-002.run01.log)

<a id="bp-pat-003-v1"></a>

#### Zeiger in der EA-Einheit fortschreiben

[BP-PAT-003 v1](knowledge/memory/bp-pat-003-v1.md) · **Core 11350 · v4-standalone · documented**

Die Zeigerfortschaltung dem Adresspfad zuordnen. Bei Postinkrement die tatsächliche Breite jedes Zugriffs mit dem erwarteten Endzeiger vergleichen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [07-patterns.md](07-patterns.md) · [seq/PAT-003.i](seq/PAT-003.i) · [cores/core-11350/logs/PAT-003.run01.log](cores/core-11350/logs/PAT-003.run01.log)

<a id="bp-pat-004-v1"></a>

#### Branchless Byte-Blend mit AMMX

[BP-PAT-004 v1](knowledge/memory/bp-pat-004-v1.md) · **Core 11350 · v4-standalone · documented**

Beim verzweigungsfreien Byte-Blend dieselbe Maske auf gemischte Vorder- und Hintergrundwerte anwenden. Die vollständig gesetzte und die leere Maske getrennt testen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [07-patterns.md](07-patterns.md) · [seq/PAT-004.i](seq/PAT-004.i) · [cores/core-11350/logs/PAT-004.run01.log](cores/core-11350/logs/PAT-004.run01.log)

<a id="bp-pat-005-v1"></a>

#### 32-Byte-Kopierburst pro Iteration

[BP-PAT-005 v1](knowledge/memory/bp-pat-005-v1.md) · **Core 11350 · v4-standalone · documented**

Bei 32-Byte-Gruppen den Gewinn der größeren Schleife einschließlich Registerrettung und Restpfad für kurze sowie lange Kopien messen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [07-patterns.md](07-patterns.md) · [seq/PAT-005.i](seq/PAT-005.i) · [cores/core-11350/logs/PAT-005.run01.log](cores/core-11350/logs/PAT-005.run01.log)

<a id="fach-0-pipeline"></a>

### Pipeline

<a id="bp-anti-001-v1"></a>

#### NOP zwischen MOVE und abhängigem ADD

[BP-ANTI-001 v1](knowledge/pipeline/bp-anti-001-v1.md) · **Core 11350 · v4-standalone · documented**

Ein NOP zwischen MOVE und dem abhängigen ADD unterbricht das dokumentierte Fusionspaar. Als Gegenprobe taugt die Folge, als Standardabstand nicht.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [08-antipatterns.md](08-antipatterns.md) · [seq/ANTI-001.i](seq/ANTI-001.i) · [cores/core-11350/logs/ANTI-001.run01.log](cores/core-11350/logs/ANTI-001.run01.log)

<a id="bp-anti-002-v1"></a>

#### 68060-Scheduling durch Einschub einer unabhängigen Instruktion

[BP-ANTI-002 v1](knowledge/pipeline/bp-anti-002-v1.md) · **Core 11350 · v4-standalone · documented**

Ein vom 68060 übernommener unabhängiger Zwischenbefehl kann die Paarbildung verhindern. Die unabhängige Arbeit vor oder hinter das vollständige Paar verschieben und vergleichen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [08-antipatterns.md](08-antipatterns.md) · [seq/ANTI-002.i](seq/ANTI-002.i) · [cores/core-11350/logs/ANTI-002.run01.log](cores/core-11350/logs/ANTI-002.run01.log)

<a id="bp-anti-003-v1"></a>

#### Word-Updates statt Long-Updates

[BP-ANTI-003 v1](knowledge/pipeline/bp-anti-003-v1.md) · **Core 11350 · v4-standalone · documented**

Ein Word-Update lässt das obere Halbwort stehen. Eine Long-Alternative erst nach Prüfung aller späteren Leser des Registers auswählen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [08-antipatterns.md](08-antipatterns.md) · [seq/ANTI-003.i](seq/ANTI-003.i) · [cores/core-11350/logs/ANTI-003.run01.log](cores/core-11350/logs/ANTI-003.run01.log)

<a id="bp-anti-004-v1"></a>

#### Zwei mehrzyklische Instruktionen auf Pipe 1 erwarten

[BP-ANTI-004 v1](knowledge/pipeline/bp-anti-004-v1.md) · **Core 11350 · v4-standalone · documented**

Zwei mehrzyklische Befehle können dieselbe Ausführungseinheit benötigen. Eine unabhängige ALU-Operation als Kontrollfall verwenden und den Unterschied über IEP1 und IEP2 messen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [08-antipatterns.md](08-antipatterns.md) · [seq/ANTI-004.i](seq/ANTI-004.i) · [cores/core-11350/logs/ANTI-004.run01.log](cores/core-11350/logs/ANTI-004.run01.log)

<a id="bp-anti-005-v1"></a>

#### Unausgerichtete Long-Writes

[BP-ANTI-005 v1](knowledge/pipeline/bp-anti-005-v1.md) · **Core 11350 · v4-standalone · documented**

Eine verschobene Zieladresse kann Long-Schreibzugriffe über Blockgrenzen verteilen. Verschiedene Startadressen mit gleicher Nutzlast durchmessen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [08-antipatterns.md](08-antipatterns.md) · [seq/ANTI-005.i](seq/ANTI-005.i) · [cores/core-11350/logs/ANTI-005.run01.log](cores/core-11350/logs/ANTI-005.run01.log)

<a id="bp-anti-006-v1"></a>

#### TOUCH unmittelbar vor dem Load

[BP-ANTI-006 v1](knowledge/pipeline/bp-anti-006-v1.md) · **Core 11350 · v4-standalone · documented**

Ein TOUCH unmittelbar vor dem benötigten Load gibt dem Vorladen kaum Zeit. Ohne TOUCH und mit größerem Vorlauf getrennt testen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [08-antipatterns.md](08-antipatterns.md) · [seq/ANTI-006.i](seq/ANTI-006.i) · [cores/core-11350/logs/ANTI-006.run01.log](cores/core-11350/logs/ANTI-006.run01.log)

<a id="bp-anti-007-v1"></a>

#### Entrollung und Datenabhängigkeiten trennen

[BP-ANTI-007 v1](knowledge/pipeline/bp-anti-007-v1.md) · **Core 11350 · v4-standalone · documented**

Die flache Folge aus 16 ADDQ auf D0 enthält eine durchgehende Datenabhängigkeit. Sie isoliert weder den Einfluss der Codegröße noch einen Lernmechanismus des Decoders. Unabhängige Ziele als Gegenprobe verwenden.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [08-antipatterns.md](08-antipatterns.md) · [seq/ANTI-007.i](seq/ANTI-007.i) · [cores/core-11350/logs/ANTI-007.run01.log](cores/core-11350/logs/ANTI-007.run01.log)

<a id="bp-bnd-001-v1"></a>

#### Abhängiges MOVEQ + ADD mit zwei Zielen bonden

[BP-BND-001 v1](knowledge/pipeline/bp-bnd-001-v1.md) · **Core 11350 · v4-standalone · documented**

Wenn MOVEQ einen Operanden liefert und ADD ein anderes Ziel schreibt, bleiben beide Ergebnisse nutzbar. Diese Abhängigkeit von einer Fusion mit gemeinsamem Ziel unterscheiden.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [02-bonding.md](02-bonding.md) · [seq/BND-001.i](seq/BND-001.i) · [cores/core-11350/logs/BND-001.run01.log](cores/core-11350/logs/BND-001.run01.log)

<a id="bp-bnd-002-v1"></a>

#### Gleiches Ziel ist Fusing, nicht Bonding

[BP-BND-002 v1](knowledge/pipeline/bp-bnd-002-v1.md) · **Core 11350 · v4-standalone · documented**

Für die Klassifikation zuerst die Zielregister vergleichen. Aktualisieren beide Befehle dasselbe Ergebnis, die konkrete Kombination bei den Fusing-Paaren prüfen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [02-bonding.md](02-bonding.md) · [seq/BND-002.i](seq/BND-002.i) · [cores/core-11350/logs/BND-002.run01.log](cores/core-11350/logs/BND-002.run01.log)

<a id="bp-bnd-003-v1"></a>

#### Zwei unabhängige ALU-Instruktionen sind normales Superscalar

[BP-BND-003 v1](knowledge/pipeline/bp-bnd-003-v1.md) · **Core 11350 · v4-standalone · documented**

Unabhängige ALU-Befehle können verschiedene Pipes belegen. Ein hoher IPC allein weist kein Bonding nach. Datenfluss und Vergleichsfolge dokumentieren.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [02-bonding.md](02-bonding.md) · [seq/BND-003.i](seq/BND-003.i) · [cores/core-11350/logs/BND-003.run01.log](cores/core-11350/logs/BND-003.run01.log)

<a id="bp-bnd-004-v1"></a>

#### MOVEM belegt Pipe 1 – unabhängige ALU daneben legen

[BP-BND-004 v1](knowledge/pipeline/bp-bnd-004-v1.md) · **Core 11350 · v4-standalone · documented**

Neben MOVEM nur Arbeit einplanen, die weder die übertragenen Register noch den fortgeschriebenen Zeiger benötigt. Den vollständigen Registersatz im Versuch beibehalten.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [02-bonding.md](02-bonding.md) · [seq/BND-004.i](seq/BND-004.i) · [cores/core-11350/logs/BND-004.run01.log](cores/core-11350/logs/BND-004.run01.log)

<a id="bp-bnd-005-v1"></a>

#### Drei unabhängige ALU-Instruktionen auf Drei-Pipe-Cores

[BP-BND-005 v1](knowledge/pipeline/bp-bnd-005-v1.md) · **Core 11350 · v4-standalone · documented**

Drei unabhängige ALU-Operationen liefern einen Test für eine dritte Pipe. Die tatsächliche Beteiligung von Cesar über IEP3 ausweisen, nicht aus der Anzahl der Befehle ableiten.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [02-bonding.md](02-bonding.md) · [seq/BND-005.i](seq/BND-005.i) · [cores/core-11350/logs/BND-005.run01.log](cores/core-11350/logs/BND-005.run01.log)

<a id="bp-fus-001-v1"></a>

#### MOVE.L + ADD.L zur 3-Operanden-Fusion

[BP-FUS-001 v1](knowledge/pipeline/bp-fus-001-v1.md) · **Core 11350 · v4-standalone · documented**

Das Ziel von MOVE.L wird im direkt folgenden ADD.L als Operand und Ziel gebraucht. Beide Befehle zusammenlassen und eine Variante mit Zwischenbefehl als Gegenprobe messen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [01-fusing.md](01-fusing.md) · [seq/FUS-001.i](seq/FUS-001.i) · [cores/core-11350/logs/FUS-001.run01.log](cores/core-11350/logs/FUS-001.run01.log)

<a id="bp-fus-002-v1"></a>

#### MOVE.L + NEG.L

[BP-FUS-002 v1](knowledge/pipeline/bp-fus-002-v1.md) · **Core 11350 · v4-standalone · documented**

MOVE.L kopiert den Wert vor NEG.L. Das Paar erlaubt das Negieren in einem zweiten Register, während die Quelle erhalten bleibt. Vor einer Umstellung die benötigten Flags prüfen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [01-fusing.md](01-fusing.md) · [seq/FUS-002.i](seq/FUS-002.i) · [cores/core-11350/logs/FUS-002.run01.log](cores/core-11350/logs/FUS-002.run01.log)

<a id="bp-fus-003-v1"></a>

#### MOVEQ + OR.L

[BP-FUS-003 v1](knowledge/pipeline/bp-fus-003-v1.md) · **Core 11350 · v4-standalone · documented**

MOVEQ erweitert das Byte mit Vorzeichen. Vor der Kombination mit OR.L das vollständige 32-Bit-Muster prüfen, insbesondere bei gesetztem Bit 7.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [01-fusing.md](01-fusing.md) · [seq/FUS-003.i](seq/FUS-003.i) · [cores/core-11350/logs/FUS-003.run01.log](cores/core-11350/logs/FUS-003.run01.log)

<a id="bp-fus-004-v1"></a>

#### Zwei MOVE.L (An)+,(Am)+ werden zu einem 64-Bit-Move

[BP-FUS-004 v1](knowledge/pipeline/bp-fus-004-v1.md) · **Core 11350 · v4-standalone · documented**

Zwei benachbarte Long-Kopien mit Postinkrement als Paar planen. Je Zeiger werden acht Bytes verbraucht. Überlappung und einen möglichen Rest separat behandeln.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [01-fusing.md](01-fusing.md) · [seq/FUS-004.i](seq/FUS-004.i) · [cores/core-11350/logs/FUS-004.run01.log](cores/core-11350/logs/FUS-004.run01.log)

<a id="bp-fus-005-v1"></a>

#### Zwei CLR.L (An)+ werden zu einem Quad-Clear

[BP-FUS-005 v1](knowledge/pipeline/bp-fus-005-v1.md) · **Core 11350 · v4-standalone · documented**

Zwei aufeinanderfolgende CLR.L mit demselben fortgeschriebenen Ziel bilden einen Acht-Byte-Block. Am Ende nur die verbleibenden Bytes löschen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [01-fusing.md](01-fusing.md) · [seq/FUS-005.i](seq/FUS-005.i) · [cores/core-11350/logs/FUS-005.run01.log](cores/core-11350/logs/FUS-005.run01.log)

<a id="bp-pipeline-119-v1"></a>

#### Interleaving je Matrixgröße prüfen

[BP-PIPELINE-119 v1](knowledge/pipeline/bp-pipeline-119-v1.md) · **Core 11350 · v4-standalone · documented**

Für die 2×2-Festkommamatrix sinkt der Aufwand von 17 auf 12 Takte, bei 3×3 mit frühem Speichern von 34 auf 30. Für skalare FPU-Varianten getrennt prüfen, ob zusätzliche Teilergebnisse Register verdrängen.

Quellen · [28-corpus-optimizations.md](28-corpus-optimizations.md) · [cores/core-11350/suites/fix_opt_logs/FIX-101.run01.log](cores/core-11350/suites/fix_opt_logs/FIX-101.run01.log)

<a id="bp-pipeline-122-v1"></a>

#### Baumlayout vor dem Schleifenvergleich festlegen

[BP-PIPELINE-122 v1](knowledge/pipeline/bp-pipeline-122-v1.md) · **Core 11350 · v4-standalone · documented**

Im v6-Vergleich benötigt BST-002 mit Basisversatz 5,5 Takte je Ebene. BST-006 erreicht 2,5 bei implizitem Eytzinger-Layout. Vor einer Übernahme Aufbaukosten, Suchrichtung und die Codierung des skalierten Index prüfen.

Quellen · [31-branchless-bst.md](31-branchless-bst.md) · [cores/core-11350/suites_v6/bst_v6_logs/BST-002.run01.log](cores/core-11350/suites_v6/bst_v6_logs/BST-002.run01.log) · [cores/core-11350/suites_v6/bst_v6_logs/BST-006.run01.log](cores/core-11350/suites_v6/bst_v6_logs/BST-006.run01.log)

<a id="bp-pipeline-123-v1"></a>

#### Nutzdaten und Busverkehr getrennt zählen

[BP-PIPELINE-123 v1](knowledge/pipeline/bp-pipeline-123-v1.md) · **Core 11350 · v4-standalone · documented**

Für eine Kopie von N Bytes beträgt die logische Nutzlast N. Lesen und Schreiben umfassen zusammen 2N Bytes. Das ist keine Messung des externen Busverkehrs. Cacheverhalten und DMA können ihn verändern.

Quellen · [32-harness-v6-and-bfly.md](32-harness-v6-and-bfly.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md)

<a id="bp-pipeline-124-v1"></a>

#### NOP als eigene Kalibrierung

[BP-PIPELINE-124 v1](knowledge/pipeline/bp-pipeline-124-v1.md) · **Core 11350 · v4-standalone · documented**

Die v6-Reihe NOP-001 bis NOP-009 weist sechs zusätzliche Takte je NOP und ausschließlich IEP1 aus. Diese Kosten gelten für die geprüfte Folge. Ein NOP zwischen zwei Instruktionen verändert auch deren Paarungsmöglichkeit.

Quellen · [33-nop-calibration-and-pipelines.md](33-nop-calibration-and-pipelines.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [cores/core-11350/suites_v6/nop_v6_logs/NOP-001.run01.log](cores/core-11350/suites_v6/nop_v6_logs/NOP-001.run01.log) · [cores/core-11350/suites_v6/nop_v6_logs/NOP-009.run01.log](cores/core-11350/suites_v6/nop_v6_logs/NOP-009.run01.log)

<a id="bp-reg-001-v1"></a>

#### E-Register als 64-Bit-Speicher – aber nicht als Allzweck-ALU

[BP-REG-001 v1](knowledge/pipeline/bp-reg-001-v1.md) · **Core 11350 · v4-standalone · documented**

E-Register halten 64-Bit-Daten. Für jede skalare Weiterverarbeitung die tatsächlich verfügbare Instruktionsform und die Kosten eines Transfers prüfen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [04-register.md](04-register.md) · [seq/REG-001.i](seq/REG-001.i) · [cores/core-11350/logs/REG-001.run01.log](cores/core-11350/logs/REG-001.run01.log)

<a id="bp-reg-002-v1"></a>

#### B-Register nur mit den erlaubten Legacy-Formen

[BP-REG-002 v1](knowledge/pipeline/bp-reg-002-v1.md) · **Core 11350 · v4-standalone · documented**

Bei B-Registern jede Adressierungsform einzeln mit der Referenz abgleichen. Eine gültige MOVE- oder EXG-Form belegt keine allgemeine Austauschbarkeit mit An.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [04-register.md](04-register.md) · [seq/REG-002.i](seq/REG-002.i) · [cores/core-11350/logs/REG-002.run01.log](cores/core-11350/logs/REG-002.run01.log)

<a id="bp-reg-003-v1"></a>

#### Long/Quad-Updates statt Byte/Word-Merges

[BP-REG-003 v1](knowledge/pipeline/bp-reg-003-v1.md) · **Core 11350 · v4-standalone · documented**

Teilbreitenschreibzugriffe müssen alte obere Bits erhalten. Wo diese Bits tot sind, eine vollständige Zuweisung messen. Andernfalls die ursprüngliche Semantik bewahren.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [04-register.md](04-register.md) · [seq/REG-003.i](seq/REG-003.i) · [cores/core-11350/logs/REG-003.run01.log](cores/core-11350/logs/REG-003.run01.log)

<a id="bp-reg-004-v1"></a>

#### Adressarithmetik in der EA-Einheit mit LEA

[BP-REG-004 v1](knowledge/pipeline/bp-reg-004-v1.md) · **Core 11350 · v4-standalone · documented**

LEA kann einen neuen Zeiger bilden, ohne die Integer-ALU oder die Bedingungscodes zu beanspruchen. Das ist nur austauschbar, wenn keine Rechenflags benötigt werden.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [04-register.md](04-register.md) · [seq/REG-004.i](seq/REG-004.i) · [cores/core-11350/logs/REG-004.run01.log](cores/core-11350/logs/REG-004.run01.log)

<a id="bp-reg-005-v1"></a>

#### Keine 3-Operanden-Syntax erzwingen

[BP-REG-005 v1](knowledge/pipeline/bp-reg-005-v1.md) · **Core 11350 · v4-standalone · documented**

Zwei reguläre Instruktionen können intern zusammengefasst werden. Vor dem Einsatz einer speziellen Dreioperandenform im Listing prüfen, welche Codierung tatsächlich erzeugt wurde.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [04-register.md](04-register.md) · [seq/REG-005.i](seq/REG-005.i) · [cores/core-11350/logs/REG-005.run01.log](cores/core-11350/logs/REG-005.run01.log)

<a id="bp-tim-001-v1"></a>

#### Division durch eine Zweierpotenz durch Shift ersetzen

[BP-TIM-001 v1](knowledge/pipeline/bp-tim-001-v1.md) · **Core 11350 · v4-standalone · documented**

LSR ersetzt vorzeichenlose Division durch Zweierpotenzen. Bei negativen Zahlen rundet ASR anders als die C-Division gegen null. Mit −3 geteilt durch 2 gegenprüfen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [05-timing.md](05-timing.md) · [seq/TIM-001.i](seq/TIM-001.i) · [cores/core-11350/logs/TIM-001.run01.log](cores/core-11350/logs/TIM-001.run01.log)

<a id="bp-tim-002-v1"></a>

#### Adresse mit LEA erzeugen, nicht über ALU->EA

[BP-TIM-002 v1](knowledge/pipeline/bp-tim-002-v1.md) · **Core 11350 · v4-standalone · documented**

Direkt vor einem Speicherzugriff die Adresse möglichst in der Adressrecheneinheit bilden. Den Abstand zwischen ALU-Ergebnis und erster Nutzung als Adresse variieren.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [05-timing.md](05-timing.md) · [seq/TIM-002.i](seq/TIM-002.i) · [cores/core-11350/logs/TIM-002.run01.log](cores/core-11350/logs/TIM-002.run01.log)

<a id="bp-tim-003-v1"></a>

#### EA->EA-Ketten haben keine Latenz

[BP-TIM-003 v1](knowledge/pipeline/bp-tim-003-v1.md) · **Core 11350 · v4-standalone · documented**

Aufeinanderfolgende Adressberechnungen als eigene Vergleichsfolge messen. Das Verhalten der EA-Kette lässt sich nicht auf beliebige ALU-Abhängigkeiten übertragen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [05-timing.md](05-timing.md) · [seq/TIM-003.i](seq/TIM-003.i) · [cores/core-11350/logs/TIM-003.run01.log](cores/core-11350/logs/TIM-003.run01.log)

<a id="bp-tim-004-v1"></a>

#### Fünf Register mit MOVEM statt fünf MOVE.L

[BP-TIM-004 v1](knowledge/pipeline/bp-tim-004-v1.md) · **Core 11350 · v4-standalone · documented**

Für fünf Register MOVEM mit fünf Einzeltransfers vergleichen. Dieselbe Reihenfolge im Speicher und dieselbe abschließende Zeigerposition sicherstellen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [05-timing.md](05-timing.md) · [seq/TIM-004.i](seq/TIM-004.i) · [cores/core-11350/logs/TIM-004.run01.log](cores/core-11350/logs/TIM-004.run01.log)

<a id="bp-tim-005-v1"></a>

#### MOVE16 ist vier Takte – nicht automatisch schneller

[BP-TIM-005 v1](knowledge/pipeline/bp-tim-005-v1.md) · **Core 11350 · v4-standalone · documented**

MOVE16 bewegt einen großen Block. Für den Vergleich mit Long- oder AMMX-Kopien auch Ausrichtung, Rest und Adressfortschaltung einrechnen.



Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

Quellen · [05-timing.md](05-timing.md) · [seq/TIM-005.i](seq/TIM-005.i) · [cores/core-11350/logs/TIM-005.run01.log](cores/core-11350/logs/TIM-005.run01.log)

<a id="fach-0-safety"></a>

### Sicherheit und Messung

<a id="bp-safety-100-v4"></a>

#### Harness v7 für validierte Sequenzen, v5 als historischer Vergleich

[BP-SAFETY-100 v4](knowledge/safety/bp-safety-100-v4.md) · **Warnung · Übergreifend · documented**

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 gilt Harness v7 mit einer Kernkopie für die einzeln geprüften Quellstände in v7/release.json bei 92 MHz. Es gibt keine feste Obergrenze. Voraussetzung sind geprüfte Listings, bitgenauer C-Test, passende Quell- und Binärprüfsummen, wiederholte Hardwaremessungen und geprüfte Zähler. Experimentelle Messdaten sind separat abrufbar und erteilen keine Ausführungsfreigabe. Vor dem Build release.py mit der konkreten ID prüfen. Andere Quellen, geänderte Kerne und weitere Ziele benötigen eine eigene Validierung. V5 dient dem historischen Vergleich. C-Gegenprobe mit diff = 0 und PASS bleibt Pflicht.

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

Vor jedem Core-Wechsel die skalaren Kontrollen auf dem alten und dem neuen Ziel getrennt prüfen. Der Standardrahmen setzt selbst AMMX LOAD ein. Selbst reine Integer-Sequenzen benötigen deshalb einen geeigneten Rahmen. Neue Profile übernehmen keine Freigaben aus 11350. Der Offline-Katalog umfasst 414 Quellen einschließlich der zusätzlichen Projektsequenzen. Ein Build oder eine historische ID ist kein Nachweis der Hardwarekompatibilität.

Quellen · [v7/migration/reviewed.json](v7/migration/reviewed.json) · [v7/migration/11350-20270102.md](v7/migration/11350-20270102.md) · [v7/migration/CORE-CHANGE.md](v7/migration/CORE-CHANGE.md) · [v7/migration/catalog.json](v7/migration/catalog.json) · [v7/migration/scalar.json](v7/migration/scalar.json) · [v7/migration/README.md](v7/migration/README.md) · [v7/release.json](v7/release.json) · [V4-OPERATIONS.md](V4-OPERATIONS.md) · [09-harness.md](09-harness.md) · [../AGENTS.md](../AGENTS.md) · [harness-v5.asm](harness-v5.asm)

<a id="bp-safety-152-v1"></a>

#### E-Register über Taskwechsel schützen

[BP-SAFETY-152 v1](knowledge/safety/bp-safety-152-v1.md) · **Warnung · Core 12900 · v4-unicorn · os-friendly · A6000-Testumgebung der Kapitel 46 und 47 · documented**

Der ADPCM-Player initialisiert das Apollo-SR-Bit $0800 einmal pro Task vor dem ASM-Pfad. Der MP3-Bericht nennt den Bibliothekseinstieg. Beide betreffen eigene Laufzeitkontexte. Keine pauschale SR-Schreibanweisung übernehmen. Vor einer Änderung Privilegien, OS und Taskwechsel prüfen.

Quellen · [47-a6000-adpcm.md](47-a6000-adpcm.md) · [46-a6000-audio.md](46-a6000-audio.md) · [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../Projects/ADPCM_Decoder/tests/A6000-results.txt)

<a id="bp-safety-153-v1"></a>

#### Nullwerte der PMU richtig lesen

[BP-SAFETY-153 v1](knowledge/safety/bp-safety-153-v1.md) · **Warnung · Übergreifend · documented**

Wenn DCH und DCM beide null liefern, ist keine Trefferquote bestimmbar. Entsprechend BPC und BPW behandeln. Eine niedrigere Zykluszahl kann trotz sinkendem IPC gewinnen. Versorgungslücken nur mit geeigneter Gegenprobe einer Ursache zuordnen.

Quellen · [09-harness.md](09-harness.md) · [46-a6000-audio.md](46-a6000-audio.md) · [../AGENTS.md](../AGENTS.md)

<a id="bp-safety-156-v1"></a>

#### C und AMMX getrennt übersetzen

[BP-SAFETY-156 v1](knowledge/safety/bp-safety-156-v1.md) · **Warnung · Übergreifend · documented**

Für GCC 6.5.0 gilt das Projektverbot für -m68080 mit -O2 bei C. C mit -O2 -m68020 -m68881 -ffast-math -fomit-frame-pointer -noixemul übersetzen, AMMX mit vasm -m68080. Versionen und Linkeroptionen festhalten. Im Listing Sprungweiten, symmetrischen Stack und Erhalt von D2–D7, A2–A6 und FP2–FP7 prüfen.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

Quellen · [09-harness.md](09-harness.md) · [../AGENTS.md](../AGENTS.md) · [KNOWLEDGE-MAP.md](KNOWLEDGE-MAP.md)

<a id="bp-safety-157-v1"></a>

#### V4 und A6000 vor dem Test unterscheiden

[BP-SAFETY-157 v1](knowledge/safety/bp-safety-157-v1.md) · **Warnung · Core 12900 · v4-unicorn · documented**

Die vorhandenen Profile unterscheiden V4 Standalone und UniCorn. Für A6000-Läufe mit Core 12900 sind 99 MHz eine zu prüfende Annahme. Identität und Takt vor Ort erfassen. Dateien nach ApolloExplorer-Transfer zurücklesen. Für amiagent (Port 7846) Zugangsdaten lokal halten. Die lokalen Adressen und die Relaiszuordnung vor Nutzung im Betriebsprofil prüfen. Neustartbedingungen angleichen und den externen Wiederherstellungsweg nur nach Freigabe verwenden.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

Quellen · [47-a6000-adpcm.md](47-a6000-adpcm.md) · [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../Projects/ADPCM_Decoder/tests/A6000-results.txt) · [KNOWLEDGE-MAP.md](KNOWLEDGE-MAP.md)

<a id="gruppe-1"></a>

## Offene Widersprüche

<a id="fach-1-ammx"></a>

### AMMX

<a id="bp-amx-009-v1"></a>

#### PAVGB und die abweichende Zuordnung von AMX-009

[BP-AMX-009 v1](knowledge/ammx/bp-amx-009-v1.md) · **Warnung · Core 11350 · v4-standalone · documented**

PAVGB bildet acht Byte-Mittelwerte. Gerade und ungerade Summen prüfen, damit die Rundung des Halbpixelpfads zur Codec-Referenz passt. Die Überschrift AMX-009 kollidiert mit der gleichnamigen skalaren Maximum-Sequenz. Deren Logs belegen PAVGB nicht.

Quellen · [03-ammx.md](03-ammx.md) · [seq/AMX-009.i](seq/AMX-009.i)

<a id="fach-1-memory"></a>

### Speicher

<a id="bp-memory-121-v1"></a>

#### Negative Nettozeit bei STR-001

[BP-MEMORY-121 v1](knowledge/memory/bp-memory-121-v1.md) · **Warnung · Core 11350 · v4-standalone · documented**

Der Acht-Zeichen-Kern meldet vier Rohtakte und nach Baseline-Abzug minus einen Takt. Das ist keine physische Latenz. Die angegebenen 0,50 Takte pro Zeichen stammen vom Rohwert. Für kurze Kerne mehr Arbeit pro Messung bündeln.

Quellen · [30-memory-string-sorting.md](30-memory-string-sorting.md) · [cores/core-11350/suites/str_logs/STR-001.run01.log](cores/core-11350/suites/str_logs/STR-001.run01.log)

<a id="fach-1-safety"></a>

### Sicherheit und Messung

<a id="bp-safety-101-v5"></a>

#### Harness v5, v6 und v7 getrennt auswerten

[BP-SAFETY-101 v5](knowledge/safety/bp-safety-101-v5.md) · **Warnung · Übergreifend · documented**

V5 ist historisch. Für die begrenzte Freigabe von v7 mit einer Kopie gilt BP-SAFETY-100. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Der v7-Versuch auf Core 11350 bestätigt die v5-Rohmediane bei einfacher Ausführung. 5C und v7 zählen für die geprüften geradlinigen Kerne die erwarteten Nutzbefehle. Bei 6C bleiben Abweichungen. Bei zehn entrollten Kopien DCT-011 in v7 überschreiten neun von 800 Fenstern den Median um mehr als fünf Prozent. Die 10.240 separaten C-Vergleiche bestehen. Keine allgemeine Freigabe für andere Sequenzen oder Cores. Die Zehnfachvariante bleibt experimentell.

Auf der V4 Standalone mit Core 11350 stimmen bei 20 weiteren Kernen die Rohmediane von v5 und v7 mit einer Kopie überein. V7 trifft die IEP-Summe in 80 von 80 Läufen, die unveränderte v5 in keinem. Bei der DCT-Gegenprobe mit zehn Kopien sinkt die Zahl der Fenster über 5000 Takte von sechs auf null bei je 1600 Fenstern mit offenen bzw. kurz gesperrten Interrupts. Kleinere Abweichungen nehmen zu. Keine pauschale Interruptsperre oder automatische Migration der 288 noch ungeprüften Sequenzen.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

Quellen · [v7/migration/README.md](v7/migration/README.md) · [v7/release.json](v7/release.json) · [V4-OPERATIONS.md](V4-OPERATIONS.md) · [v7/extended/README.md](v7/extended/README.md) · [v7/extended/comparison.csv](v7/extended/comparison.csv) · [v7/README.md](v7/README.md) · [v7/counters.md](v7/counters.md) · [v7/results/reference.json](v7/results/reference.json) · [tests/harness-comparison/README.md](tests/harness-comparison/README.md) · [09-harness.md](09-harness.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [HANDOFF.md](HANDOFF.md)

<a id="bp-safety-129-v1"></a>

#### W3-T16 braucht einen neuen Hardwarelauf

[BP-SAFETY-129 v1](knowledge/safety/bp-safety-129-v1.md) · **Warnung · Core 12900 · v4-unicorn · documented**

Die alte Folge überschrieb zunächst D5 und nutzte später A6 statt A4 als zweite Quelle. Den archivierten Vergleich mit G16 verwerfen. Vor einer Bewertung die korrigierte Sequenz mit unverändertem Zeitregister neu messen. Im Spiel hatte A6 eine andere Rolle.

Quellen · [38-water-touch.md](38-water-touch.md) · [seq-v6/W3-T16.i](seq-v6/W3-T16.i)

<a id="gruppe-2"></a>

## Entwürfe

<a id="fach-2-audio"></a>

### Audio

<a id="bp-audio-150-v1"></a>

#### IMDCT spezialisieren und Filterbank einbetten

[BP-AUDIO-150 v1](knowledge/audio/bp-audio-150-v1.md) · **Core 12900 · v4-unicorn · documented**

Für 6, 12 und 18 Taps entfallen Schleifenentscheidungen. IMDCT36_spec spart laut Nachtrag 8,1 Prozent. FB18_inline entfernt 18 Aufrufe je Granule und spart 1,5 Prozent. MP3 HQ erreicht 8,39× Echtzeit bei 64,50 dB. Die Prozentwerte verschiedener Teilpfade nicht addieren.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

Quellen · [46-a6000-audio.md](46-a6000-audio.md)

<a id="bp-audio-151-v1"></a>

#### Bitpuffer im Register halten

[BP-AUDIO-151 v1](knowledge/audio/bp-audio-151-v1.md) · **Core 12900 · v4-unicorn · documented**

MP2_READ hält bptr, bend, bbuf und bbits über vier Frame-Abschnitte bereit. Die ASM-Tripelschleife verlor mit 10.460 gegen 10.040 ms. Der spätere HQ-Gesamtlauf erreichte 9.500 ms bzw. 13,20× Echtzeit. Bei GCC 6.5 die Spezialisierung direkter Zweige vor einem Inline-Helfer mit Laufzeitflag use_q16 im Listing vergleichen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [KNOWLEDGE-MAP.md](KNOWLEDGE-MAP.md)

<a id="bp-audio-202-v1"></a>

#### AUD15 für Musik reservieren

[BP-AUDIO-202 v1](knowledge/audio/bp-audio-202-v1.md) · **v4-unicorn · documented**

Der TileShooter legt die Musikschleife auf AUD15 und vergibt AUD0 bis AUD14 zyklisch an kurze Effekte. Eine Effekt-ID bezeichnet einen Tabelleneintrag und ist keine Kanalnummer.

## Nachweis und Grenzen

[Projektquelle](../Projects/V4_TileShooter/audio16.s), Zeilen 211 und 382–400. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.

Quellen · [../Projects/V4_TileShooter/audio16.s](../Projects/V4_TileShooter/audio16.s)

<a id="fach-2-emac"></a>

### EMAC

<a id="bp-emac-145-v1"></a>

#### Zwei MACL mit verschiedenen Akkumulatoren

[BP-EMAC-145 v1](knowledge/emac/bp-emac-145-v1.md) · **Core 12900 · v4-unicorn · documented**

Die Mikro-PMU vom 24.12. meldet rund einen Takt für das Paar mit ACC0 und ACC1. Ein zusammengefasster Quad-Load neben Register-MACL erreicht IPC 3,07. Der reale Fensterpfad mit zusätzlichen Loads wurde dennoch langsamer. Nur die geprüften Operandenformen vergleichen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

Quellen · [46-a6000-audio.md](46-a6000-audio.md)

<a id="bp-emac-146-v1"></a>

#### Akkumulatoren unmittelbar nacheinander lesen

[BP-EMAC-146 v1](knowledge/emac/bp-emac-146-v1.md) · **Core 12900 · v4-unicorn · documented**

Zwei MOVEC benötigen im beschriebenen Test 1,99 Takte. Ein eingeschobenes MOVEA.L erhöht den Wert auf 2,99. ADDA.W für den Zeigerversatz 504 verursachte im 16-Tap-Pfad dagegen keine zusätzlichen Takte. Das ist eine Differenz im Ablauf und keine allgemeine Null-Latenz.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

Quellen · [46-a6000-audio.md](46-a6000-audio.md)

<a id="bp-emac-147-v1"></a>

#### ACC2 und ACC3 vor Verwendung prüfen

[BP-EMAC-147 v1](knowledge/emac/bp-emac-147-v1.md) · **Warnung · Core 12900 · v4-unicorn · documented**

Die getesteten $4Cxx-Varianten schrieben ACC0 und ACC1. Bei ACC2 und ACC3 blieben die ausgelesenen Werte null. Die bisherige Sammlung nennt auch $2036 und $2436 als erfolglose Varianten. Bei neuen Codierungen getrennte Muster je Akkumulator zurücklesen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

Quellen · [46-a6000-audio.md](46-a6000-audio.md) · [KNOWLEDGE-MAP.md](KNOWLEDGE-MAP.md)

<a id="fach-2-graphics"></a>

### Grafik

<a id="bp-graphics-201-v1"></a>

#### RGB888-Kacheln nach Deckkraft trennen

[BP-GRAPHICS-201 v1](knowledge/graphics/bp-graphics-201-v1.md) · **v4-unicorn · documented**

Eine volle Zeile mit 16 RGB888-Pixeln umfasst 48 Bytes. blit_tile_op16 kopiert sie mit drei MOVE16. blit_tile_key16 schreibt bei Magenta als Farbschlüssel mit STOREILM und Masken. Für angeschnittene Kacheln gilt ein eigener Pfad.

## Nachweis und Grenzen

[Projektquelle](../Projects/V4_TileShooter/parallax24.s), Zeilen 822–901. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.

Quellen · [../Projects/V4_TileShooter/parallax24.s](../Projects/V4_TileShooter/parallax24.s)

<a id="fach-2-hardware"></a>

### hardware

<a id="bp-io-203-v1"></a>

#### I2C-Wartezeit für den ESP32 anpassen

[BP-IO-203 v1](knowledge/hardware/bp-io-203-v1.md) · **Übergreifend · documented**

Der Master beginnt vor dem Lesen bei 2000 µs. Bei Framing-Fehlern verdoppelt V4_WAIT_BACKOFF die Wartezeit bis 100000 µs und merkt sie für Folgetransaktionen. BUSY wird gesondert behandelt. Die Werte gelten für dieses Protokoll.

## Nachweis und Grenzen

[Projektquelle](../Projects/I2C-test/v4_master/v4_master.h), Zeilen 26–48. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.

Quellen · [../Projects/I2C-test/v4_master/v4_master.h](../Projects/I2C-test/v4_master/v4_master.h)

<a id="bp-io-204-v1"></a>

#### BT-Joy protokolliert Tastenwechsel

[BP-IO-204 v1](knowledge/hardware/bp-io-204-v1.md) · **Übergreifend · documented**

In v4_dbg_input zuerst den vorherigen Eingabestatus in eine lokale Kopie retten. Erst dann s_in_alt aktualisieren und die Differenz zur Kopie bilden. Sonst bleibt der Vergleich ohne Änderung. Das erklärt fehlende Tastenmeldungen. Die Ursache des MUI-Absturzes bleibt offen.

## Nachweis und Grenzen

[Projektquelle](../Projects/BT-Joy/v4_master/v4_debug.c), Zeilen 867–872. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.

Quellen · [../Projects/BT-Joy/v4_master/v4_debug.c](../Projects/BT-Joy/v4_master/v4_debug.c)

<a id="fach-2-pipeline"></a>

### Pipeline

<a id="bp-pipeline-148-v1"></a>

#### Bereichsprüfung mit einem Sprung

[BP-PIPELINE-148 v1](knowledge/pipeline/bp-pipeline-148-v1.md) · **Core 12900 · v4-unicorn · documented**

Der 1-Branch-Clamp mit zwei MOVE/ADD-Paaren, OR, CMP und BHI benötigt im Mikrotest 3,99 statt 7,98 Takte pro Paar. Bei der Übernahme die beiden Grenzwerte und den seltenen Rückfallpfad gegen C prüfen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

Quellen · [46-a6000-audio.md](46-a6000-audio.md)

<a id="fach-2-safety"></a>

### Sicherheit und Messung

<a id="bp-safety-149-v1"></a>

#### Skalierte Indizes in Huffman und Dequant prüfen

[BP-SAFETY-149 v1](knowledge/safety/bp-safety-149-v1.md) · **Warnung · Core 12900 · v4-unicorn · documented**

Mit skalierten Indexformen ×2 und ×4 meldet der Decoder −5,7 dB und 26.980 ms. Im betroffenen Pfad den Versatz mit ADD oder LSL bilden und unskaliert adressieren. Das ist ein Befund zu diesem Build, kein allgemeines Verbot für alle Assembler.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

Quellen · [46-a6000-audio.md](46-a6000-audio.md)

<a id="gruppe-3"></a>

## Historische und ersetzte Fassungen

<a id="fach-3-ammx"></a>

### AMMX

<a id="bp-amx-011-v1"></a>

#### BFLYW auf Core 11350 gesperrt

[BP-AMX-011 v1](knowledge/ammx/bp-amx-011-v1.md) · **Gesperrt · Core 11350 · v4-standalone · documented**

AMX-011 berichtet für BFLYW auf Core 11350 den Fehler 0x80000008. Kapitel 13, 32 und 34 beschreiben andere erfolgreiche Versuche. Bis Ausführungsmodus und Codierungen geklärt sind, gilt das Verbot aus AGENTS.md. Für Summe und Differenz PADDW und PSUBW verwenden. Die gleichnamige Sequenz emuliert PACKSSWB und ist kein BFLYW-Test.

Quellen · [03-ammx.md](03-ammx.md) · [13-fft.md](13-fft.md) · [32-harness-v6-and-bfly.md](32-harness-v6-and-bfly.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [seq/AMX-011.i](seq/AMX-011.i)

<a id="bp-amx-011-v2"></a>

#### BFLYW auf Core 11350 gesperrt

[BP-AMX-011 v2](knowledge/ammx/bp-amx-011-v2.md) · **Gesperrt · Core 11350 · v4-standalone · documented**

AMX-011 berichtet für BFLYW auf Core 11350 den Fehler 0x80000008. Kapitel 13, 32 und 34 beschreiben andere erfolgreiche Versuche. Bis Ausführungsmodus und Codierungen geklärt sind, gilt das Verbot aus AGENTS.md. Für Summe und Differenz PADDW und PSUBW verwenden. Die gleichnamige Sequenz emuliert PACKSSWB und ist kein BFLYW-Test.

Am 01.01.2027 lief FE098A1D (bflyw e1,e0,e2:e3) auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 in einer ausdrücklich genehmigten Ausnahme. Nach Setzen des Apollo-Bits und mit ABI-konformer Übergabe stimmten alle acht Ergebnisse eines Testvektors mit C und PADDW/PSUBW überein. FFT-903 ergab 99-mal zwei und einmal drei Rohtakte. Die Ursache des früheren Fehlers ist ungeklärt. Die Ausnahme ist beendet. Die Sperre gilt weiter.

Quellen · [tests/butterfly/README.md](tests/butterfly/README.md) · [tests/butterfly/exception/function.txt](tests/butterfly/exception/function.txt) · [measurements/v5-files/FFT-903.run01.log](measurements/v5-files/FFT-903.run01.log) · [03-ammx.md](03-ammx.md) · [13-fft.md](13-fft.md) · [32-harness-v6-and-bfly.md](32-harness-v6-and-bfly.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [seq/AMX-011.i](seq/AMX-011.i)

<a id="bp-amx-011-v3"></a>

#### BFLYW auf Core 11350 gesperrt

[BP-AMX-011 v3](knowledge/ammx/bp-amx-011-v3.md) · **Gesperrt · Core 11350 · v4-standalone · documented**

AMX-011 berichtet für BFLYW auf Core 11350 den Fehler 0x80000008. Kapitel 13, 32 und 34 beschreiben andere erfolgreiche Versuche. Bis Ausführungsmodus und Codierungen geklärt sind, gilt das Verbot aus AGENTS.md. Für Summe und Differenz PADDW und PSUBW verwenden. Die gleichnamige Sequenz emuliert PACKSSWB und ist kein BFLYW-Test.

Am 01.01.2027 lief FE098A1D (bflyw e1,e0,e2:e3) auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 in einer ausdrücklich genehmigten Ausnahme. Nach Setzen des Apollo-Bits und mit ABI-konformer Übergabe stimmten alle acht Ergebnisse eines Testvektors mit C und PADDW/PSUBW überein. FFT-903 ergab 99-mal zwei und einmal drei Rohtakte. Die Ursache des früheren Fehlers ist ungeklärt. Die Ausnahme ist beendet. Die Sperre gilt weiter.

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

Quellen · [tests/butterfly/exception/range-result.txt](tests/butterfly/exception/range-result.txt) · [tests/butterfly/README.md](tests/butterfly/README.md) · [tests/butterfly/exception/function.txt](tests/butterfly/exception/function.txt) · [measurements/v5-files/FFT-903.run01.log](measurements/v5-files/FFT-903.run01.log) · [03-ammx.md](03-ammx.md) · [13-fft.md](13-fft.md) · [32-harness-v6-and-bfly.md](32-harness-v6-and-bfly.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [seq/AMX-011.i](seq/AMX-011.i)

<a id="bp-amx-011-v4"></a>

#### BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5

[BP-AMX-011 v4](knowledge/ammx/bp-amx-011-v4.md) · **Warnung · Core 11350 · v4-standalone · documented**

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 im User-Modus
bei gesetztem Apollo-Bit ($0800) und ABI-konformer Registerübergabe sind diese
vier BFLYW-Formen freigegeben (BP-AMX-011):

- `e1,e0,e2:e3` (`FE098A1D`)
- `e3,e2,e12:e13` (`FE4BA41D`)
- `e5,e0,e12:e13` (`FE4D841D`)
- `e5,e6,e12:e13` (`FE4DE41D`)

Opcode im Listing prüfen. Andere Registerbelegungen, Speicheroperanden und
andere Zielprofile bleiben gesperrt. Bei unklaren Voraussetzungen oder außerhalb
der Freigabe `paddw` und `psubw` verwenden. Der frühere Fehler `0x80000008`
ist weiterhin ungeklärt.

Die Sequenz AMX-011 emuliert PACKSSWB. Sie belegt keine BFLYW-Freigabe. Die Freigabe betrifft die Funktion. FFT-903 misst nur FE098A1D.

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

Quellen · [tests/butterfly/exception/range-result.txt](tests/butterfly/exception/range-result.txt) · [tests/butterfly/README.md](tests/butterfly/README.md) · [tests/butterfly/exception/function.txt](tests/butterfly/exception/function.txt) · [measurements/v5-files/FFT-903.run01.log](measurements/v5-files/FFT-903.run01.log) · [03-ammx.md](03-ammx.md) · [13-fft.md](13-fft.md) · [32-harness-v6-and-bfly.md](32-harness-v6-and-bfly.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [seq/AMX-011.i](seq/AMX-011.i)

<a id="fach-3-safety"></a>

### Sicherheit und Messung

<a id="bp-safety-100-v1"></a>

#### Harness v5 als Pflichtmessung

[BP-SAFETY-100 v1](knowledge/safety/bp-safety-100-v1.md) · **Warnung · Übergreifend · documented**

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

Quellen · [09-harness.md](09-harness.md) · [../AGENTS.md](../AGENTS.md) · [harness-v5.asm](harness-v5.asm)

<a id="bp-safety-100-v2"></a>

#### Harness v7 für validierte Sequenzen, v5 als historischer Vergleich

[BP-SAFETY-100 v2](knowledge/safety/bp-safety-100-v2.md) · **Warnung · Übergreifend · documented**

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 gilt Harness v7 mit einer Kernkopie für die 23 geprüften Quellstände. Vor dem Build release.py mit der konkreten ID prüfen. Andere Quellen, geänderte Kerne und weitere Ziele benötigen eine eigene Validierung. V5 dient dem historischen Vergleich. C-Gegenprobe mit diff = 0 und PASS bleibt Pflicht.

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

Quellen · [v7/migration/README.md](v7/migration/README.md) · [v7/release.json](v7/release.json) · [V4-OPERATIONS.md](V4-OPERATIONS.md) · [09-harness.md](09-harness.md) · [../AGENTS.md](../AGENTS.md) · [harness-v5.asm](harness-v5.asm)

<a id="bp-safety-100-v3"></a>

#### Harness v7 für validierte Sequenzen, v5 als historischer Vergleich

[BP-SAFETY-100 v3](knowledge/safety/bp-safety-100-v3.md) · **Warnung · Übergreifend · documented**

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 gilt Harness v7 mit einer Kernkopie für die 23 geprüften Quellstände. Vor dem Build release.py mit der konkreten ID prüfen. Andere Quellen, geänderte Kerne und weitere Ziele benötigen eine eigene Validierung. V5 dient dem historischen Vergleich. C-Gegenprobe mit diff = 0 und PASS bleibt Pflicht.

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

Vor jedem Core-Wechsel die skalaren Kontrollen auf dem alten und dem neuen Ziel getrennt prüfen. Der Standardrahmen setzt selbst AMMX LOAD ein. Selbst reine Integer-Sequenzen benötigen deshalb einen geeigneten Rahmen. Neue Profile übernehmen keine Freigaben aus 11350. Der Offline-Katalog umfasst 414 Quellen einschließlich der zusätzlichen Projektsequenzen. Ein Build oder eine historische ID ist kein Nachweis der Hardwarekompatibilität.

Quellen · [v7/migration/CORE-CHANGE.md](v7/migration/CORE-CHANGE.md) · [v7/migration/catalog.json](v7/migration/catalog.json) · [v7/migration/scalar.json](v7/migration/scalar.json) · [v7/migration/README.md](v7/migration/README.md) · [v7/release.json](v7/release.json) · [V4-OPERATIONS.md](V4-OPERATIONS.md) · [09-harness.md](09-harness.md) · [../AGENTS.md](../AGENTS.md) · [harness-v5.asm](harness-v5.asm)

<a id="bp-safety-101-v1"></a>

#### v5 und v6 getrennt auswerten

[BP-SAFETY-101 v1](knowledge/safety/bp-safety-101-v1.md) · **Warnung · Übergreifend · documented**

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Quellen · [09-harness.md](09-harness.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [HANDOFF.md](HANDOFF.md)

<a id="bp-safety-101-v2"></a>

#### v5 und v6 getrennt auswerten

[BP-SAFETY-101 v2](knowledge/safety/bp-safety-101-v2.md) · **Warnung · Übergreifend · documented**

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Quellen · [tests/harness-comparison/README.md](tests/harness-comparison/README.md) · [09-harness.md](09-harness.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [HANDOFF.md](HANDOFF.md)

<a id="bp-safety-101-v3"></a>

#### v5 und v6 getrennt auswerten

[BP-SAFETY-101 v3](knowledge/safety/bp-safety-101-v3.md) · **Warnung · Übergreifend · documented**

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Der v7-Versuch auf Core 11350 bestätigt die v5-Rohmediane bei einfacher Ausführung. 5C und v7 zählen für die geprüften geradlinigen Kerne die erwarteten Nutzbefehle. Bei 6C bleiben Abweichungen. Bei zehn entrollten Kopien DCT-011 in v7 überschreiten neun von 800 Fenstern den Median um mehr als fünf Prozent. Die 10.240 separaten C-Vergleiche bestehen. Keine allgemeine Freigabe für andere Sequenzen oder Cores. V5 bleibt die Pflichtmessung.

Quellen · [v7/README.md](v7/README.md) · [v7/counters.md](v7/counters.md) · [v7/results/reference.json](v7/results/reference.json) · [tests/harness-comparison/README.md](tests/harness-comparison/README.md) · [09-harness.md](09-harness.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [HANDOFF.md](HANDOFF.md)

<a id="bp-safety-101-v4"></a>

#### v5 und v6 getrennt auswerten

[BP-SAFETY-101 v4](knowledge/safety/bp-safety-101-v4.md) · **Warnung · Übergreifend · documented**

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Der v7-Versuch auf Core 11350 bestätigt die v5-Rohmediane bei einfacher Ausführung. 5C und v7 zählen für die geprüften geradlinigen Kerne die erwarteten Nutzbefehle. Bei 6C bleiben Abweichungen. Bei zehn entrollten Kopien DCT-011 in v7 überschreiten neun von 800 Fenstern den Median um mehr als fünf Prozent. Die 10.240 separaten C-Vergleiche bestehen. Keine allgemeine Freigabe für andere Sequenzen oder Cores. V5 bleibt die Pflichtmessung.

Auf der V4 Standalone mit Core 11350 stimmen bei 20 weiteren Kernen die Rohmediane von v5 und v7 mit einer Kopie überein. V7 trifft die IEP-Summe in 80 von 80 Läufen, die unveränderte v5 in keinem. Bei der DCT-Gegenprobe mit zehn Kopien sinkt die Zahl der Fenster über 5000 Takte von sechs auf null bei je 1600 Fenstern mit offenen bzw. kurz gesperrten Interrupts. Kleinere Abweichungen nehmen zu. Keine pauschale Interruptsperre oder automatische Migration der 288 noch ungeprüften Sequenzen.

Quellen · [v7/extended/README.md](v7/extended/README.md) · [v7/extended/comparison.csv](v7/extended/comparison.csv) · [v7/README.md](v7/README.md) · [v7/counters.md](v7/counters.md) · [v7/results/reference.json](v7/results/reference.json) · [tests/harness-comparison/README.md](tests/harness-comparison/README.md) · [09-harness.md](09-harness.md) · [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md) · [../AGENTS.md](../AGENTS.md) · [HANDOFF.md](HANDOFF.md)

<a id="wiederherstellung"></a>

## Wiederherstellung

Der Anhang enthält alle Markdown-Artikel einschließlich YAML und Versionsverlauf. Messprotokolle und weitere verlinkte Dateien bleiben separat. Siehe [Anleitung](KNOWLEDGE-BACKUP.md).

<details>
<summary>Vollständige Quelldateien und SHA-256</summary>

<!-- 68080-db payload -->
<!-- file ammx/bp-ammx-120-v1.md 1161 2947c352776a929d7a6e104a6a1f39b82ae0d75c881ac8263fe256d53fd587a6 -->
~~~~markdown
---
title: Wavelet-Schleifen getrennt entrollen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- wavelet
- lifting
sources:
- 29-wavelet-dwt.md
- cores/core-11350/suites/dwt_opt_logs/DWT-011.run01.log
- cores/core-11350/suites/dwt_opt_logs/DWT-012.run01.log
apollo68080db:
  schema: 1
  id: BP-AMMX-120
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Wavelet-Schleifen getrennt entrollen

**Quellenbefund** · Core 11350

DWT-011 verschlechtert Haar von 1,00 auf 1,25 Takte je Sample. Beim CDF-5/3-Lifting sinkt der Wert mit DWT-012 leicht von etwa 2,12 auf 2,06. Für 2D-Haar zusätzlich den Zeilenabstand festhalten.

## Quellen und Grenzen

- [29-wavelet-dwt.md](../../29-wavelet-dwt.md)
- [cores/core-11350/suites/dwt_opt_logs/DWT-011.run01.log](../../cores/core-11350/suites/dwt_opt_logs/DWT-011.run01.log)
- [cores/core-11350/suites/dwt_opt_logs/DWT-012.run01.log](../../cores/core-11350/suites/dwt_opt_logs/DWT-012.run01.log)

~~~~

<!-- file ammx/bp-ammx-131-v1.md 1261 9ff3fafd7a856dd90a57d6ef277f229d4f0e0eceba353f9719e62662d1a811fd -->
~~~~markdown
---
title: PAVGB und PADDUSB ändern acht Bytes
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- ammx128
- vector
- width
sources:
- 40-ammx-128.md
- log-v6/V128-DUAL.run01.log
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-AMMX-131
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PAVGB und PADDUSB ändern acht Bytes

**Quellenbefund** · Core 12900

Das Ziel E4 änderte sich, E5 blieb erhalten. Postinkrement betrug acht Bytes. Das Suffix .q erzeugte dieselben Maschinenwörter. Zwei getrennte Hälften lieferten in jeweils 1.024 Fällen korrekte 16 Bytes. Für PMULA und PMULL/MULLW hält die bisherige Hurrican-Sammlung ebenfalls 64 Bit je geprüfter Codierung fest. MOVE16 belegt nur die Transferbreite.

## Quellen und Grenzen

- [40-ammx-128.md](../../40-ammx-128.md)
- [log-v6/V128-DUAL.run01.log](../../log-v6/V128-DUAL.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)

~~~~

<!-- file ammx/bp-ammx-155-v1.md 1258 f88bf01eae6fef4dc6d6cf44494eca1b585cdb946789aec3d23e1401378dcd8a -->
~~~~markdown
---
title: Farben der Decoder-Tabelle einordnen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- decoder
- width
sources:
- 40-ammx-128.md
- 41-move-family.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-AMMX-155
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Farben der Decoder-Tabelle einordnen

**Quellenbefund** · Core 12900

Nach der lokalen Legende schließt Rot in Spalte 128 die entsprechende Breite aus. Rot markiert sind SPLATB, SPLATW, SPLATL, PACKPIX, PAND, POR, PEOR, PANDN, MULA, C2P, BSEL und LSR.Q. Ein leeres Feld belegt keine Unterstützung. Für jede Codierung unterschiedliche Muster in beiden Hälften verwenden, Zeigeränderung, Nachbarregister und Schutzbytes prüfen. Die Tabelle und Firmware verbleiben lokal.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

## Quellen und Grenzen

- [40-ammx-128.md](../../40-ammx-128.md)
- [41-move-family.md](../../41-move-family.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)

~~~~

<!-- file ammx/bp-amx-001-v1.md 1021 25689270cac57ede63b49c1011aa9e1c72f8a4880f6fc2563093f37aa78630a4 -->
~~~~markdown
---
title: 64-Bit-LOAD/STORE statt zwei 32-Bit-Moves
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- vector
- load
- store
- AMX-001
sources:
- 03-ammx.md
- seq/AMX-001.i
- cores/core-11350/logs/AMX-001.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 64-Bit-LOAD/STORE statt zwei 32-Bit-Moves

**Quellenbefund** · Core 11350

Ein LOAD/STORE-Paar bewegt acht Bytes. Zwei verschiedene 32-Bit-Muster pro Block und Schutzbytes hinter dem Rest prüfen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-001.i](../../seq/AMX-001.i)
- [cores/core-11350/logs/AMX-001.run01.log](../../cores/core-11350/logs/AMX-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-002-v1.md 1025 722da97701cf69371e7a99a3802202a0391e7e1a5d28f205148296478039c12b -->
~~~~markdown
---
title: Acht Byte-Additionen mit PADDB
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- byte
- addition
- wrap
- AMX-002
sources:
- 03-ammx.md
- seq/AMX-002.i
- cores/core-11350/logs/AMX-002.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Acht Byte-Additionen mit PADDB

**Quellenbefund** · Core 11350

PADDB addiert acht Bytepaare getrennt. Bei Überlauf wird das Ergebnis je Lane gekürzt. Für begrenzte Farbwerte zusätzlich PADDUSB vergleichen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-002.i](../../seq/AMX-002.i)
- [cores/core-11350/logs/AMX-002.run01.log](../../cores/core-11350/logs/AMX-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-003-v1.md 1037 0f0fc42ae5395143c09c995a6f85df0c87ff21e13072846907776731e5f6db27 -->
~~~~markdown
---
title: Sättigende unsigned Byte-Adds mit PADDUSB
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- saturation
- unsigned
- AMX-003
sources:
- 03-ammx.md
- seq/AMX-003.i
- cores/core-11350/logs/AMX-003.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Sättigende unsigned Byte-Adds mit PADDUSB

**Quellenbefund** · Core 11350

PADDUSB begrenzt die Summe pro vorzeichenlosem Byte auf 255. Testfälle mit 254 + 1 und 255 + 1 unterscheiden Sättigung von Überlauf.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-003.i](../../seq/AMX-003.i)
- [cores/core-11350/logs/AMX-003.run01.log](../../cores/core-11350/logs/AMX-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-004-v1.md 1042 91af03d3cb412448d4cf63ade5fc68cc82fb444b3c743f778a14b141dbb77017 -->
~~~~markdown
---
title: Branchless Byte-Auswahl mit PCMPGTB + BSEL
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- mask
- select
- AMX-004
sources:
- 03-ammx.md
- seq/AMX-004.i
- cores/core-11350/logs/AMX-004.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Branchless Byte-Auswahl mit PCMPGTB + BSEL

**Quellenbefund** · Core 11350

PCMPGTB erzeugt die Maske für BSEL. Ein Test mit größeren, kleineren und gleichen Werten im selben Vektor deckt vertauschte Auswahloperanden auf.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-004.i](../../seq/AMX-004.i)
- [cores/core-11350/logs/AMX-004.run01.log](../../cores/core-11350/logs/AMX-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-005-v1.md 1033 1383bdaf852266fd163269f33a494a4655a199a136fbc7bc2a1b83c6a0a2a448 -->
~~~~markdown
---
title: Chunky-to-Planar mit C2P
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- planar
- conversion
- AMX-005
sources:
- 03-ammx.md
- seq/AMX-005.i
- cores/core-11350/logs/AMX-005.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Chunky-to-Planar mit C2P

**Quellenbefund** · Core 11350

C2P ordnet Chunky-Pixel in Bitplanes um. Mit einzelnen gesetzten Bits zuerst Pixelreihenfolge und Planereihenfolge prüfen, danach die Stores für die Zielbreite messen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-005.i](../../seq/AMX-005.i)
- [cores/core-11350/logs/AMX-005.run01.log](../../cores/core-11350/logs/AMX-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-006-v1.md 1032 bc9d837090eb8554616d649017d59f317826e85e2f9e5291fe100e01e0e2797d -->
~~~~markdown
---
title: 32-Bit-ARGB zu RGB565 mit PACK3216
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- pixel
- packing
- AMX-006
sources:
- 03-ammx.md
- seq/AMX-006.i
- cores/core-11350/logs/AMX-006.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-006
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 32-Bit-ARGB zu RGB565 mit PACK3216

**Quellenbefund** · Core 11350

PACK3216 reduziert die Kanalbreite auf 5/6/5 Bit. Die Referenz muss dieselbe Kanalreihenfolge und Quantisierung verwenden. Rot und Blau separat prüfen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-006.i](../../seq/AMX-006.i)
- [cores/core-11350/logs/AMX-006.run01.log](../../cores/core-11350/logs/AMX-006.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-007-v1.md 1051 af98f8d59b218c8560a1a6c6450368b4ede98433bcb8d8fba26434b460f51f3d -->
~~~~markdown
---
title: Vier 16-Bit-Lane-Additionen mit PADDW
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- word
- overflow
- AMX-007
sources:
- 03-ammx.md
- seq/AMX-007.i
- cores/core-11350/logs/AMX-007.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-007
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Vier 16-Bit-Lane-Additionen mit PADDW

**Quellenbefund** · Core 11350

PADDW verarbeitet vier 16-Bit-Paare. Ein Überlauf in einer Lane darf weder in die nächste Lane tragen noch als vorzeichenbehaftete Sättigung interpretiert werden.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-007.i](../../seq/AMX-007.i)
- [cores/core-11350/logs/AMX-007.run01.log](../../cores/core-11350/logs/AMX-007.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-008-v1.md 1057 834a3e48ab8468d1cd0272ac246b6db4d209630f1e7d24b661a2f9e856edc5a8 -->
~~~~markdown
---
title: 16-Bit-Lane-Max mit PCMPGTW + BSEL (gemessen)
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- maximum
- comparison
- AMX-008
sources:
- 03-ammx.md
- seq/AMX-008.i
- cores/core-11350/logs/AMX-008.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-008
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 16-Bit-Lane-Max mit PCMPGTW + BSEL (gemessen)

**Quellenbefund** · Core 11350

PCMPGTW und BSEL wählen für jedes Wort einen der beiden Eingangswerte. Vorzeichenbereich und Gleichheit gezielt gegen den skalaren Vergleich testen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-008.i](../../seq/AMX-008.i)
- [cores/core-11350/logs/AMX-008.run01.log](../../cores/core-11350/logs/AMX-008.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-009-v1.md 938 8ad7b21f342c4f2098e39b3c11d8002826f00206688495a2aac70eed44255c17 -->
~~~~markdown
---
title: PAVGB und die abweichende Zuordnung von AMX-009
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- average
- rounding
- AMX-009
- pavgb
sources:
- 03-ammx.md
- seq/AMX-009.i
apollo68080db:
  schema: 1
  id: BP-AMX-009
  version: 1
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# PAVGB und die abweichende Zuordnung von AMX-009

**Offener Widerspruch** · Core 11350

PAVGB bildet acht Byte-Mittelwerte. Gerade und ungerade Summen prüfen, damit die Rundung des Halbpixelpfads zur Codec-Referenz passt. Die Überschrift AMX-009 kollidiert mit der gleichnamigen skalaren Maximum-Sequenz. Deren Logs belegen PAVGB nicht.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-009.i](../../seq/AMX-009.i)

~~~~

<!-- file ammx/bp-amx-010-v1.md 1173 bac5476a9437a404c7b1c3c8dd8c516fa1756d1aa0f487495c93c56335aed288 -->
~~~~markdown
---
title: Emulation von PACKSSWB (Signed Saturation Word-zu-Byte mit PACKUSWB + Bias-Trick)
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- signed
- packing
- AMX-010
sources:
- 03-ammx.md
- seq/AMX-010.i
- cores/core-11350/logs/AMX-010.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-010
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Emulation von PACKSSWB (Signed Saturation Word-zu-Byte mit PACKUSWB + Bias-Trick)

**Quellenbefund** · Core 11350

Beim Übergang auf PACKUSWB die Wortwerte um 128 verschieben und den Bias anschließend in den Bytes zurücknehmen. Mit 127 als Bias kippt +128 auf −128. Auch Wortüberlauf vor dem Packen prüfen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-010.i](../../seq/AMX-010.i)
- [cores/core-11350/logs/AMX-010.run01.log](../../cores/core-11350/logs/AMX-010.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file ammx/bp-amx-011-v1.md 1304 29e50f1883459a49412fb9831e77b6bafd090f22572bacaac5545d0508b5d018 -->
~~~~markdown
---
title: BFLYW auf Core 11350 gesperrt
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- butterfly
- privilege
- AMX-011
- bflyw
- paddw
- psubw
sources:
- 03-ammx.md
- 13-fft.md
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- seq/AMX-011.i
apollo68080db:
  schema: 1
  id: BP-AMX-011
  version: 1
  in_force: false
  disputed: true
  safety: prohibited
  verification: documented
  harness: null
  superseded_by: null
---

# BFLYW auf Core 11350 gesperrt

**Gesperrt** · Core 11350

AMX-011 berichtet für BFLYW auf Core 11350 den Fehler 0x80000008. Kapitel 13, 32 und 34 beschreiben andere erfolgreiche Versuche. Bis Ausführungsmodus und Codierungen geklärt sind, gilt das Verbot aus AGENTS.md. Für Summe und Differenz PADDW und PSUBW verwenden. Die gleichnamige Sequenz emuliert PACKSSWB und ist kein BFLYW-Test.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [13-fft.md](../../13-fft.md)
- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [seq/AMX-011.i](../../seq/AMX-011.i)

~~~~

<!-- file ammx/bp-amx-011-v2.md 2053 fbe761549a30148ca3c78d2bd0fb754cbfa72b46fa975bea0eb7bb96c56a80df -->
~~~~markdown
---
title: BFLYW auf Core 11350 gesperrt
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- butterfly
- privilege
- AMX-011
- bflyw
- paddw
- psubw
sources:
- tests/butterfly/README.md
- tests/butterfly/exception/function.txt
- measurements/v5-files/FFT-903.run01.log
- 03-ammx.md
- 13-fft.md
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- seq/AMX-011.i
apollo68080db:
  schema: 1
  id: BP-AMX-011
  version: 2
  in_force: false
  disputed: true
  safety: prohibited
  verification: documented
  harness: null
  superseded_by: null
---

# BFLYW auf Core 11350 gesperrt

**Gesperrt** · Core 11350

AMX-011 berichtet für BFLYW auf Core 11350 den Fehler 0x80000008. Kapitel 13, 32 und 34 beschreiben andere erfolgreiche Versuche. Bis Ausführungsmodus und Codierungen geklärt sind, gilt das Verbot aus AGENTS.md. Für Summe und Differenz PADDW und PSUBW verwenden. Die gleichnamige Sequenz emuliert PACKSSWB und ist kein BFLYW-Test.

Am 01.01.2027 lief FE098A1D (bflyw e1,e0,e2:e3) auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 in einer ausdrücklich genehmigten Ausnahme. Nach Setzen des Apollo-Bits und mit ABI-konformer Übergabe stimmten alle acht Ergebnisse eines Testvektors mit C und PADDW/PSUBW überein. FFT-903 ergab 99-mal zwei und einmal drei Rohtakte. Die Ursache des früheren Fehlers ist ungeklärt. Die Ausnahme ist beendet. Die Sperre gilt weiter.

## Quellen und Grenzen

- [Funktionstest und Messkontext](../../tests/butterfly/README.md)
- [UART und C-Vergleich](../../tests/butterfly/exception/function.txt)
- [FFT-903](../../measurements/v5-files/FFT-903.run01.log)

- [03-ammx.md](../../03-ammx.md)
- [13-fft.md](../../13-fft.md)
- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [seq/AMX-011.i](../../seq/AMX-011.i)

~~~~

<!-- file ammx/bp-amx-011-v3.md 2519 38a402ba5a5c61e5ab94014c1ba780ff2deb14e5f4d55a5ad81cafa273f05c81 -->
~~~~markdown
---
title: BFLYW auf Core 11350 gesperrt
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- butterfly
- privilege
- AMX-011
- bflyw
- paddw
- psubw
sources:
- tests/butterfly/exception/range-result.txt
- tests/butterfly/README.md
- tests/butterfly/exception/function.txt
- measurements/v5-files/FFT-903.run01.log
- 03-ammx.md
- 13-fft.md
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- seq/AMX-011.i
apollo68080db:
  schema: 1
  id: BP-AMX-011
  version: 3
  in_force: false
  disputed: true
  safety: prohibited
  verification: documented
  harness: null
  superseded_by: null
---

# BFLYW auf Core 11350 gesperrt

**Gesperrt** · Core 11350

AMX-011 berichtet für BFLYW auf Core 11350 den Fehler 0x80000008. Kapitel 13, 32 und 34 beschreiben andere erfolgreiche Versuche. Bis Ausführungsmodus und Codierungen geklärt sind, gilt das Verbot aus AGENTS.md. Für Summe und Differenz PADDW und PSUBW verwenden. Die gleichnamige Sequenz emuliert PACKSSWB und ist kein BFLYW-Test.

Am 01.01.2027 lief FE098A1D (bflyw e1,e0,e2:e3) auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 in einer ausdrücklich genehmigten Ausnahme. Nach Setzen des Apollo-Bits und mit ABI-konformer Übergabe stimmten alle acht Ergebnisse eines Testvektors mit C und PADDW/PSUBW überein. FFT-903 ergab 99-mal zwei und einmal drei Rohtakte. Die Ursache des früheren Fehlers ist ungeklärt. Die Ausnahme ist beendet. Die Sperre gilt weiter.

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

## Quellen und Grenzen

- [Grenzwerttest](../../tests/butterfly/exception/range-result.txt)

- [Funktionstest und Messkontext](../../tests/butterfly/README.md)
- [UART und C-Vergleich](../../tests/butterfly/exception/function.txt)
- [FFT-903](../../measurements/v5-files/FFT-903.run01.log)

- [03-ammx.md](../../03-ammx.md)
- [13-fft.md](../../13-fft.md)
- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [seq/AMX-011.i](../../seq/AMX-011.i)

~~~~

<!-- file ammx/bp-amx-011-v4.md 2509 b0a1ab00f5a4cc66aae577a4b795146ba173de6c486d87e5fee9671148d604dc -->
~~~~markdown
---
title: BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- butterfly
- privilege
- AMX-011
- bflyw
- paddw
- psubw
sources:
- tests/butterfly/exception/range-result.txt
- tests/butterfly/README.md
- tests/butterfly/exception/function.txt
- measurements/v5-files/FFT-903.run01.log
- 03-ammx.md
- 13-fft.md
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- seq/AMX-011.i
apollo68080db:
  schema: 1
  id: BP-AMX-011
  version: 4
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 im User-Modus
bei gesetztem Apollo-Bit ($0800) und ABI-konformer Registerübergabe sind diese
vier BFLYW-Formen freigegeben (BP-AMX-011):

- `e1,e0,e2:e3` (`FE098A1D`)
- `e3,e2,e12:e13` (`FE4BA41D`)
- `e5,e0,e12:e13` (`FE4D841D`)
- `e5,e6,e12:e13` (`FE4DE41D`)

Opcode im Listing prüfen. Andere Registerbelegungen, Speicheroperanden und
andere Zielprofile bleiben gesperrt. Bei unklaren Voraussetzungen oder außerhalb
der Freigabe `paddw` und `psubw` verwenden. Der frühere Fehler `0x80000008`
ist weiterhin ungeklärt.

Die Sequenz AMX-011 emuliert PACKSSWB. Sie belegt keine BFLYW-Freigabe. Die Freigabe betrifft die Funktion. FFT-903 misst nur FE098A1D.

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

## Quellen und Grenzen

- [Grenzwerttest](../../tests/butterfly/exception/range-result.txt)

- [Funktionstest und Messkontext](../../tests/butterfly/README.md)
- [UART und C-Vergleich](../../tests/butterfly/exception/function.txt)
- [FFT-903](../../measurements/v5-files/FFT-903.run01.log)

- [03-ammx.md](../../03-ammx.md)
- [13-fft.md](../../13-fft.md)
- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [seq/AMX-011.i](../../seq/AMX-011.i)

~~~~

<!-- file ammx/bp-amx-011-v5.md 2909 0e5f26890301b512852d76ee38e8653be6d48bcb4cd260b17873599699187fd0 -->
~~~~markdown
---
title: BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- butterfly
- privilege
- AMX-011
- bflyw
- paddw
- psubw
sources:
- v7/migration/VECTORS.md
- v7/migration/vec7-results.md
- tests/butterfly/exception/range-result.txt
- tests/butterfly/README.md
- tests/butterfly/exception/function.txt
- measurements/v5-files/FFT-903.run01.log
- 03-ammx.md
- 13-fft.md
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- seq/AMX-011.i
apollo68080db:
  schema: 1
  id: BP-AMX-011
  version: 5
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 im User-Modus
bei gesetztem Apollo-Bit ($0800) und ABI-konformer Registerübergabe sind diese
vier BFLYW-Formen freigegeben (BP-AMX-011):

- `e1,e0,e2:e3` (`FE098A1D`)
- `e3,e2,e12:e13` (`FE4BA41D`)
- `e5,e0,e12:e13` (`FE4D841D`)
- `e5,e6,e12:e13` (`FE4DE41D`)

Opcode im Listing prüfen. Andere Registerbelegungen, Speicheroperanden und
andere Zielprofile bleiben gesperrt. Bei unklaren Voraussetzungen oder außerhalb
der Freigabe `paddw` und `psubw` verwenden. Der frühere Fehler `0x80000008`
ist weiterhin ungeklärt.

Die Sequenz AMX-011 emuliert PACKSSWB. Sie belegt keine BFLYW-Freigabe. Die Freigabe betrifft die Funktion. FFT-903 misst nur FE098A1D.

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

Am 02.01.2027 bestanden auch FFT-003, FFT-004 und FFT-006 mit diesen Opcodes jeweils 1024 Zustandsvergleiche mit C. Auf 11350 bei 92 MHz maßen wir für die vollständigen Sequenzen 17, 15 und 14 Rohtakte je Fenster in vier v7-Läufen. Die Freigabe ist auf die vier genannten Formen begrenzt.

## Quellen und Grenzen

- [BFLYW mit v7](../../v7/migration/VECTORS.md)

- [Grenzwerttest](../../tests/butterfly/exception/range-result.txt)

- [Funktionstest und Messkontext](../../tests/butterfly/README.md)
- [UART und C-Vergleich](../../tests/butterfly/exception/function.txt)
- [FFT-903](../../measurements/v5-files/FFT-903.run01.log)

- [03-ammx.md](../../03-ammx.md)
- [13-fft.md](../../13-fft.md)
- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [seq/AMX-011.i](../../seq/AMX-011.i)

~~~~

<!-- file audio/bp-audio-102-v1.md 805 e1591f40acc95deba5c23bda9b82bebaef0bcfb2e02c5f106336b0747a1153c0 -->
~~~~markdown
---
title: ADPCM nach Kanalmodus auswerten
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- adpcm
- stereo
sources:
- 10-adpcm.md
apollo68080db:
  schema: 1
  id: BP-AUDIO-102
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# ADPCM nach Kanalmodus auswerten

**Quellenbefund** · Core 11350

Fresh15 benötigt im dokumentierten 4-Bit-Vergleich 784 Takte für Stereo gegenüber 1.546 in der Ausgangsfassung. M/S liegt bei 920, Mono bei 729. Für einen Vergleich dieselbe Blockgröße und denselben Kanalmodus verwenden.

## Quellen und Grenzen

- [10-adpcm.md](../../10-adpcm.md)

~~~~

<!-- file audio/bp-audio-103-v1.md 880 efcd1501f55a7ccad9c24974f588ffbc4df2662b43fb1c52205b38070998858d -->
~~~~markdown
---
title: MOVEX im Bitstrom von geschätzten Varianten trennen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- adpcm
- endian
sources:
- 11-adpcm-candidates.md
apollo68080db:
  schema: 1
  id: BP-AUDIO-103
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVEX im Bitstrom von geschätzten Varianten trennen

**Quellenbefund** · Core 11350

Fresh15 liest vier Bytes mit Byte-Tausch per MOVEX.L. Die drei Einsätze je Block gehören zum getesteten Decoder. Eine mögliche VPERM-Entpackung braucht einen eigenen Golden-Test. Ein Ziel unter 700 Takten ist keine Messung.

## Quellen und Grenzen

- [11-adpcm-candidates.md](../../11-adpcm-candidates.md)

~~~~

<!-- file audio/bp-audio-107-v1.md 1425 3d0f469511fe45470b6307c0394429b4f6f3aed4c494ea0c124b79dd25572d3e -->
~~~~markdown
---
title: Overlap-Add und vollständige IMDCT auseinanderhalten
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- imdct
- overlap
- DCT-009
sources:
- 15-mdct.md
- 28-corpus-optimizations.md
- seq/DCT-009.i
- cores/core-11350/logs/DCT-009.run01.log
- cores/core-11350/suites/dsp_opt_logs/DCT-109.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-107
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Overlap-Add und vollständige IMDCT auseinanderhalten

**Quellenbefund** · Core 11350

DCT-009 meldet 23 Rohtakte und nach Abzug von fünf Takten 18 für 18 Samples. Die vollständige gefensterte IMDCT samt Überlappung benötigt laut Projektlauf 795 Takte. Vor einem Vergleich mit DCT-109 die Baseline vereinheitlichen.

## Quellen und Grenzen

- [15-mdct.md](../../15-mdct.md)
- [28-corpus-optimizations.md](../../28-corpus-optimizations.md)
- [seq/DCT-009.i](../../seq/DCT-009.i)
- [cores/core-11350/logs/DCT-009.run01.log](../../cores/core-11350/logs/DCT-009.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
- [cores/core-11350/suites/dsp_opt_logs/DCT-109.run01.log](../../cores/core-11350/suites/dsp_opt_logs/DCT-109.run01.log)

~~~~

<!-- file audio/bp-audio-139-v1.md 1272 e509de5fd238575a6e1e19585bfe43f01592ddd85665d5edca994f36cd4f75b6 -->
~~~~markdown
---
title: Q14 beim Packen prüfen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- imdct
- packing
- MEM-946
- MEM-947
sources:
- 46-a6000-audio.md
- seq/MEM-946.i
- measurements/v5-files/MEM-946.run01.log
- seq/MEM-947.i
- measurements/v5-files/MEM-947.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-139
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Q14 beim Packen prüfen

**Quellenbefund** · Core 12900

Für sechs Eingaben sinkt der Ausschnitt von 46 auf 19 Takte. Bei Verletzung der Q14-Grenzen muss der Decoder neu prüfen und packen. Die Häufigkeit des Rückfalls im Gesamttest berücksichtigen.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-946.i](../../seq/MEM-946.i)
- [measurements/v5-files/MEM-946.run01.log](../../measurements/v5-files/MEM-946.run01.log)
- [seq/MEM-947.i](../../seq/MEM-947.i)
- [measurements/v5-files/MEM-947.run01.log](../../measurements/v5-files/MEM-947.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file audio/bp-audio-140-v1.md 1312 94174e3647b468a7d95b562fec75c1a37bf065c7034bfd2b52edcb6ac0f3083f -->
~~~~markdown
---
title: Tap 0 in E16 bis E23 behalten
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- ring
- buffer
- MEM-958
- MEM-959
sources:
- 46-a6000-audio.md
- seq/MEM-958.i
- measurements/v5-files/MEM-958.run01.log
- seq/MEM-959.i
- measurements/v5-files/MEM-959.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-140
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Tap 0 in E16 bis E23 behalten

**Quellenbefund** · Core 12900

Die Ringverteilung liefert die Werte bereits über VPERM. Der Ausschnitt sinkt von 55 auf 51 Takte trotz niedrigerem IPC. Zusätzliche Kopien würden den Vergleich verändern. Varianten mit Abstand zwei verloren im Gesamttest.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-958.i](../../seq/MEM-958.i)
- [measurements/v5-files/MEM-958.run01.log](../../measurements/v5-files/MEM-958.run01.log)
- [seq/MEM-959.i](../../seq/MEM-959.i)
- [measurements/v5-files/MEM-959.run01.log](../../measurements/v5-files/MEM-959.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file audio/bp-audio-141-v1.md 1356 59a940095ceefe555893d5b762bf05164a0059a8f93dbbadb52eb3a73dc29e16 -->
~~~~markdown
---
title: MP2-Tripel bei festen Adressen nachprüfen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- bitstream
- table
- MEM-976
- MEM-977
sources:
- 46-a6000-audio.md
- seq/MEM-976.i
- measurements/v5-files/MEM-976.run01.log
- seq/MEM-977.i
- measurements/v5-files/MEM-977.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-141
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MP2-Tripel bei festen Adressen nachprüfen

**Quellenbefund** · Core 12900

Der erste Kandidat gewann nur drei von fünf Paaren einer Reihenfolge. Bei kontrollierten Adressen gewann die 9-Bit-Tabelle zehn von zehn Paaren mit rund 1,9 Prozent weniger Zyklen. Der Volltest schließt das Nachfüllen des Bitpuffers ein.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-976.i](../../seq/MEM-976.i)
- [measurements/v5-files/MEM-976.run01.log](../../measurements/v5-files/MEM-976.run01.log)
- [seq/MEM-977.i](../../seq/MEM-977.i)
- [measurements/v5-files/MEM-977.run01.log](../../measurements/v5-files/MEM-977.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file audio/bp-audio-142-v1.md 1000 c21356f3232aa77b13b46b3e50f6a1e6381eef21b5e31690e6eccaf3b9b28d16 -->
~~~~markdown
---
title: ADPCM-Blöcke bündeln
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- adpcm
- batching
sources:
- 47-a6000-adpcm.md
- ../Projects/ADPCM_Decoder/tests/A6000-results.txt
apollo68080db:
  schema: 1
  id: BP-AUDIO-142
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# ADPCM-Blöcke bündeln

**Quellenbefund** · Core 12900

Für 7.680 Frames und 7.680 Byte Puffer sinkt der Median mit demselben korrigierten Kern von 696.149 auf 414.775 Zyklen. Mit aktivierter Registersicherung ergab der Nachtest 412.649. Aus verschiedenen Builds keinen Geschwindigkeitsgewinn des SR-Bits ableiten.

## Quellen und Grenzen

- [47-a6000-adpcm.md](../../47-a6000-adpcm.md)
- [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../../../Projects/ADPCM_Decoder/tests/A6000-results.txt)

~~~~

<!-- file audio/bp-audio-143-v1.md 1510 fabae4d2ac7ee73d36240ccc1324b14129fbcdf4c2daccdafd55803bdee774c9 -->
~~~~markdown
---
title: ADPCM mit direktem Speicheroperanden
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- overflow
- saturation
- MEM-978
- MEM-979
sources:
- 47-a6000-adpcm.md
- ../Projects/ADPCM_Decoder/tests/A6000-results.txt
- seq/MEM-978.i
- measurements/v5-files/MEM-978.run01.log
- seq/MEM-979.i
- measurements/v5-files/MEM-979.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-143
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# ADPCM mit direktem Speicheroperanden

**Quellenbefund** · Core 12900

D6 hält den Bitstrom und D7 den Index. Ohne D0 als Ladehilfe sank der Stereo-Median im Wiederholungstest von 832 auf 782. Im M/S-Pfad muss die vorzeichenbehaftete Überlaufprüfung bleiben. PADDW und PSUBW allein liefern keine Sättigung.

## Quellen und Grenzen

- [47-a6000-adpcm.md](../../47-a6000-adpcm.md)
- [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../../../Projects/ADPCM_Decoder/tests/A6000-results.txt)
- [seq/MEM-978.i](../../seq/MEM-978.i)
- [measurements/v5-files/MEM-978.run01.log](../../measurements/v5-files/MEM-978.run01.log)
- [seq/MEM-979.i](../../seq/MEM-979.i)
- [measurements/v5-files/MEM-979.run01.log](../../measurements/v5-files/MEM-979.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file audio/bp-audio-150-v1.md 1027 47569aec0817de29dc705b9af00ad3e978a17f7e91be161f1278b730783725bf -->
~~~~markdown
---
title: IMDCT spezialisieren und Filterbank einbetten
type: reference
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- mp3
- synthesis
- inlining
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-AUDIO-150
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# IMDCT spezialisieren und Filterbank einbetten

**Entwurf** · Core 12900

Für 6, 12 und 18 Taps entfallen Schleifenentscheidungen. IMDCT36_spec spart laut Nachtrag 8,1 Prozent. FB18_inline entfernt 18 Aufrufe je Granule und spart 1,5 Prozent. MP3 HQ erreicht 8,39× Echtzeit bei 64,50 dB. Die Prozentwerte verschiedener Teilpfade nicht addieren.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)

~~~~

<!-- file audio/bp-audio-151-v1.md 1146 df713834fc668229a15eff1f495c95230c791434d0afdca6fd3d25f49c496629 -->
~~~~markdown
---
title: Bitpuffer im Register halten
type: reference
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- mp2
- bitreader
- gcc
sources:
- 46-a6000-audio.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-AUDIO-151
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Bitpuffer im Register halten

**Entwurf** · Core 12900

MP2_READ hält bptr, bend, bbuf und bbits über vier Frame-Abschnitte bereit. Die ASM-Tripelschleife verlor mit 10.460 gegen 10.040 ms. Der spätere HQ-Gesamtlauf erreichte 9.500 ms bzw. 13,20× Echtzeit. Bei GCC 6.5 die Spezialisierung direkter Zweige vor einem Inline-Helfer mit Laufzeitflag use_q16 im Listing vergleichen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)

~~~~

<!-- file audio/bp-audio-159-v1.md 1381 a00901cc4408d0b54f5bde8b01ebeae285d7994820514b5af5679b53b926b22f -->
~~~~markdown
---
title: Huffman-Präfix und Vorzeichen trennen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- huffman
- prefix
- MEM-907
- MEM-908
sources:
- 46-a6000-audio.md
- seq/MEM-907.i
- measurements/v5-files/MEM-907.run01.log
- seq/MEM-908.i
- measurements/v5-files/MEM-908.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-159
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Huffman-Präfix und Vorzeichen trennen

**Quellenbefund** · Core 12900

Bei konstantem Präfix benötigen die 6- und 9-Bit-Folgen je acht Takte. Das längere Präfix kann bei langen Codes die verfügbaren Vorzeichenbits verdrängen. Die Prüfung umfasst 39.952 Fälle an acht Bitpositionen. Die isolierte Folge enthält keine vollständige Suche.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-907.i](../../seq/MEM-907.i)
- [measurements/v5-files/MEM-907.run01.log](../../measurements/v5-files/MEM-907.run01.log)
- [seq/MEM-908.i](../../seq/MEM-908.i)
- [measurements/v5-files/MEM-908.run01.log](../../measurements/v5-files/MEM-908.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file audio/bp-audio-160-v1.md 1362 8d1ef9022799fe1cf5199bd513974f54d0871cf7044dd7fb79e5200c980f7e53 -->
~~~~markdown
---
title: MP2 vor der Multiplikation zentrieren
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- dequantization
- bounds
- MEM-916
- MEM-917
sources:
- 46-a6000-audio.md
- seq/MEM-916.i
- measurements/v5-files/MEM-916.run01.log
- seq/MEM-917.i
- measurements/v5-files/MEM-917.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-160
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MP2 vor der Multiplikation zentrieren

**Quellenbefund** · Core 12900

Für ungerades L ist 2x + 1 − L gleich 2(x − floor(L/2)). Nach Zentrierung genügt eine Verschiebung um 13 statt 14 Bit. Der größte Betrag war 1.908.874.352 bei 64 Skalen und 17 Quantisierern. Neue Tabellen erfordern eine neue Bereichsprüfung.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-916.i](../../seq/MEM-916.i)
- [measurements/v5-files/MEM-916.run01.log](../../measurements/v5-files/MEM-916.run01.log)
- [seq/MEM-917.i](../../seq/MEM-917.i)
- [measurements/v5-files/MEM-917.run01.log](../../measurements/v5-files/MEM-917.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file audio/bp-audio-162-v1.md 1397 6e4ccc8851070a299f4785801b04676478d830c33bb49e9f983d3d65a14e2bff -->
~~~~markdown
---
title: Rundungsrichtung bei ungeraden Taps umkehren
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- rounding
- pmulh
- MEM-942
- MEM-943
sources:
- 46-a6000-audio.md
- seq/MEM-942.i
- measurements/v5-files/MEM-942.run01.log
- seq/MEM-943.i
- measurements/v5-files/MEM-943.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-162
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Rundungsrichtung bei ungeraden Taps umkehren

**Quellenbefund** · Core 12900

PMULH rundet nach unten. Für die ungeraden Taps den negierten Q15-Koeffizienten speichern und das hohe Produktwort subtrahieren. Beide Varianten benötigen im Ausschnitt 25 Takte. Die geprüfte Koeffizientengrenze ±32767 schließt die problematische Negation von −32768 aus.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-942.i](../../seq/MEM-942.i)
- [measurements/v5-files/MEM-942.run01.log](../../measurements/v5-files/MEM-942.run01.log)
- [seq/MEM-943.i](../../seq/MEM-943.i)
- [measurements/v5-files/MEM-943.run01.log](../../measurements/v5-files/MEM-943.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file audio/bp-audio-164-v1.md 1375 04dbf870a8c591086d894fd4e7d7bbb9575d470bddd6a783f244274196b938c8 -->
~~~~markdown
---
title: DCT-Spiegelung gegen Positionsrauschen prüfen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- dct
- mirror
- MEM-974
- MEM-975
sources:
- 46-a6000-audio.md
- seq/MEM-974.i
- measurements/v5-files/MEM-974.run01.log
- seq/MEM-975.i
- measurements/v5-files/MEM-975.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-164
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# DCT-Spiegelung gegen Positionsrauschen prüfen

**Quellenbefund** · Core 12900

Bei zwei um 64 Bytes versetzten Codepositionen gewann die direkte Spiegelung 18 von 20 Paaren. Die Tickmediane blieben unverändert. Bei MP3 lagen die gemeldeten 0,082 bis 0,106 Prozent nahe dem Kontrollunterschied von 0,072 Prozent. Als Versuch behandeln.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-974.i](../../seq/MEM-974.i)
- [measurements/v5-files/MEM-974.run01.log](../../measurements/v5-files/MEM-974.run01.log)
- [seq/MEM-975.i](../../seq/MEM-975.i)
- [measurements/v5-files/MEM-975.run01.log](../../measurements/v5-files/MEM-975.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file audio/bp-audio-202-v1.md 930 10e8d9679661c008f6e2dcc8d0fa47479fb737cd294089d51e01f6cf9165e654 -->
~~~~markdown
---
title: AUD15 für Musik reservieren
type: example
owner: Rudi7503
status: draft
origin: ai-assisted
basis: [source-code]
components: [saga-audio-arne]
applies_to:
  core: any
  os: [any]
  board: [v4-unicorn]
  mode: [any]
tags: [AUD15, DMA, SFX]
sources: [../Projects/V4_TileShooter/audio16.s]
apollo68080db:
  schema: 1
  id: BP-AUDIO-202
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# AUD15 für Musik reservieren

Der TileShooter legt die Musikschleife auf AUD15 und vergibt AUD0 bis AUD14 zyklisch an kurze Effekte. Eine Effekt-ID bezeichnet einen Tabelleneintrag und ist keine Kanalnummer.

## Nachweis und Grenzen

[Projektquelle](../../../Projects/V4_TileShooter/audio16.s), Zeilen 211 und 382–400. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.

~~~~

<!-- file emac/bp-emac-137-v1.md 1486 0ca252c2d70bd695a050311c6633b1cdfb8dc93ddbbea236cae7e416a8191790 -->
~~~~markdown
---
title: Unabhängige ADDQ mit MACL kombinieren
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- macl
- scheduling
- MEM-919
- MEM-930
- MEM-935
sources:
- 46-a6000-audio.md
- seq/MEM-919.i
- measurements/v5-files/MEM-919.run01.log
- seq/MEM-930.i
- measurements/v5-files/MEM-930.run01.log
- seq/MEM-935.i
- measurements/v5-files/MEM-935.run01.log
apollo68080db:
  schema: 1
  id: BP-EMAC-137
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Unabhängige ADDQ mit MACL kombinieren

**Quellenbefund** · Core 12900

16 MACL benötigen im gemeinsamen Rahmen 27 Takte. Mit unabhängigen ADDQ im Wechsel bleiben es 27, in getrennten Blöcken 37. Die Unabhängigkeit vom Akkumulator ist Voraussetzung.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-919.i](../../seq/MEM-919.i)
- [measurements/v5-files/MEM-919.run01.log](../../measurements/v5-files/MEM-919.run01.log)
- [seq/MEM-930.i](../../seq/MEM-930.i)
- [measurements/v5-files/MEM-930.run01.log](../../measurements/v5-files/MEM-930.run01.log)
- [seq/MEM-935.i](../../seq/MEM-935.i)
- [measurements/v5-files/MEM-935.run01.log](../../measurements/v5-files/MEM-935.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file emac/bp-emac-138-v1.md 1449 456ff540567a1c9fb2e7eefee8226af06baac69e46dd561a67c35db33ca4775b -->
~~~~markdown
---
title: PMULH und MACL im Wechsel verlieren Zeit
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- macl
- pmulh
- MEM-925
- MEM-926
- MEM-931
sources:
- 46-a6000-audio.md
- seq/MEM-925.i
- measurements/v5-files/MEM-925.run01.log
- seq/MEM-926.i
- measurements/v5-files/MEM-926.run01.log
- seq/MEM-931.i
- measurements/v5-files/MEM-931.run01.log
apollo68080db:
  schema: 1
  id: BP-EMAC-138
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PMULH und MACL im Wechsel verlieren Zeit

**Quellenbefund** · Core 12900

Getrennte Blöcke brauchen 38 Takte. Wechselnde Reihenfolge kostet 42 oder 43. Die günstige Paarung mit ADDQ lässt sich hier nicht übertragen.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-925.i](../../seq/MEM-925.i)
- [measurements/v5-files/MEM-925.run01.log](../../measurements/v5-files/MEM-925.run01.log)
- [seq/MEM-926.i](../../seq/MEM-926.i)
- [measurements/v5-files/MEM-926.run01.log](../../measurements/v5-files/MEM-926.run01.log)
- [seq/MEM-931.i](../../seq/MEM-931.i)
- [measurements/v5-files/MEM-931.run01.log](../../measurements/v5-files/MEM-931.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file emac/bp-emac-145-v1.md 1007 230ae261e7416b0261270e9493b6212f4f09088777c273dd384956d8e74d6159 -->
~~~~markdown
---
title: Zwei MACL mit verschiedenen Akkumulatoren
type: reference
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- dual-issue
- macl
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-EMAC-145
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei MACL mit verschiedenen Akkumulatoren

**Entwurf** · Core 12900

Die Mikro-PMU vom 24.12. meldet rund einen Takt für das Paar mit ACC0 und ACC1. Ein zusammengefasster Quad-Load neben Register-MACL erreicht IPC 3,07. Der reale Fensterpfad mit zusätzlichen Loads wurde dennoch langsamer. Nur die geprüften Operandenformen vergleichen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)

~~~~

<!-- file emac/bp-emac-146-v1.md 1016 fc9010f9d4f0076c1b36e034c0992d4a9b05a1a23f64775c64d92e2f0a39ccbf -->
~~~~markdown
---
title: Akkumulatoren unmittelbar nacheinander lesen
type: reference
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- movec
- scheduling
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-EMAC-146
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Akkumulatoren unmittelbar nacheinander lesen

**Entwurf** · Core 12900

Zwei MOVEC benötigen im beschriebenen Test 1,99 Takte. Ein eingeschobenes MOVEA.L erhöht den Wert auf 2,99. ADDA.W für den Zeigerversatz 504 verursachte im 16-Tap-Pfad dagegen keine zusätzlichen Takte. Das ist eine Differenz im Ablauf und keine allgemeine Null-Latenz.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)

~~~~

<!-- file emac/bp-emac-147-v1.md 1090 87ebcfeaeb7e1cb0a45ec74467ff7efe5983886fa98c43b653541d9ea2528847 -->
~~~~markdown
---
title: ACC2 und ACC3 vor Verwendung prüfen
type: pitfall
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- accumulator
- encoding
sources:
- 46-a6000-audio.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-EMAC-147
  version: 1
  in_force: false
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# ACC2 und ACC3 vor Verwendung prüfen

**Warnung** · Core 12900

Die getesteten $4Cxx-Varianten schrieben ACC0 und ACC1. Bei ACC2 und ACC3 blieben die ausgelesenen Werte null. Die bisherige Sammlung nennt auch $2036 und $2436 als erfolglose Varianten. Bei neuen Codierungen getrennte Muster je Akkumulator zurücklesen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)

~~~~

<!-- file fpu/bp-fpu-104-v1.md 1115 3dc2d2704e2a5aa33f46a879c9d835a9944415a768dd57429a5defc0ff11183f -->
~~~~markdown
---
title: 4×4-FPU und Rechenuntergrenze
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- matrix
- latency
- MAT-003
sources:
- 12-matrix.md
- seq/MAT-003.i
- cores/core-11350/logs/MAT-003.run01.log
apollo68080db:
  schema: 1
  id: BP-FPU-104
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 4×4-FPU und Rechenuntergrenze

**Quellenbefund** · Core 11350

Für 64 Multiplikationen und 48 Additionen modelliert das Kapitel 112 Ausgabeschritte und sechs Takte bis zum letzten Ergebnis. MAT-003 benötigt tatsächlich 184 Takte. Beim Vergleich mit Festkomma die geänderte Genauigkeit ausweisen.

## Quellen und Grenzen

- [12-matrix.md](../../12-matrix.md)
- [seq/MAT-003.i](../../seq/MAT-003.i)
- [cores/core-11350/logs/MAT-003.run01.log](../../cores/core-11350/logs/MAT-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file fpu/bp-fpu-105-v1.md 929 61bdd8dc4ce4c5e9963dc88cbedea6d6d4bbb24223eff3a4c3976afcd87bf7d5 -->
~~~~markdown
---
title: FFT-Schmetterlinge ohne BFLYW
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- fft
- butterfly
sources:
- 13-fft.md
- 03-ammx.md
- ../AGENTS.md
apollo68080db:
  schema: 1
  id: BP-FPU-105
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# FFT-Schmetterlinge ohne BFLYW

**Warnung** · Core 11350

Für Radix 2 Real- und Imaginärteile über VPERM gruppieren und Summe und Differenz mit PADDW und PSUBW bilden. Die im FFT-Kapitel genannten Zeiten einer BFLYW-Fassung sind keine Messung dieses Ersatzpfads. Die jeweilige FFT-Größe gegen die passende Referenz prüfen.

## Quellen und Grenzen

- [13-fft.md](../../13-fft.md)
- [03-ammx.md](../../03-ammx.md)
- [../AGENTS.md](../../../AGENTS.md)

~~~~

<!-- file fpu/bp-fpu-106-v1.md 1118 ba1dfd75c60a13542b010a5f39c32646c6a2327f4614c428f02076ad5d7f5370 -->
~~~~markdown
---
title: FDCT in gerade und ungerade Beiträge zerlegen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- dct
- transform
- DCT-001
sources:
- 14-dct.md
- seq/DCT-001.i
- cores/core-11350/logs/DCT-001.run01.log
apollo68080db:
  schema: 1
  id: BP-FPU-106
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# FDCT in gerade und ungerade Beiträge zerlegen

**Quellenbefund** · Core 11350

Bei der 8×8-Transformation zuerst die symmetrischen Eingangspaare in Summen und Differenzen zerlegen. Das Kapitel berichtet für die 2D-FDCT 909 statt 1.174 Takte. Die Sequenz DCT-001 deckt nur eine Teiloperation ab.

## Quellen und Grenzen

- [14-dct.md](../../14-dct.md)
- [seq/DCT-001.i](../../seq/DCT-001.i)
- [cores/core-11350/logs/DCT-001.run01.log](../../cores/core-11350/logs/DCT-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file fpu/bp-fpu-135-v1.md 1172 8d1054882b794f48af34059a2be28889aef50ac59de37d3d72f6bd007c310809 -->
~~~~markdown
---
title: Matrixverfahren über die geforderte Genauigkeit auswählen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- matrix
- precision
- MAT-004
sources:
- 44-matrix-a6000-benchmark.md
- log-v6/MAT-004_a6000.log
- seq-v6/MAT-004.i
apollo68080db:
  schema: 1
  id: BP-FPU-135
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Matrixverfahren über die geforderte Genauigkeit auswählen

**Quellenbefund** · Core 12900

Für 4×4 nennt das Kapitel 57 Takte für 16-Bit-AMMX, 148 für Dual-ACC-Festkomma und 184 für Float. Vor dem Vergleich Skalierung und Überlaufgrenzen festlegen. Diese Formate liefern unterschiedliche numerische Verträge.

## Quellen und Grenzen

- [44-matrix-a6000-benchmark.md](../../44-matrix-a6000-benchmark.md)
- [log-v6/MAT-004_a6000.log](../../log-v6/MAT-004_a6000.log)
- [seq-v6/MAT-004.i](../../seq-v6/MAT-004.i)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-108-v1.md 1130 555bca2bd089538b7727119ac0c06508de2a85000010daed1576249515741a63 -->
~~~~markdown
---
title: JPEG mit ausschließlich DC-Anteil
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- jpeg
- sparse
- DCT-010
sources:
- 16-jpeg.md
- seq/DCT-010.i
- cores/core-11350/logs/DCT-010.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-108
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# JPEG mit ausschließlich DC-Anteil

**Quellenbefund** · Core 11350

Vor der vollständigen IDCT feststellen, ob alle AC-Koeffizienten null sind. Das Kapitel meldet 79 Takte für den DC-Fall und 1.043 für den allgemeinen Pfad mit PACKUSWB. Den Nutzen mit dem tatsächlichen Anteil dünn besetzter Blöcke bestimmen.

## Quellen und Grenzen

- [16-jpeg.md](../../16-jpeg.md)
- [seq/DCT-010.i](../../seq/DCT-010.i)
- [cores/core-11350/logs/DCT-010.run01.log](../../cores/core-11350/logs/DCT-010.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-109-v1.md 1110 e73c2f0879ce46e5a0ddeb9069896029359f9cde703a9d576fb8217bfc0f7c75 -->
~~~~markdown
---
title: MPEG-Vollblock hat eine Fehlertoleranz
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- mpeg
- tolerance
- DCT-011
sources:
- 17-mpeg.md
- seq/DCT-011.i
- cores/core-11350/logs/DCT-011.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-109
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# MPEG-Vollblock hat eine Fehlertoleranz

**Warnung** · Core 11350

Die kombinierte IDCT mit Bewegungskompensation ist mit bis zu 15 LSB Abweichung als PASS aufgeführt. Damit scheidet sie als bitgleiche Referenz aus. Das isolierte Residual-Add und der DC-Sonderfall melden dagegen diff = 0.

## Quellen und Grenzen

- [17-mpeg.md](../../17-mpeg.md)
- [seq/DCT-011.i](../../seq/DCT-011.i)
- [cores/core-11350/logs/DCT-011.run01.log](../../cores/core-11350/logs/DCT-011.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-110-v1.md 1121 2cb1974fdc8ea23583f998ee50a957a4ca5ca5de3e5f0ba81db16078ca07dba6 -->
~~~~markdown
---
title: H.264 mit kombinierter Bewegungskompensation
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- h264
- hadamard
- DCT-012
sources:
- 18-h264.md
- seq/DCT-012.i
- cores/core-11350/logs/DCT-012.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-110
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# H.264 mit kombinierter Bewegungskompensation

**Quellenbefund** · Core 11350

Der kombinierte 4×4-Pfad benötigt laut Kapitel 226 statt 465 Takte bei diff = 0. Die 52 Takte des Hadamard-Kerns gelten nur für diesen Teil. Für den Gesamtvergleich dieselben Referenzpixel und Residuen verwenden.

## Quellen und Grenzen

- [18-h264.md](../../18-h264.md)
- [seq/DCT-012.i](../../seq/DCT-012.i)
- [cores/core-11350/logs/DCT-012.run01.log](../../cores/core-11350/logs/DCT-012.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-111-v1.md 1177 acdaa498af5763b3925a111d2d75e7a3426a7ff87db7a0db5d9b72de6ad11cac -->
~~~~markdown
---
title: Blit-Verfahren nach Kachelgröße wählen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- sprite
- tiling
- BLT-001
sources:
- 19-sprite-blit.md
- seq/BLT-001.i
- cores/core-11350/logs/BLT-001.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-111
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Blit-Verfahren nach Kachelgröße wählen

**Quellenbefund** · Core 11350

Bei 8×8 bis 128×128 lag die diskrete MOVE16-Kopie im Kacheltest vor der Scanline-Schleife. Für die Auswahl kleine Einzelkopien, gekachelte Flächen und Zielversatz getrennt messen. Der Durchsatz eines Vollbilds beschreibt kleine Sprites nur unzureichend.

## Quellen und Grenzen

- [19-sprite-blit.md](../../19-sprite-blit.md)
- [seq/BLT-001.i](../../seq/BLT-001.i)
- [cores/core-11350/logs/BLT-001.run01.log](../../cores/core-11350/logs/BLT-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-112-v1.md 1270 092ffb55b4aa28ddb2e89f29d1cec02df2eae15107b255f0e47515c2e4a1a82c -->
~~~~markdown
---
title: Transparente Pixel beim Schreiben auslassen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- transparency
- storeilm
- BLT-002
sources:
- 20-sprite-transparency.md
- 27-hurrican-blitting.md
- seq/BLT-002.i
- cores/core-11350/logs/BLT-002.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-112
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Transparente Pixel beim Schreiben auslassen

**Quellenbefund** · Core 11350

STOREILM kann transparente Bytes vom Schreiben ausschließen. Damit entfällt im gezeigten Pfad das vorherige Lesen des Ziels. Mit gemischten Masken und kurzen Resten prüfen, ob alle ausgelassenen Zielbytes unverändert bleiben.

## Quellen und Grenzen

- [20-sprite-transparency.md](../../20-sprite-transparency.md)
- [27-hurrican-blitting.md](../../27-hurrican-blitting.md)
- [seq/BLT-002.i](../../seq/BLT-002.i)
- [cores/core-11350/logs/BLT-002.run01.log](../../cores/core-11350/logs/BLT-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-113-v1.md 1397 3aabdaa3dfa31de3585cd7249dcf4e635b5f093d7c5de74e5cd4a12feee644da -->
~~~~markdown
---
title: PMULA mit inverser Alpha-Konvention
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- pmula
- alpha
- BLT-003
sources:
- 21-sprite-alpha-pmula.md
- 22-sprite-alpha-pmula-golden.md
- cores/core-11350/golden/pmula_golden.log
- seq/BLT-003.i
- cores/core-11350/logs/BLT-003.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-113
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PMULA mit inverser Alpha-Konvention

**Quellenbefund** · Core 11350

Bei Alpha 0 gilt aRGB, bei 255 bRGB. Dazwischen gilt pro Kanal min(255, aRGB + ((alpha × bRGB) >> 8)). Das Ergebnis hat ein Nullbyte an der Alphaposition. Der Golden-Test umfasst alle 256 Faktoren und 10.000 Zufallsvektoren.

## Quellen und Grenzen

- [21-sprite-alpha-pmula.md](../../21-sprite-alpha-pmula.md)
- [22-sprite-alpha-pmula-golden.md](../../22-sprite-alpha-pmula-golden.md)
- [cores/core-11350/golden/pmula_golden.log](../../cores/core-11350/golden/pmula_golden.log)
- [seq/BLT-003.i](../../seq/BLT-003.i)
- [cores/core-11350/logs/BLT-003.run01.log](../../cores/core-11350/logs/BLT-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-114-v1.md 1096 d461cd78e79bccba8c758883f6bc6fbd8060d71a2ceb0901d66d531c9d194de1 -->
~~~~markdown
---
title: RGB565 benötigt eine eigene Referenz
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- rgb565
- precision
sources:
- 23-rgb565-alpha.md
- cores/core-11350/golden/rgb565_alpha.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-114
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# RGB565 benötigt eine eigene Referenz

**Quellenbefund** · Core 11350

Rot und Blau besitzen fünf Bits, Grün sechs. Die skalare Suite prüft diese Aufteilung. Direktes PMULA auf gepackten RGB565-Bytes würde Kanalgrenzen mischen. Kapitel 45 dokumentiert separat den Weg über entpackte Kanäle auf Core 12900.

## Quellen und Grenzen

- [23-rgb565-alpha.md](../../23-rgb565-alpha.md)
- [cores/core-11350/golden/rgb565_alpha.log](../../cores/core-11350/golden/rgb565_alpha.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-115-v1.md 1409 37538a9a3089fdc0f17f53ded535d8b236e834cb56fd77fccce4ee35739c0376 -->
~~~~markdown
---
title: PMULA mit Speicheroperand vergleichen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- unroll
- blending
- BLT-004
- BLT-005
sources:
- 24-pmula-unroll-256.md
- 25-pmula-fullhd.md
- seq/BLT-004.i
- cores/core-11350/logs/BLT-004.run01.log
- seq/BLT-005.i
- cores/core-11350/logs/BLT-005.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-115
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PMULA mit Speicheroperand vergleichen

**Quellenbefund** · Core 11350

Für 32 Byte sinkt der Aufwand beim vierfach entrollten Kern von 16 auf 13 Takte mit Memory-VEA. Das entspricht 1,625 Takten je Pixel im Block. Für das Full-HD-Bild nennt Kapitel 25 dagegen 3,103 Takte je Pixel.

## Quellen und Grenzen

- [24-pmula-unroll-256.md](../../24-pmula-unroll-256.md)
- [25-pmula-fullhd.md](../../25-pmula-fullhd.md)
- [seq/BLT-004.i](../../seq/BLT-004.i)
- [cores/core-11350/logs/BLT-004.run01.log](../../cores/core-11350/logs/BLT-004.run01.log)
- [seq/BLT-005.i](../../seq/BLT-005.i)
- [cores/core-11350/logs/BLT-005.run01.log](../../cores/core-11350/logs/BLT-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-117-v1.md 1009 b7733411f037517a7cc79e27c9abbf8f55e497671c67ac66da2791022922ab4e -->
~~~~markdown
---
title: Nullblöcke nur bei teurer Zielarbeit überspringen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- hurrican
- transparency
sources:
- 27-hurrican-blitting.md
- log-v6/HUR-057.log
- log-v6/HUR-060.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-117
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Nullblöcke nur bei teurer Zielarbeit überspringen

**Quellenbefund** · Core 11350

HUR-060 verlor beim BlitKey gegen direktes STOREILM. Bei BlitAdd vermied HUR-057 für leere Acht-Pixel-Gruppen das Lesen und Schreiben des Ziels. Die Verteilung leerer Gruppen im realen Level mitmessen.

## Quellen und Grenzen

- [27-hurrican-blitting.md](../../27-hurrican-blitting.md)
- [log-v6/HUR-057.log](../../log-v6/HUR-057.log)
- [log-v6/HUR-060.log](../../log-v6/HUR-060.log)

~~~~

<!-- file graphics/bp-graphics-118-v1.md 1133 61e44f6759d3433ff49ac1c50ef68ac5b8530e3dd6bc117648a0089550920fea -->
~~~~markdown
---
title: Quantisierung der Schockwelle vergleichen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- hurrican
- shockwave
- rounding
sources:
- 27-hurrican-blitting.md
- measurements/v5-files/Hurrican-Schockwelle-Vorberechnet-AB.csv
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-118
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Quantisierung der Schockwelle vergleichen

**Quellenbefund** · Core 12900

Vor dem Addieren auf RGB565 zu reduzieren ändert die Rundung. Beide Varianten stimmen mit ihrer eigenen C-Referenz überein, unterscheiden sich aber an 26.398 bis 45.544 von 307.200 Pixeln um maximal eine Kanalstufe. Der feste Ringmittelpunkt deckt bewegte Spielszenen nicht ab.

## Quellen und Grenzen

- [27-hurrican-blitting.md](../../27-hurrican-blitting.md)
- [measurements/v5-files/Hurrican-Schockwelle-Vorberechnet-AB.csv](../../measurements/v5-files/Hurrican-Schockwelle-Vorberechnet-AB.csv)

~~~~

<!-- file graphics/bp-graphics-125-v1.md 1102 83911e5a40b4167c1ec7494cdd04b385e2e096824a6534d4d6cc65db6d5c4a4d -->
~~~~markdown
---
title: SAGA-Bandbreite unter aktiver Ausgabe messen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- saga-video-isabelle
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- saga
- bandwidth
- dma
sources:
- 35-saga-display-and-bandwidth.md
- log-v6/SAGA-BW-001.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-125
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# SAGA-Bandbreite unter aktiver Ausgabe messen

**Quellenbefund** · Core 11350

Die Display-DMA konkurriert mit den Speicherzugriffen des Renderers. Modus, Farbtiefe, Quell- und Zielbereich sowie Bildausgabe beim Vergleich festhalten. Das Umschalten des Bildzeigers und das Erzeugen eines Bilds separat messen.

## Quellen und Grenzen

- [35-saga-display-and-bandwidth.md](../../35-saga-display-and-bandwidth.md)
- [log-v6/SAGA-BW-001.log](../../log-v6/SAGA-BW-001.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-126-v1.md 954 65f8cf8b11c53ac150b535aa89e8f660ce9891eaad7e0c46754ad1517143e9c9 -->
~~~~markdown
---
title: VBL an den tatsächlichen Grafikmodus binden
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- saga-video-isabelle
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- vbl
- triple-buffering
sources:
- 36-vbl-frequencies-and-triple-buffering.md
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-126
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# VBL an den tatsächlichen Grafikmodus binden

**Quellenbefund** · Core 11350

Im dokumentierten Test lagen der native Modus bei 49,49 Hz und Modus $02 bei 59,49 Hz. Das Bildbudget aus dem gemessenen Intervall ableiten. Bei drei Puffern zwischen angezeigtem, fertigem und gerade beschriebenem Puffer unterscheiden.

## Quellen und Grenzen

- [36-vbl-frequencies-and-triple-buffering.md](../../36-vbl-frequencies-and-triple-buffering.md)

~~~~

<!-- file graphics/bp-graphics-127-v1.md 1102 e7cc4364457b7ab78b2bee45d43e6dc0b1db3b8ef5762c4f6b80f0d82ee30364 -->
~~~~markdown
---
title: W2 tauscht Speicher gegen weniger Umwandlungen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- water
- texture
sources:
- 37-water-ammx.md
- log-v6/W2-G16.run01.log
- log-v6/W2-P16.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-127
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# W2 tauscht Speicher gegen weniger Umwandlungen

**Quellenbefund** · Core 12900

W2 entpackt zwei 256×256-Texturen vorab in 32-Bit-Puffer. Das kostet 524.416 zusätzliche Bytes einschließlich Reserve. Im Fischvergleich fällt DrawFrame von 14,5985 auf 13,3282 ms bei gleicher Bildrate.

## Quellen und Grenzen

- [37-water-ammx.md](../../37-water-ammx.md)
- [log-v6/W2-G16.run01.log](../../log-v6/W2-G16.run01.log)
- [log-v6/W2-P16.run01.log](../../log-v6/W2-P16.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-130-v1.md 1056 aeab8757653f84c6d6f4cf98794e8359c401fa85551173f15c66955f46d8122d -->
~~~~markdown
---
title: W4 spart Quelldaten ohne gesicherten Zeitgewinn
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- texture
- reuse
sources:
- 39-water-reuse.md
- log-v6/W4-REUSE.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-130
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# W4 spart Quelldaten ohne gesicherten Zeitgewinn

**Quellenbefund** · Core 12900

Bei fünf vollen Perioden sinkt das theoretische Lesevolumen der beiden Schichten von 5.120 auf 512 Bytes. Im Lauf A benötigt REUSE trotzdem 8,5147 statt 8,4361 ms. Die individuellen Hintergründe bleiben pro Zielblock zu bearbeiten.

## Quellen und Grenzen

- [39-water-reuse.md](../../39-water-reuse.md)
- [log-v6/W4-REUSE.run01.log](../../log-v6/W4-REUSE.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-133-v1.md 1014 218a1ab111dd4a6a483efd5edcfa8de05a159bdee93b9709d66104226f27591d -->
~~~~markdown
---
title: W5a mischt die Wasserphase vorab
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- premix
- texture
sources:
- 42-water-premix.md
- log-v6/W5-MIX.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-133
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# W5a mischt die Wasserphase vorab

**Quellenbefund** · Core 12900

Im Vergleich a sinkt die Wasserzeit von 8,3598 auf 6,4059 ms. Beide Varianten bestehen je 7.168 Fälle einschließlich 128 Phasen gegen die RGB565-Referenz. Bei dynamischen Texturen auch die Aktualisierungskosten einrechnen.

## Quellen und Grenzen

- [42-water-premix.md](../../42-water-premix.md)
- [log-v6/W5-MIX.run01.log](../../log-v6/W5-MIX.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-134-v1.md 1021 8ada9acd9fb1d76453631196699021b9790373db65e1765b30728cce9a9ea820 -->
~~~~markdown
---
title: W6 kombiniert direkten Zugriff und geteilte Oberfläche
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- water
- strips
sources:
- 43-water-strips.md
- log-v6/W6-SPLIT.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-134
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# W6 kombiniert direkten Zugriff und geteilte Oberfläche

**Quellenbefund** · Core 12900

Modus 5 senkt DrawWater von 6,4827 auf 6,1783 ms. Die zeilenweise Variante 7 benötigt 6,6306 ms. Der isolierte SPLIT-Gewinn von 26,3 Prozent betrifft nur den Oberflächenabschnitt.

## Quellen und Grenzen

- [43-water-strips.md](../../43-water-strips.md)
- [log-v6/W6-SPLIT.run01.log](../../log-v6/W6-SPLIT.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-136-v1.md 1129 4681a00c3f931b2775010350ea5c9eda4a3c3b4714909d5781dd45ee9cda6f2e -->
~~~~markdown
---
title: PMULA nach dem Entpacken von RGB565
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- lamp
- pmula
- rgb565
sources:
- 45-soft-lamp-pmula.md
- 23-rgb565-alpha.md
- log-v6/LAMP-PMULA.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-136
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PMULA nach dem Entpacken von RGB565

**Quellenbefund** · Core 12900

Kanäle durch Bitreplikation erweitern, nach der Multiplikation abschneiden und die Faktoren 0 und 255 separat nachbilden. Die C-Gegenprobe umfasst 16.384 Pixel und alle Faktoren. Die weiche und gestufte Maske unterscheiden sich optisch.

## Quellen und Grenzen

- [45-soft-lamp-pmula.md](../../45-soft-lamp-pmula.md)
- [23-rgb565-alpha.md](../../23-rgb565-alpha.md)
- [log-v6/LAMP-PMULA.run01.log](../../log-v6/LAMP-PMULA.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file graphics/bp-graphics-144-v1.md 1363 e8f61cc82e40d9c9cc1bc85194acf0d7f9115b910dc4c0e9d145321526989913 -->
~~~~markdown
---
title: UNPACK1632 mit separatem Lesezeiger
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- unpack
- postincrement
sources:
- 27-hurrican-blitting.md
- measurements/v5-files/Hurrican-Cave-Postincrement.csv
- measurements/v5-files/LINE0-PRE.post1.log
- measurements/v5-files/LINE0-POST.post1.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-144
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# UNPACK1632 mit separatem Lesezeiger

**Quellenbefund** · Core 12900

Auf dem A6000 verkürzt Postinkrement statt fester Versätze den Lampenpass von 6,226 auf 3,851 ms bei 640×480. Der Kern liest acht Bytes je UNPACK in zwei 64-Bit-Register. Den zusätzlichen Adressregistersatz sichern und bei In-place-Verarbeitung ungelesene Daten schützen.

## Quellen und Grenzen

- [27-hurrican-blitting.md](../../27-hurrican-blitting.md)
- [measurements/v5-files/Hurrican-Cave-Postincrement.csv](../../measurements/v5-files/Hurrican-Cave-Postincrement.csv)
- [measurements/v5-files/LINE0-PRE.post1.log](../../measurements/v5-files/LINE0-PRE.post1.log)
- [measurements/v5-files/LINE0-POST.post1.log](../../measurements/v5-files/LINE0-POST.post1.log)

~~~~

<!-- file graphics/bp-graphics-154-v1.md 1295 59aef1ffedce1465580b598cc04fde4344028ba71e8fe0c10e07450b826c9d9b -->
~~~~markdown
---
title: Spielzustand und Reihenfolge kontrollieren
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- profiling
- gameplay
sources:
- 42-water-premix.md
- 43-water-strips.md
- 45-soft-lamp-pmula.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-154
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Spielzustand und Reihenfolge kontrollieren

**Quellenbefund** · Methodik

Einen reproduzierbaren Eingabeverlauf aufzeichnen. Varianten im selben Programm nach Warmup in beiden Reihenfolgen prüfen. Bildintervall, DrawFrame und den einzelnen Effekt mit Mittelwert, p95 und Ausreißern erfassen. Kontrollbilder außerhalb der Messung vergleichen. Für Stunt Car Racer zuerst Darstellung, Kopie und Spielupdate trennen.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

## Quellen und Grenzen

- [42-water-premix.md](../../42-water-premix.md)
- [43-water-strips.md](../../43-water-strips.md)
- [45-soft-lamp-pmula.md](../../45-soft-lamp-pmula.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)

~~~~

<!-- file graphics/bp-graphics-201-v1.md 1014 9de7b52153cf8417eeaf02c270745553db89ccdcd7daf8be69898e0752a51eac -->
~~~~markdown
---
title: RGB888-Kacheln nach Deckkraft trennen
type: example
owner: Rudi7503
status: draft
origin: ai-assisted
basis: [source-code]
components: [saga-video-isabelle]
applies_to:
  core: any
  os: [any]
  board: [v4-unicorn]
  mode: [any]
tags: [PRX2, MOVE16, STOREILM]
sources: [../Projects/V4_TileShooter/parallax24.s]
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-201
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# RGB888-Kacheln nach Deckkraft trennen

Eine volle Zeile mit 16 RGB888-Pixeln umfasst 48 Bytes. blit_tile_op16 kopiert sie mit drei MOVE16. blit_tile_key16 schreibt bei Magenta als Farbschlüssel mit STOREILM und Masken. Für angeschnittene Kacheln gilt ein eigener Pfad.

## Nachweis und Grenzen

[Projektquelle](../../../Projects/V4_TileShooter/parallax24.s), Zeilen 822–901. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.

~~~~

<!-- file hardware/bp-io-203-v1.md 992 143204cf06dda44eb70127e213f93c90b6abee375c76faac9a515776b72992c1 -->
~~~~markdown
---
title: I2C-Wartezeit für den ESP32 anpassen
type: example
owner: Rudi7503
status: draft
origin: ai-assisted
basis: [source-code]
components: [hardware]
applies_to:
  core: any
  os: [any]
  board: [any]
  mode: [any]
tags: [I2C, ESP32, backoff]
sources: [../Projects/I2C-test/v4_master/v4_master.h]
apollo68080db:
  schema: 1
  id: BP-IO-203
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# I2C-Wartezeit für den ESP32 anpassen

Der Master beginnt vor dem Lesen bei 2000 µs. Bei Framing-Fehlern verdoppelt V4_WAIT_BACKOFF die Wartezeit bis 100000 µs und merkt sie für Folgetransaktionen. BUSY wird gesondert behandelt. Die Werte gelten für dieses Protokoll.

## Nachweis und Grenzen

[Projektquelle](../../../Projects/I2C-test/v4_master/v4_master.h), Zeilen 26–48. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.

~~~~

<!-- file hardware/bp-io-204-v1.md 1029 f6f6441398a70d0f47e291fd7f5445ae6ce495a0c3d7fad983035444a6c82ccb -->
~~~~markdown
---
title: BT-Joy protokolliert Tastenwechsel
type: example
owner: Rudi7503
status: draft
origin: ai-assisted
basis: [source-code]
components: [hardware]
applies_to:
  core: any
  os: [any]
  board: [any]
  mode: [any]
tags: [BT-Joy, joystick, debug]
sources: [../Projects/BT-Joy/v4_master/v4_debug.c]
apollo68080db:
  schema: 1
  id: BP-IO-204
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# BT-Joy protokolliert Tastenwechsel

In v4_dbg_input zuerst den vorherigen Eingabestatus in eine lokale Kopie retten. Erst dann s_in_alt aktualisieren und die Differenz zur Kopie bilden. Sonst bleibt der Vergleich ohne Änderung. Das erklärt fehlende Tastenmeldungen. Die Ursache des MUI-Absturzes bleibt offen.

## Nachweis und Grenzen

[Projektquelle](../../../Projects/BT-Joy/v4_master/v4_debug.c), Zeilen 867–872. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.

~~~~

<!-- file memory/bp-mem-001-v1.md 1062 8933dec453abd1af5615da09b5fcdce18ae18214236230907ed71d5bc6131bec -->
~~~~markdown
---
title: Zwei Long-Writes an einer Quad-Grenze ausrichten
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- alignment
- writes
- MEM-001
sources:
- 06-memory.md
- seq/MEM-001.i
- cores/core-11350/logs/MEM-001.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei Long-Writes an einer Quad-Grenze ausrichten

**Quellenbefund** · Core 11350

Bei zwei Long-Stores zuerst die Zieladresse modulo acht variieren. Ein geteilter Acht-Byte-Block kann andere Kosten haben als ein ausgerichteter.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-001.i](../../seq/MEM-001.i)
- [cores/core-11350/logs/MEM-001.run01.log](../../cores/core-11350/logs/MEM-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-mem-002-v1.md 1115 5e8e4cecb8a42df24a2237ea5005aba6c6d9d432222abad1ec9ebb13148f676f -->
~~~~markdown
---
title: TOUCH mit 12–15 Takten Vorlauf
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- prefetch
- distance
- MEM-002
sources:
- 06-memory.md
- seq/MEM-002.i
- cores/core-11350/logs/MEM-002.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# TOUCH mit 12–15 Takten Vorlauf

**Quellenbefund** · Core 11350

Die Empfehlung von 12–15 Takten Vorlauf für TOUCH ist ein Startwert. Mit identischem Datenstrom gegen eine Schleife ohne TOUCH messen. Der Spielversuch in Kapitel 38 betrifft einen anderen Core. MEM-002 misst nur TOUCH selbst.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-002.i](../../seq/MEM-002.i)
- [cores/core-11350/logs/MEM-002.run01.log](../../cores/core-11350/logs/MEM-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-mem-003-v1.md 1076 eb8e3bc65cca05c468ffa25a52423b3212911475f7acf0b8630c1c7695487bec -->
~~~~markdown
---
title: Sequentielle Loads lösen den Auto-Prefetch aus
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- streaming
- prefetch
- MEM-003
sources:
- 06-memory.md
- seq/MEM-003.i
- cores/core-11350/logs/MEM-003.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Sequentielle Loads lösen den Auto-Prefetch aus

**Quellenbefund** · Core 11350

Lineare Loads dienen als Kontrolle für automatisches Prefetching. Beim Vergleich mit Sprüngen durch den Puffer Arbeitsmenge und Cachezustand konstant halten.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-003.i](../../seq/MEM-003.i)
- [cores/core-11350/logs/MEM-003.run01.log](../../cores/core-11350/logs/MEM-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-mem-004-v1.md 1052 ec526f069d22951311887fccf2a55552791add9c0c3e4fc88b8e2c23fbf7b6b1 -->
~~~~markdown
---
title: 32-Byte-Burst mit acht Long-Loads füllen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- burst
- cacheline
- MEM-004
sources:
- 06-memory.md
- seq/MEM-004.i
- cores/core-11350/logs/MEM-004.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 32-Byte-Burst mit acht Long-Loads füllen

**Quellenbefund** · Core 11350

Acht Long-Loads verbrauchen 32 Byte. Für die Bandbreite unterscheiden, ob die Gruppe innerhalb einer Cacheline liegt oder eine Grenze überschreitet.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-004.i](../../seq/MEM-004.i)
- [cores/core-11350/logs/MEM-004.run01.log](../../cores/core-11350/logs/MEM-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-mem-005-v1.md 1066 3f2cc970a54991931e9ecb68b8b6eb65189973bf670cd2f45c33bdc25ab3bd25 -->
~~~~markdown
---
title: 64-Bit-Load/Store statt zweier 32-Bit-Zugriffe
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- quad
- transfer
- MEM-005
sources:
- 06-memory.md
- seq/MEM-005.i
- cores/core-11350/logs/MEM-005.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 64-Bit-Load/Store statt zweier 32-Bit-Zugriffe

**Quellenbefund** · Core 11350

Einen 64-Bit-Zugriff mit zwei Long-Zugriffen auf dieselben acht Bytes vergleichen. Die Halbierung der Befehlszahl allein belegt keine verdoppelte Datenrate.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-005.i](../../seq/MEM-005.i)
- [cores/core-11350/logs/MEM-005.run01.log](../../cores/core-11350/logs/MEM-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-memory-116-v1.md 834 0d2e0a730482db124c774118a407875beb171cd10d6e4784060e97ffbb784bd3 -->
~~~~markdown
---
title: Tabelle und direkte Berechnung vergleichen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- lookup
- cache
sources:
- 26-coding-guidelines.md
apollo68080db:
  schema: 1
  id: BP-MEMORY-116
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Tabelle und direkte Berechnung vergleichen

**Quellenbefund** · Methodik

Bei datenabhängigen Tabellenzugriffen zusätzlich eine Rechenvariante bauen. Arbeitsmenge und Zugriffsmuster variieren. Die im Kapitel genannten zehn Rechentakte sind eine Faustregel und keine feste Speicherlatenz.

## Quellen und Grenzen

- [26-coding-guidelines.md](../../26-coding-guidelines.md)

~~~~

<!-- file memory/bp-memory-121-v1.md 1027 01aff672ea57cb8e4f0a089fffdde974422aa2e5123bfeb85f54f9435d437d8b -->
~~~~markdown
---
title: Negative Nettozeit bei STR-001
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- string
- baseline
sources:
- 30-memory-string-sorting.md
- cores/core-11350/suites/str_logs/STR-001.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-121
  version: 1
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Negative Nettozeit bei STR-001

**Offener Widerspruch** · Core 11350

Der Acht-Zeichen-Kern meldet vier Rohtakte und nach Baseline-Abzug minus einen Takt. Das ist keine physische Latenz. Die angegebenen 0,50 Takte pro Zeichen stammen vom Rohwert. Für kurze Kerne mehr Arbeit pro Messung bündeln.

## Quellen und Grenzen

- [30-memory-string-sorting.md](../../30-memory-string-sorting.md)
- [cores/core-11350/suites/str_logs/STR-001.run01.log](../../cores/core-11350/suites/str_logs/STR-001.run01.log)

~~~~

<!-- file memory/bp-memory-128-v1.md 797 f7722849b70c9bbf0fe62bcefc8e81df0c722101389cfa0457530b9ba2171c6a -->
~~~~markdown
---
title: TOUCH im Fischvergleich
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- touch
- prefetch
sources:
- 38-water-touch.md
apollo68080db:
  schema: 1
  id: BP-MEMORY-128
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# TOUCH im Fischvergleich

**Quellenbefund** · Core 12900

Im Lauf a steigt die Wasserzeit mit W3a von 8,3041 auf 8,8971 ms trotz höherem IPC. Die Zahl der Aufrufe variiert. Das Ergebnis gilt für den Spielpfad und erlaubt keine genaue Zuordnung zu einzelnen Cachezugriffen.

## Quellen und Grenzen

- [38-water-touch.md](../../38-water-touch.md)

~~~~

<!-- file memory/bp-memory-132-v1.md 1121 a26a293817b1ad3214e8cba0bf0f3a40516e546af48c89eaa8134ea5edf82fac -->
~~~~markdown
---
title: MOVE32 kopiert in den geprüften Formen 16 Bytes
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- move32
- stride
sources:
- 41-move-family.md
- log-v6/MF-M32.run01.log
- log-v6/MF-R32.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-132
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# MOVE32 kopiert in den geprüften Formen 16 Bytes

**Warnung** · Core 12900

Je 1.024 Adresskombinationen ergaben bei MOVE8, MOVE16 und MOVE32 die Breiten 8, 16 und 16 Bytes. Auch die Zeiger stiegen entsprechend. Eine Schleifenrechnung mit 32 Bytes würde bei der letzten Codierung die Hälfte auslassen.

## Quellen und Grenzen

- [41-move-family.md](../../41-move-family.md)
- [log-v6/MF-M32.run01.log](../../log-v6/MF-M32.run01.log)
- [log-v6/MF-R32.run01.log](../../log-v6/MF-R32.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-memory-158-v1.md 1403 3f77e54a031fb284a28eef60c90d834ddb0129a81dd7e334f892701f0e876c5a -->
~~~~markdown
---
title: Zwei kurze Datenströme beim Löschen vergleichen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- streaming
- prefetch
- MEM-901
- MEM-902
sources:
- 46-a6000-audio.md
- seq/MEM-901.i
- measurements/v5-files/MEM-901.run01.log
- seq/MEM-902.i
- measurements/v5-files/MEM-902.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-158
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei kurze Datenströme beim Löschen vergleichen

**Quellenbefund** · Core 12900

Acht Stores auf zwei Bereiche von je 32 Bytes liefern in beiden Anordnungen einen Median von zehn Takten. Beim Wechsel der Bereiche steigt das Maximum auf 51. Die Ursache ist offen. Der kurze Test entscheidet die Apollo-Empfehlung zu getrennten großen Schleifen nicht.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-901.i](../../seq/MEM-901.i)
- [measurements/v5-files/MEM-901.run01.log](../../measurements/v5-files/MEM-901.run01.log)
- [seq/MEM-902.i](../../seq/MEM-902.i)
- [measurements/v5-files/MEM-902.run01.log](../../measurements/v5-files/MEM-902.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-memory-161-v1.md 1575 30c04b3abe5b2d51c0673873970a2c69cacf5f9e31a960c31a6e4a82c248f59f -->
~~~~markdown
---
title: Nächste Ringadresse zwischen Vektoroperationen bilden
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- ring
- scheduling
- MEM-936
- MEM-937
- MEM-938
sources:
- 46-a6000-audio.md
- seq/MEM-936.i
- measurements/v5-files/MEM-936.run01.log
- seq/MEM-937.i
- measurements/v5-files/MEM-937.run01.log
- seq/MEM-938.i
- measurements/v5-files/MEM-938.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-161
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Nächste Ringadresse zwischen Vektoroperationen bilden

**Quellenbefund** · Core 12900

Dieselben Befehle brauchen mit der Adresse am Ende 32, zwischen Gruppen 29 und zwischen Einzelbefehlen 28 Takte. Nach dem ersten LOAD ist der Versatz für den Folgeblock unabhängig. Den Effekt mit sämtlichen 16 Blöcken kontrollieren.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-936.i](../../seq/MEM-936.i)
- [measurements/v5-files/MEM-936.run01.log](../../measurements/v5-files/MEM-936.run01.log)
- [seq/MEM-937.i](../../seq/MEM-937.i)
- [measurements/v5-files/MEM-937.run01.log](../../measurements/v5-files/MEM-937.run01.log)
- [seq/MEM-938.i](../../seq/MEM-938.i)
- [measurements/v5-files/MEM-938.run01.log](../../measurements/v5-files/MEM-938.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-memory-163-v1.md 1351 d849cb3bc0a8e145a4dd3865ed0b84dd366dd44267d282268edbda0e478ccf5a -->
~~~~markdown
---
title: Ringzeile im Acht-Byte-Raster schreiben
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- alignment
- stores
- MEM-954
- MEM-955
sources:
- 46-a6000-audio.md
- seq/MEM-954.i
- measurements/v5-files/MEM-954.run01.log
- seq/MEM-955.i
- measurements/v5-files/MEM-955.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-163
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Ringzeile im Acht-Byte-Raster schreiben

**Quellenbefund** · Core 12900

Die Stores sinken von 45 auf 42 Takte. Im Volltest spart MP3 mit der geänderten Ringverwaltung 0,30 bis 0,38 Prozent. Alle 819.200 geprüften Wörter stimmen mit C überein. Aus dem Store-Ausschnitt allein folgt dieser Gesamtgewinn nicht.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-954.i](../../seq/MEM-954.i)
- [measurements/v5-files/MEM-954.run01.log](../../measurements/v5-files/MEM-954.run01.log)
- [seq/MEM-955.i](../../seq/MEM-955.i)
- [measurements/v5-files/MEM-955.run01.log](../../measurements/v5-files/MEM-955.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-pat-001-v1.md 1052 b6bc4e29d0188be758543572dc55e7c392f31af41f5cfb67543706b4367ef1a8 -->
~~~~markdown
---
title: Kopierschleife mit 16 Byte pro Iteration
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- copy
- loop
- PAT-001
sources:
- 07-patterns.md
- seq/PAT-001.i
- cores/core-11350/logs/PAT-001.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Kopierschleife mit 16 Byte pro Iteration

**Quellenbefund** · Core 11350

Für den 16-Byte-Kopierkern zuerst vollständige Gruppen zählen. Bei Länge null die Schleife überspringen und 1 bis 15 Restbytes separat übertragen.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-001.i](../../seq/PAT-001.i)
- [cores/core-11350/logs/PAT-001.run01.log](../../cores/core-11350/logs/PAT-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-pat-002-v1.md 1036 4cf52df583a36209fb96012c9ced1fc173a020a2a57e286e5a5e9ce89a7e67ce -->
~~~~markdown
---
title: Clear-Schleife mit 8 Byte pro Iteration
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- clear
- loop
- PAT-002
sources:
- 07-patterns.md
- seq/PAT-002.i
- cores/core-11350/logs/PAT-002.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Clear-Schleife mit 8 Byte pro Iteration

**Quellenbefund** · Core 11350

Die Löschschleife schreibt acht Bytes je Schritt. Ein Schutzmuster nach der Zielfläche deckt überzählige Stores am Schleifenende auf.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-002.i](../../seq/PAT-002.i)
- [cores/core-11350/logs/PAT-002.run01.log](../../cores/core-11350/logs/PAT-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-pat-003-v1.md 1052 926ac7adc64f843f32c2cbcbbaa997914c3e0329b00b5d89cf260cbbc29b8e51 -->
~~~~markdown
---
title: Zeiger in der EA-Einheit fortschreiben
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- pointer
- increment
- PAT-003
sources:
- 07-patterns.md
- seq/PAT-003.i
- cores/core-11350/logs/PAT-003.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zeiger in der EA-Einheit fortschreiben

**Quellenbefund** · Core 11350

Die Zeigerfortschaltung dem Adresspfad zuordnen. Bei Postinkrement die tatsächliche Breite jedes Zugriffs mit dem erwarteten Endzeiger vergleichen.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-003.i](../../seq/PAT-003.i)
- [cores/core-11350/logs/PAT-003.run01.log](../../cores/core-11350/logs/PAT-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-pat-004-v1.md 1046 90f16894b920c19c2bf19a7329c2749565d9c612a7810eb019c01f129f864e75 -->
~~~~markdown
---
title: Branchless Byte-Blend mit AMMX
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- blend
- mask
- PAT-004
sources:
- 07-patterns.md
- seq/PAT-004.i
- cores/core-11350/logs/PAT-004.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Branchless Byte-Blend mit AMMX

**Quellenbefund** · Core 11350

Beim verzweigungsfreien Byte-Blend dieselbe Maske auf gemischte Vorder- und Hintergrundwerte anwenden. Die vollständig gesetzte und die leere Maske getrennt testen.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-004.i](../../seq/PAT-004.i)
- [cores/core-11350/logs/PAT-004.run01.log](../../cores/core-11350/logs/PAT-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file memory/bp-pat-005-v1.md 1024 bb3d054315575cf563233a4934672a9c71f5bf02ae6f39494b737bbc234f48aa -->
~~~~markdown
---
title: 32-Byte-Kopierburst pro Iteration
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- copy
- burst
- PAT-005
sources:
- 07-patterns.md
- seq/PAT-005.i
- cores/core-11350/logs/PAT-005.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 32-Byte-Kopierburst pro Iteration

**Quellenbefund** · Core 11350

Bei 32-Byte-Gruppen den Gewinn der größeren Schleife einschließlich Registerrettung und Restpfad für kurze sowie lange Kopien messen.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-005.i](../../seq/PAT-005.i)
- [cores/core-11350/logs/PAT-005.run01.log](../../cores/core-11350/logs/PAT-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-anti-001-v1.md 1063 327d5c62cfc91440908a721cb07e2cf7c8e6ff1e1329a02b5398a0f521e15783 -->
~~~~markdown
---
title: NOP zwischen MOVE und abhängigem ADD
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- nop
- adjacency
- ANTI-001
sources:
- 08-antipatterns.md
- seq/ANTI-001.i
- cores/core-11350/logs/ANTI-001.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# NOP zwischen MOVE und abhängigem ADD

**Quellenbefund** · Core 11350

Ein NOP zwischen MOVE und dem abhängigen ADD unterbricht das dokumentierte Fusionspaar. Als Gegenprobe taugt die Folge, als Standardabstand nicht.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-001.i](../../seq/ANTI-001.i)
- [cores/core-11350/logs/ANTI-001.run01.log](../../cores/core-11350/logs/ANTI-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-anti-002-v1.md 1157 55c54806b9581df3bb0499e49dbd43c90f4a811b136344c91058a0bacb8bc26f -->
~~~~markdown
---
title: 68060-Scheduling durch Einschub einer unabhängigen Instruktion
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- scheduling
- dependency
- ANTI-002
sources:
- 08-antipatterns.md
- seq/ANTI-002.i
- cores/core-11350/logs/ANTI-002.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 68060-Scheduling durch Einschub einer unabhängigen Instruktion

**Quellenbefund** · Core 11350

Ein vom 68060 übernommener unabhängiger Zwischenbefehl kann die Paarbildung verhindern. Die unabhängige Arbeit vor oder hinter das vollständige Paar verschieben und vergleichen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-002.i](../../seq/ANTI-002.i)
- [cores/core-11350/logs/ANTI-002.run01.log](../../cores/core-11350/logs/ANTI-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-anti-003-v1.md 1043 9cb6b26fce5905e010a0b668fe3f62bfe9a76f14a160d325594819a5fb5a55cf -->
~~~~markdown
---
title: Word-Updates statt Long-Updates
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- partial
- writes
- ANTI-003
sources:
- 08-antipatterns.md
- seq/ANTI-003.i
- cores/core-11350/logs/ANTI-003.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Word-Updates statt Long-Updates

**Quellenbefund** · Core 11350

Ein Word-Update lässt das obere Halbwort stehen. Eine Long-Alternative erst nach Prüfung aller späteren Leser des Registers auswählen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-003.i](../../seq/ANTI-003.i)
- [cores/core-11350/logs/ANTI-003.run01.log](../../cores/core-11350/logs/ANTI-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-anti-004-v1.md 1134 93187c0864aefc3849de657099c33b0d08c393f97b39ce48e25751139f5506b5 -->
~~~~markdown
---
title: Zwei mehrzyklische Instruktionen auf Pipe 1 erwarten
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- resource
- contention
- ANTI-004
sources:
- 08-antipatterns.md
- seq/ANTI-004.i
- cores/core-11350/logs/ANTI-004.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei mehrzyklische Instruktionen auf Pipe 1 erwarten

**Quellenbefund** · Core 11350

Zwei mehrzyklische Befehle können dieselbe Ausführungseinheit benötigen. Eine unabhängige ALU-Operation als Kontrollfall verwenden und den Unterschied über IEP1 und IEP2 messen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-004.i](../../seq/ANTI-004.i)
- [cores/core-11350/logs/ANTI-004.run01.log](../../cores/core-11350/logs/ANTI-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-anti-005-v1.md 1047 1520257bc82d132f962fc9737dbdc2a61ed25d76ed604cecaf5a0cb043aaff61 -->
~~~~markdown
---
title: Unausgerichtete Long-Writes
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- misalignment
- store
- ANTI-005
sources:
- 08-antipatterns.md
- seq/ANTI-005.i
- cores/core-11350/logs/ANTI-005.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Unausgerichtete Long-Writes

**Quellenbefund** · Core 11350

Eine verschobene Zieladresse kann Long-Schreibzugriffe über Blockgrenzen verteilen. Verschiedene Startadressen mit gleicher Nutzlast durchmessen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-005.i](../../seq/ANTI-005.i)
- [cores/core-11350/logs/ANTI-005.run01.log](../../cores/core-11350/logs/ANTI-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-anti-006-v1.md 1032 ad6b55102dc58861d27afa8420778ec4ddcf9a0020d6fe1b8428b8b818cd985f -->
~~~~markdown
---
title: TOUCH unmittelbar vor dem Load
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- prefetch
- late
- ANTI-006
sources:
- 08-antipatterns.md
- seq/ANTI-006.i
- cores/core-11350/logs/ANTI-006.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-006
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# TOUCH unmittelbar vor dem Load

**Quellenbefund** · Core 11350

Ein TOUCH unmittelbar vor dem benötigten Load gibt dem Vorladen kaum Zeit. Ohne TOUCH und mit größerem Vorlauf getrennt testen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-006.i](../../seq/ANTI-006.i)
- [cores/core-11350/logs/ANTI-006.run01.log](../../cores/core-11350/logs/ANTI-006.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-anti-007-v1.md 1151 1163524c701ef463245888e8936e3c8c5056429cee28c057b3ed261e263bbd3d -->
~~~~markdown
---
title: Entrollung und Datenabhängigkeiten trennen
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- unrolling
- dependency
- ANTI-007
sources:
- 08-antipatterns.md
- seq/ANTI-007.i
- cores/core-11350/logs/ANTI-007.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-007
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Entrollung und Datenabhängigkeiten trennen

**Quellenbefund** · Core 11350

Die flache Folge aus 16 ADDQ auf D0 enthält eine durchgehende Datenabhängigkeit. Sie isoliert weder den Einfluss der Codegröße noch einen Lernmechanismus des Decoders. Unabhängige Ziele als Gegenprobe verwenden.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-007.i](../../seq/ANTI-007.i)
- [cores/core-11350/logs/ANTI-007.run01.log](../../cores/core-11350/logs/ANTI-007.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-bnd-001-v1.md 1094 5edbe4a83c2d4bdc480a5c852a1dc11365f317180c497a833add7cc89c810b20 -->
~~~~markdown
---
title: Abhängiges MOVEQ + ADD mit zwei Zielen bonden
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- bonding
- dependency
- BND-001
sources:
- 02-bonding.md
- seq/BND-001.i
- cores/core-11350/logs/BND-001.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Abhängiges MOVEQ + ADD mit zwei Zielen bonden

**Quellenbefund** · Core 11350

Wenn MOVEQ einen Operanden liefert und ADD ein anderes Ziel schreibt, bleiben beide Ergebnisse nutzbar. Diese Abhängigkeit von einer Fusion mit gemeinsamem Ziel unterscheiden.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-001.i](../../seq/BND-001.i)
- [cores/core-11350/logs/BND-001.run01.log](../../cores/core-11350/logs/BND-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-bnd-002-v1.md 1067 70b57fd8375548b360da83f327c94f4a2dc483be69a3ffd73a0f25456bc068e6 -->
~~~~markdown
---
title: Gleiches Ziel ist Fusing, nicht Bonding
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- fusion
- destination
- BND-002
sources:
- 02-bonding.md
- seq/BND-002.i
- cores/core-11350/logs/BND-002.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Gleiches Ziel ist Fusing, nicht Bonding

**Quellenbefund** · Core 11350

Für die Klassifikation zuerst die Zielregister vergleichen. Aktualisieren beide Befehle dasselbe Ergebnis, die konkrete Kombination bei den Fusing-Paaren prüfen.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-002.i](../../seq/BND-002.i)
- [cores/core-11350/logs/BND-002.run01.log](../../cores/core-11350/logs/BND-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-bnd-003-v1.md 1104 7aeef57b6041df700d4f6e3bb2fb814fbfd7cbfbb8a989eb95af87287022c214 -->
~~~~markdown
---
title: Zwei unabhängige ALU-Instruktionen sind normales Superscalar
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- dual-issue
- independent
- BND-003
sources:
- 02-bonding.md
- seq/BND-003.i
- cores/core-11350/logs/BND-003.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei unabhängige ALU-Instruktionen sind normales Superscalar

**Quellenbefund** · Core 11350

Unabhängige ALU-Befehle können verschiedene Pipes belegen. Ein hoher IPC allein weist kein Bonding nach. Datenfluss und Vergleichsfolge dokumentieren.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-003.i](../../seq/BND-003.i)
- [cores/core-11350/logs/BND-003.run01.log](../../cores/core-11350/logs/BND-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-bnd-004-v1.md 1103 b4fbe1e2c3559fe74d0dfcf92dfa440da87c51b4742817ba07ea767b149f7ba8 -->
~~~~markdown
---
title: MOVEM belegt Pipe 1 – unabhängige ALU daneben legen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- movem
- scheduling
- BND-004
sources:
- 02-bonding.md
- seq/BND-004.i
- cores/core-11350/logs/BND-004.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVEM belegt Pipe 1 – unabhängige ALU daneben legen

**Quellenbefund** · Core 11350

Neben MOVEM nur Arbeit einplanen, die weder die übertragenen Register noch den fortgeschriebenen Zeiger benötigt. Den vollständigen Registersatz im Versuch beibehalten.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-004.i](../../seq/BND-004.i)
- [cores/core-11350/logs/BND-004.run01.log](../../cores/core-11350/logs/BND-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-bnd-005-v1.md 1119 32ac8e53c23b5e1cfb24a4ee76ea1cb5e75a42a9adcc08833d9b30a4544334b5 -->
~~~~markdown
---
title: Drei unabhängige ALU-Instruktionen auf Drei-Pipe-Cores
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- triple-issue
- counters
- BND-005
sources:
- 02-bonding.md
- seq/BND-005.i
- cores/core-11350/logs/BND-005.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Drei unabhängige ALU-Instruktionen auf Drei-Pipe-Cores

**Quellenbefund** · Core 11350

Drei unabhängige ALU-Operationen liefern einen Test für eine dritte Pipe. Die tatsächliche Beteiligung von Cesar über IEP3 ausweisen, nicht aus der Anzahl der Befehle ableiten.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-005.i](../../seq/BND-005.i)
- [cores/core-11350/logs/BND-005.run01.log](../../cores/core-11350/logs/BND-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-fus-001-v1.md 1066 157679cdc3c69019526fd697e18865a90288a87aaa5c9835e4037317849824b7 -->
~~~~markdown
---
title: MOVE.L + ADD.L zur 3-Operanden-Fusion
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- fusion
- adjacency
- FUS-001
sources:
- 01-fusing.md
- seq/FUS-001.i
- cores/core-11350/logs/FUS-001.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVE.L + ADD.L zur 3-Operanden-Fusion

**Quellenbefund** · Core 11350

Das Ziel von MOVE.L wird im direkt folgenden ADD.L als Operand und Ziel gebraucht. Beide Befehle zusammenlassen und eine Variante mit Zwischenbefehl als Gegenprobe messen.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-001.i](../../seq/FUS-001.i)
- [cores/core-11350/logs/FUS-001.run01.log](../../cores/core-11350/logs/FUS-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-fus-002-v1.md 1026 8bc67946c8c42518888ff91039008dfe79b86e8ce9e91b984da609bfc25a8c63 -->
~~~~markdown
---
title: MOVE.L + NEG.L
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- fusion
- negate
- FUS-002
sources:
- 01-fusing.md
- seq/FUS-002.i
- cores/core-11350/logs/FUS-002.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVE.L + NEG.L

**Quellenbefund** · Core 11350

MOVE.L kopiert den Wert vor NEG.L. Das Paar erlaubt das Negieren in einem zweiten Register, während die Quelle erhalten bleibt. Vor einer Umstellung die benötigten Flags prüfen.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-002.i](../../seq/FUS-002.i)
- [cores/core-11350/logs/FUS-002.run01.log](../../cores/core-11350/logs/FUS-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-fus-003-v1.md 990 899b9b4d9a3178849d8cda12ea173b8914f3148f0a9febe0bd49bf21e662c759 -->
~~~~markdown
---
title: MOVEQ + OR.L
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- immediate
- bitwise
- FUS-003
sources:
- 01-fusing.md
- seq/FUS-003.i
- cores/core-11350/logs/FUS-003.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVEQ + OR.L

**Quellenbefund** · Core 11350

MOVEQ erweitert das Byte mit Vorzeichen. Vor der Kombination mit OR.L das vollständige 32-Bit-Muster prüfen, insbesondere bei gesetztem Bit 7.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-003.i](../../seq/FUS-003.i)
- [cores/core-11350/logs/FUS-003.run01.log](../../cores/core-11350/logs/FUS-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-fus-004-v1.md 1086 cce7b8f4020df9095e6cdc402e60a7cf486e09ee10decb37bb842acd223343e8 -->
~~~~markdown
---
title: Zwei MOVE.L (An)+,(Am)+ werden zu einem 64-Bit-Move
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- copy
- postincrement
- FUS-004
sources:
- 01-fusing.md
- seq/FUS-004.i
- cores/core-11350/logs/FUS-004.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei MOVE.L (An)+,(Am)+ werden zu einem 64-Bit-Move

**Quellenbefund** · Core 11350

Zwei benachbarte Long-Kopien mit Postinkrement als Paar planen. Je Zeiger werden acht Bytes verbraucht. Überlappung und einen möglichen Rest separat behandeln.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-004.i](../../seq/FUS-004.i)
- [cores/core-11350/logs/FUS-004.run01.log](../../cores/core-11350/logs/FUS-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-fus-005-v1.md 1053 47e1b57b9ea659bcc8745f8f1285a4f3f684c3becb6869108e9380f3981799fb -->
~~~~markdown
---
title: Zwei CLR.L (An)+ werden zu einem Quad-Clear
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- clear
- postincrement
- FUS-005
sources:
- 01-fusing.md
- seq/FUS-005.i
- cores/core-11350/logs/FUS-005.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei CLR.L (An)+ werden zu einem Quad-Clear

**Quellenbefund** · Core 11350

Zwei aufeinanderfolgende CLR.L mit demselben fortgeschriebenen Ziel bilden einen Acht-Byte-Block. Am Ende nur die verbleibenden Bytes löschen.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-005.i](../../seq/FUS-005.i)
- [cores/core-11350/logs/FUS-005.run01.log](../../cores/core-11350/logs/FUS-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-pipeline-119-v1.md 1034 38dce38b1be18b614bd528ab98df1a8ddad1ccd699ab97d0a02fcc504e9296b1 -->
~~~~markdown
---
title: Interleaving je Matrixgröße prüfen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- interleave
- matrix
sources:
- 28-corpus-optimizations.md
- cores/core-11350/suites/fix_opt_logs/FIX-101.run01.log
apollo68080db:
  schema: 1
  id: BP-PIPELINE-119
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Interleaving je Matrixgröße prüfen

**Quellenbefund** · Core 11350

Für die 2×2-Festkommamatrix sinkt der Aufwand von 17 auf 12 Takte, bei 3×3 mit frühem Speichern von 34 auf 30. Für skalare FPU-Varianten getrennt prüfen, ob zusätzliche Teilergebnisse Register verdrängen.

## Quellen und Grenzen

- [28-corpus-optimizations.md](../../28-corpus-optimizations.md)
- [cores/core-11350/suites/fix_opt_logs/FIX-101.run01.log](../../cores/core-11350/suites/fix_opt_logs/FIX-101.run01.log)

~~~~

<!-- file pipeline/bp-pipeline-122-v1.md 1239 180978398b3117a38f3d458f442045c32fa3eed0681e591c59e09d02b0235080 -->
~~~~markdown
---
title: Baumlayout vor dem Schleifenvergleich festlegen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- search
- bst
- eytzinger
sources:
- 31-branchless-bst.md
- cores/core-11350/suites_v6/bst_v6_logs/BST-002.run01.log
- cores/core-11350/suites_v6/bst_v6_logs/BST-006.run01.log
apollo68080db:
  schema: 1
  id: BP-PIPELINE-122
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Baumlayout vor dem Schleifenvergleich festlegen

**Quellenbefund** · Core 11350

Im v6-Vergleich benötigt BST-002 mit Basisversatz 5,5 Takte je Ebene. BST-006 erreicht 2,5 bei implizitem Eytzinger-Layout. Vor einer Übernahme Aufbaukosten, Suchrichtung und die Codierung des skalierten Index prüfen.

## Quellen und Grenzen

- [31-branchless-bst.md](../../31-branchless-bst.md)
- [cores/core-11350/suites_v6/bst_v6_logs/BST-002.run01.log](../../cores/core-11350/suites_v6/bst_v6_logs/BST-002.run01.log)
- [cores/core-11350/suites_v6/bst_v6_logs/BST-006.run01.log](../../cores/core-11350/suites_v6/bst_v6_logs/BST-006.run01.log)

~~~~

<!-- file pipeline/bp-pipeline-123-v1.md 977 e738b26a3b8d18e372e3eba37ffcb131de31d84cc402c713ecaac37e6f92145e -->
~~~~markdown
---
title: Nutzdaten und Busverkehr getrennt zählen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- bandwidth
- throughput
sources:
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
apollo68080db:
  schema: 1
  id: BP-PIPELINE-123
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Nutzdaten und Busverkehr getrennt zählen

**Quellenbefund** · Core 11350

Für eine Kopie von N Bytes beträgt die logische Nutzlast N. Lesen und Schreiben umfassen zusammen 2N Bytes. Das ist keine Messung des externen Busverkehrs. Cacheverhalten und DMA können ihn verändern.

## Quellen und Grenzen

- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)

~~~~

<!-- file pipeline/bp-pipeline-124-v1.md 1364 fd80bc257277337e8ec1cce15cda4f90d4aa4ca7d0acc65d8a5e1e37e386f75f -->
~~~~markdown
---
title: NOP als eigene Kalibrierung
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- nop
- calibration
sources:
- 33-nop-calibration-and-pipelines.md
- 34-complete-harness-v6-reference.md
- cores/core-11350/suites_v6/nop_v6_logs/NOP-001.run01.log
- cores/core-11350/suites_v6/nop_v6_logs/NOP-009.run01.log
apollo68080db:
  schema: 1
  id: BP-PIPELINE-124
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# NOP als eigene Kalibrierung

**Quellenbefund** · Core 11350

Die v6-Reihe NOP-001 bis NOP-009 weist sechs zusätzliche Takte je NOP und ausschließlich IEP1 aus. Diese Kosten gelten für die geprüfte Folge. Ein NOP zwischen zwei Instruktionen verändert auch deren Paarungsmöglichkeit.

## Quellen und Grenzen

- [33-nop-calibration-and-pipelines.md](../../33-nop-calibration-and-pipelines.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [cores/core-11350/suites_v6/nop_v6_logs/NOP-001.run01.log](../../cores/core-11350/suites_v6/nop_v6_logs/NOP-001.run01.log)
- [cores/core-11350/suites_v6/nop_v6_logs/NOP-009.run01.log](../../cores/core-11350/suites_v6/nop_v6_logs/NOP-009.run01.log)

~~~~

<!-- file pipeline/bp-pipeline-148-v1.md 926 a879cbc907ea9d45dda7dbcdb0bfc9bfda119afbf792c30b52c7c86eb7bded48 -->
~~~~markdown
---
title: Bereichsprüfung mit einem Sprung
type: reference
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- clamp
- fusion
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-PIPELINE-148
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Bereichsprüfung mit einem Sprung

**Entwurf** · Core 12900

Der 1-Branch-Clamp mit zwei MOVE/ADD-Paaren, OR, CMP und BHI benötigt im Mikrotest 3,99 statt 7,98 Takte pro Paar. Bei der Übernahme die beiden Grenzwerte und den seltenen Rückfallpfad gegen C prüfen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)

~~~~

<!-- file pipeline/bp-reg-001-v1.md 1104 e051c355e7d1c4663afc9ea85965c17fb18cc726f1d1ac5e2d250c270f390c22 -->
~~~~markdown
---
title: E-Register als 64-Bit-Speicher – aber nicht als Allzweck-ALU
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- register
- vector
- REG-001
sources:
- 04-register.md
- seq/REG-001.i
- cores/core-11350/logs/REG-001.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# E-Register als 64-Bit-Speicher – aber nicht als Allzweck-ALU

**Quellenbefund** · Core 11350

E-Register halten 64-Bit-Daten. Für jede skalare Weiterverarbeitung die tatsächlich verfügbare Instruktionsform und die Kosten eines Transfers prüfen.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-001.i](../../seq/REG-001.i)
- [cores/core-11350/logs/REG-001.run01.log](../../cores/core-11350/logs/REG-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-reg-002-v1.md 1077 1ea6e12de019d61979de116e8d6acdd2f68797c4b7d7c58f9d3e8e96da229380 -->
~~~~markdown
---
title: B-Register nur mit den erlaubten Legacy-Formen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- address
- register
- REG-002
sources:
- 04-register.md
- seq/REG-002.i
- cores/core-11350/logs/REG-002.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# B-Register nur mit den erlaubten Legacy-Formen

**Quellenbefund** · Core 11350

Bei B-Registern jede Adressierungsform einzeln mit der Referenz abgleichen. Eine gültige MOVE- oder EXG-Form belegt keine allgemeine Austauschbarkeit mit An.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-002.i](../../seq/REG-002.i)
- [cores/core-11350/logs/REG-002.run01.log](../../cores/core-11350/logs/REG-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-reg-003-v1.md 1078 e95db0766129a64c3fb96d5c4d4d76448e9e1e6ad93637b254fd03c247c6d626 -->
~~~~markdown
---
title: Long/Quad-Updates statt Byte/Word-Merges
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- partial
- register
- REG-003
sources:
- 04-register.md
- seq/REG-003.i
- cores/core-11350/logs/REG-003.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Long/Quad-Updates statt Byte/Word-Merges

**Quellenbefund** · Core 11350

Teilbreitenschreibzugriffe müssen alte obere Bits erhalten. Wo diese Bits tot sind, eine vollständige Zuweisung messen. Andernfalls die ursprüngliche Semantik bewahren.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-003.i](../../seq/REG-003.i)
- [cores/core-11350/logs/REG-003.run01.log](../../cores/core-11350/logs/REG-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-reg-004-v1.md 1074 8e3b674c74aa31194b08229813b8d42d395e08eeb0f31edba0517bdaec6621d6 -->
~~~~markdown
---
title: Adressarithmetik in der EA-Einheit mit LEA
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- lea
- addressing
- REG-004
sources:
- 04-register.md
- seq/REG-004.i
- cores/core-11350/logs/REG-004.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Adressarithmetik in der EA-Einheit mit LEA

**Quellenbefund** · Core 11350

LEA kann einen neuen Zeiger bilden, ohne die Integer-ALU oder die Bedingungscodes zu beanspruchen. Das ist nur austauschbar, wenn keine Rechenflags benötigt werden.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-004.i](../../seq/REG-004.i)
- [cores/core-11350/logs/REG-004.run01.log](../../cores/core-11350/logs/REG-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-reg-005-v1.md 1078 e1ce43924daf376150abf051935b4eef1f842e0bde183bafa8e5f1fb230ae1e5 -->
~~~~markdown
---
title: Keine 3-Operanden-Syntax erzwingen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- operand
- encoding
- REG-005
sources:
- 04-register.md
- seq/REG-005.i
- cores/core-11350/logs/REG-005.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Keine 3-Operanden-Syntax erzwingen

**Quellenbefund** · Core 11350

Zwei reguläre Instruktionen können intern zusammengefasst werden. Vor dem Einsatz einer speziellen Dreioperandenform im Listing prüfen, welche Codierung tatsächlich erzeugt wurde.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-005.i](../../seq/REG-005.i)
- [cores/core-11350/logs/REG-005.run01.log](../../cores/core-11350/logs/REG-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-tim-001-v1.md 1091 2c7a65712908f3677b23d591f5c1c7c8190692df067a8477a8c2a59958048e9a -->
~~~~markdown
---
title: Division durch eine Zweierpotenz durch Shift ersetzen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- division
- shift
- TIM-001
sources:
- 05-timing.md
- seq/TIM-001.i
- cores/core-11350/logs/TIM-001.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Division durch eine Zweierpotenz durch Shift ersetzen

**Quellenbefund** · Core 11350

LSR ersetzt vorzeichenlose Division durch Zweierpotenzen. Bei negativen Zahlen rundet ASR anders als die C-Division gegen null. Mit −3 geteilt durch 2 gegenprüfen.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-001.i](../../seq/TIM-001.i)
- [cores/core-11350/logs/TIM-001.run01.log](../../cores/core-11350/logs/TIM-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-tim-002-v1.md 1076 18e3c462d1816212321d58fce5f948236466dac09b6dc84f2e70b89491d5dc77 -->
~~~~markdown
---
title: Adresse mit LEA erzeugen, nicht über ALU->EA
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- address
- latency
- TIM-002
sources:
- 05-timing.md
- seq/TIM-002.i
- cores/core-11350/logs/TIM-002.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Adresse mit LEA erzeugen, nicht über ALU->EA

**Quellenbefund** · Core 11350

Direkt vor einem Speicherzugriff die Adresse möglichst in der Adressrecheneinheit bilden. Den Abstand zwischen ALU-Ergebnis und erster Nutzung als Adresse variieren.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-002.i](../../seq/TIM-002.i)
- [cores/core-11350/logs/TIM-002.run01.log](../../cores/core-11350/logs/TIM-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-tim-003-v1.md 1051 d977f791fb0db7b21efa1da25f25382ebd010ca819425c21b1ebbfee87477501 -->
~~~~markdown
---
title: EA->EA-Ketten haben keine Latenz
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- effective
- address
- TIM-003
sources:
- 05-timing.md
- seq/TIM-003.i
- cores/core-11350/logs/TIM-003.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# EA->EA-Ketten haben keine Latenz

**Quellenbefund** · Core 11350

Aufeinanderfolgende Adressberechnungen als eigene Vergleichsfolge messen. Das Verhalten der EA-Kette lässt sich nicht auf beliebige ALU-Abhängigkeiten übertragen.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-003.i](../../seq/TIM-003.i)
- [cores/core-11350/logs/TIM-003.run01.log](../../cores/core-11350/logs/TIM-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-tim-004-v1.md 1060 d344273ed39e6ff91a4c6366cef94aed677143a118b89b1b41715c1405f7e6a6 -->
~~~~markdown
---
title: Fünf Register mit MOVEM statt fünf MOVE.L
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- movem
- transfer
- TIM-004
sources:
- 05-timing.md
- seq/TIM-004.i
- cores/core-11350/logs/TIM-004.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Fünf Register mit MOVEM statt fünf MOVE.L

**Quellenbefund** · Core 11350

Für fünf Register MOVEM mit fünf Einzeltransfers vergleichen. Dieselbe Reihenfolge im Speicher und dieselbe abschließende Zeigerposition sicherstellen.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-004.i](../../seq/TIM-004.i)
- [cores/core-11350/logs/TIM-004.run01.log](../../cores/core-11350/logs/TIM-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file pipeline/bp-tim-005-v1.md 1066 2b7bf40a48365db190025bb379933cca5c0b12d2b96c0ce76a1319a356d79496 -->
~~~~markdown
---
title: MOVE16 ist vier Takte – nicht automatisch schneller
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- move16
- alignment
- TIM-005
sources:
- 05-timing.md
- seq/TIM-005.i
- cores/core-11350/logs/TIM-005.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVE16 ist vier Takte – nicht automatisch schneller

**Quellenbefund** · Core 11350

MOVE16 bewegt einen großen Block. Für den Vergleich mit Long- oder AMMX-Kopien auch Ausrichtung, Rest und Adressfortschaltung einrechnen.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-005.i](../../seq/TIM-005.i)
- [cores/core-11350/logs/TIM-005.run01.log](../../cores/core-11350/logs/TIM-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.

~~~~

<!-- file safety/bp-safety-100-v1.md 999 9665bc0af6a1e728e04fe71f1a38f1633f6751ff82075d4a9c2a33646db4835b -->
~~~~markdown
---
title: Harness v5 als Pflichtmessung
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- harness
- counters
- warmup
sources:
- 09-harness.md
- ../AGENTS.md
- harness-v5.asm
apollo68080db:
  schema: 1
  id: BP-SAFETY-100
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Harness v5 als Pflichtmessung

**Warnung** · Methodik

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

## Quellen und Grenzen

- [09-harness.md](../../09-harness.md)
- [../AGENTS.md](../../../AGENTS.md)
- [harness-v5.asm](../../harness-v5.asm)

~~~~

<!-- file safety/bp-safety-100-v2.md 1914 9ab4db47b0ae0f56671850f11281e0740d0e4c94cafc0e0ecf7f3c2040ab105f -->
~~~~markdown
---
title: Harness v7 für validierte Sequenzen, v5 als historischer Vergleich
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- harness
- counters
- warmup
sources:
- v7/migration/README.md
- v7/release.json
- V4-OPERATIONS.md
- 09-harness.md
- ../AGENTS.md
- harness-v5.asm
apollo68080db:
  schema: 1
  id: BP-SAFETY-100
  version: 2
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Harness v7 für validierte Sequenzen, v5 als historischer Vergleich

**Warnung** · Methodik

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 gilt Harness v7 mit einer Kernkopie für die 23 geprüften Quellstände. Vor dem Build release.py mit der konkreten ID prüfen. Andere Quellen, geänderte Kerne und weitere Ziele benötigen eine eigene Validierung. V5 dient dem historischen Vergleich. C-Gegenprobe mit diff = 0 und PASS bleibt Pflicht.

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

## Quellen und Grenzen

- [Freigabeverfahren](../../v7/migration/README.md)
- [Quellstände und Binärprüfsummen](../../v7/release.json)
- [Abschalten](../../V4-OPERATIONS.md#abschalten)

- [09-harness.md](../../09-harness.md)
- [../AGENTS.md](../../../AGENTS.md)
- [harness-v5.asm](../../harness-v5.asm)

~~~~

<!-- file safety/bp-safety-100-v3.md 2654 ea3f4b34f9ec38e3e3a9480a51012dc44601f9646da91efa99ee13739a0ae175 -->
~~~~markdown
---
title: Harness v7 für validierte Sequenzen, v5 als historischer Vergleich
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- core-change
- migration
- v7
- harness
- counters
- warmup
sources:
- v7/migration/CORE-CHANGE.md
- v7/migration/catalog.json
- v7/migration/scalar.json
- v7/migration/README.md
- v7/release.json
- V4-OPERATIONS.md
- 09-harness.md
- ../AGENTS.md
- harness-v5.asm
apollo68080db:
  schema: 1
  id: BP-SAFETY-100
  version: 3
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Harness v7 für validierte Sequenzen, v5 als historischer Vergleich

**Warnung** · Methodik

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 gilt Harness v7 mit einer Kernkopie für die 23 geprüften Quellstände. Vor dem Build release.py mit der konkreten ID prüfen. Andere Quellen, geänderte Kerne und weitere Ziele benötigen eine eigene Validierung. V5 dient dem historischen Vergleich. C-Gegenprobe mit diff = 0 und PASS bleibt Pflicht.

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

Vor jedem Core-Wechsel die skalaren Kontrollen auf dem alten und dem neuen Ziel getrennt prüfen. Der Standardrahmen setzt selbst AMMX LOAD ein. Selbst reine Integer-Sequenzen benötigen deshalb einen geeigneten Rahmen. Neue Profile übernehmen keine Freigaben aus 11350. Der Offline-Katalog umfasst 414 Quellen einschließlich der zusätzlichen Projektsequenzen. Ein Build oder eine historische ID ist kein Nachweis der Hardwarekompatibilität.

## Quellen und Grenzen

- [Core-Wechsel und Prüfumfang](../../v7/migration/CORE-CHANGE.md)
- [Buildkatalog](../../v7/migration/catalog.json)
- [Skalare Kontrollserie](../../v7/migration/scalar.json)

- [Freigabeverfahren](../../v7/migration/README.md)
- [Quellstände und Binärprüfsummen](../../v7/release.json)
- [Abschalten](../../V4-OPERATIONS.md#abschalten)

- [09-harness.md](../../09-harness.md)
- [../AGENTS.md](../../../AGENTS.md)
- [harness-v5.asm](../../harness-v5.asm)

~~~~

<!-- file safety/bp-safety-100-v4.md 3021 7bd1b82f6d9f5290e39b98f6d2aade34a2453ca1cc069f75adf43a515e4f17a2 -->
~~~~markdown
---
title: Harness v7 für validierte Sequenzen, v5 als historischer Vergleich
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- core-change
- migration
- v7
- harness
- counters
- warmup
sources:
- v7/migration/reviewed.json
- v7/migration/11350-20270102.md
- v7/migration/CORE-CHANGE.md
- v7/migration/catalog.json
- v7/migration/scalar.json
- v7/migration/README.md
- v7/release.json
- V4-OPERATIONS.md
- 09-harness.md
- ../AGENTS.md
- harness-v5.asm
apollo68080db:
  schema: 1
  id: BP-SAFETY-100
  version: 4
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Harness v7 für validierte Sequenzen, v5 als historischer Vergleich

**Warnung** · Methodik

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 gilt Harness v7 mit einer Kernkopie für die einzeln geprüften Quellstände in v7/release.json bei 92 MHz. Es gibt keine feste Obergrenze. Voraussetzung sind geprüfte Listings, bitgenauer C-Test, passende Quell- und Binärprüfsummen, wiederholte Hardwaremessungen und geprüfte Zähler. Experimentelle Messdaten sind separat abrufbar und erteilen keine Ausführungsfreigabe. Vor dem Build release.py mit der konkreten ID prüfen. Andere Quellen, geänderte Kerne und weitere Ziele benötigen eine eigene Validierung. V5 dient dem historischen Vergleich. C-Gegenprobe mit diff = 0 und PASS bleibt Pflicht.

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

Vor jedem Core-Wechsel die skalaren Kontrollen auf dem alten und dem neuen Ziel getrennt prüfen. Der Standardrahmen setzt selbst AMMX LOAD ein. Selbst reine Integer-Sequenzen benötigen deshalb einen geeigneten Rahmen. Neue Profile übernehmen keine Freigaben aus 11350. Der Offline-Katalog umfasst 414 Quellen einschließlich der zusätzlichen Projektsequenzen. Ein Build oder eine historische ID ist kein Nachweis der Hardwarekompatibilität.

## Quellen und Grenzen

- [Core-Wechsel und Prüfumfang](../../v7/migration/CORE-CHANGE.md)
- [Buildkatalog](../../v7/migration/catalog.json)
- [Skalare Kontrollserie](../../v7/migration/scalar.json)

- [Freigabeverfahren](../../v7/migration/README.md)
- [Quellstände und Binärprüfsummen](../../v7/release.json)
- [Abschalten](../../V4-OPERATIONS.md#abschalten)

- [09-harness.md](../../09-harness.md)
- [../AGENTS.md](../../../AGENTS.md)
- [harness-v5.asm](../../harness-v5.asm)

~~~~

<!-- file safety/bp-safety-101-v1.md 1053 9f271a5ad94629a682301524e413e9bda662338b6d0aac6b3021a8080ce8922c -->
~~~~markdown
---
title: v5 und v6 getrennt auswerten
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- baseline
- calibration
sources:
- 09-harness.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- HANDOFF.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-101
  version: 1
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# v5 und v6 getrennt auswerten

**Offener Widerspruch** · Methodik

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

## Quellen und Grenzen

- [09-harness.md](../../09-harness.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [HANDOFF.md](../../HANDOFF.md)

~~~~

<!-- file safety/bp-safety-101-v2.md 1603 9fb99b84906425a274704608ac2d729bd77d5a445998a6acd14fb9457f508b7a -->
~~~~markdown
---
title: v5 und v6 getrennt auswerten
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- baseline
- calibration
sources:
- tests/harness-comparison/README.md
- 09-harness.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- HANDOFF.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-101
  version: 2
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# v5 und v6 getrennt auswerten

**Offener Widerspruch** · Methodik

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

## Quellen und Grenzen

- [Vergleich und Rohprotokolle](../../tests/harness-comparison/README.md)

- [09-harness.md](../../09-harness.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [HANDOFF.md](../../HANDOFF.md)

~~~~

<!-- file safety/bp-safety-101-v3.md 2253 94394bd9dda7c54a33ac0b880eacbc38c7b483c2b259e0be7678ec0601f4334e -->
~~~~markdown
---
title: v5 und v6 getrennt auswerten
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- baseline
- calibration
sources:
- v7/README.md
- v7/counters.md
- v7/results/reference.json
- tests/harness-comparison/README.md
- 09-harness.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- HANDOFF.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-101
  version: 3
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# v5 und v6 getrennt auswerten

**Offener Widerspruch** · Methodik

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Der v7-Versuch auf Core 11350 bestätigt die v5-Rohmediane bei einfacher Ausführung. 5C und v7 zählen für die geprüften geradlinigen Kerne die erwarteten Nutzbefehle. Bei 6C bleiben Abweichungen. Bei zehn entrollten Kopien DCT-011 in v7 überschreiten neun von 800 Fenstern den Median um mehr als fünf Prozent. Die 10.240 separaten C-Vergleiche bestehen. Keine allgemeine Freigabe für andere Sequenzen oder Cores. V5 bleibt die Pflichtmessung.

## Quellen und Grenzen

- [V7-Versuchsaufbau](../../v7/README.md)
- [Performance-Zähler](../../v7/counters.md)
- [C-Vergleiche](../../v7/results/reference.json)

- [Vergleich und Rohprotokolle](../../tests/harness-comparison/README.md)

- [09-harness.md](../../09-harness.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [HANDOFF.md](../../HANDOFF.md)

~~~~

<!-- file safety/bp-safety-101-v4.md 2924 17f5432173d63ec545e551a354d14d3c188c0ca754767890e47e937a17cb20bf -->
~~~~markdown
---
title: v5 und v6 getrennt auswerten
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- baseline
- calibration
sources:
- v7/extended/README.md
- v7/extended/comparison.csv
- v7/README.md
- v7/counters.md
- v7/results/reference.json
- tests/harness-comparison/README.md
- 09-harness.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- HANDOFF.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-101
  version: 4
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# v5 und v6 getrennt auswerten

**Offener Widerspruch** · Methodik

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Der v7-Versuch auf Core 11350 bestätigt die v5-Rohmediane bei einfacher Ausführung. 5C und v7 zählen für die geprüften geradlinigen Kerne die erwarteten Nutzbefehle. Bei 6C bleiben Abweichungen. Bei zehn entrollten Kopien DCT-011 in v7 überschreiten neun von 800 Fenstern den Median um mehr als fünf Prozent. Die 10.240 separaten C-Vergleiche bestehen. Keine allgemeine Freigabe für andere Sequenzen oder Cores. V5 bleibt die Pflichtmessung.

Auf der V4 Standalone mit Core 11350 stimmen bei 20 weiteren Kernen die Rohmediane von v5 und v7 mit einer Kopie überein. V7 trifft die IEP-Summe in 80 von 80 Läufen, die unveränderte v5 in keinem. Bei der DCT-Gegenprobe mit zehn Kopien sinkt die Zahl der Fenster über 5000 Takte von sechs auf null bei je 1600 Fenstern mit offenen bzw. kurz gesperrten Interrupts. Kleinere Abweichungen nehmen zu. Keine pauschale Interruptsperre oder automatische Migration der 288 noch ungeprüften Sequenzen.

## Quellen und Grenzen

- [Erweiterter Vergleich und Inventar](../../v7/extended/README.md)
- [Auswertung](../../v7/extended/comparison.csv)

- [V7-Versuchsaufbau](../../v7/README.md)
- [Performance-Zähler](../../v7/counters.md)
- [C-Vergleiche](../../v7/results/reference.json)

- [Vergleich und Rohprotokolle](../../tests/harness-comparison/README.md)

- [09-harness.md](../../09-harness.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [HANDOFF.md](../../HANDOFF.md)

~~~~

<!-- file safety/bp-safety-101-v5.md 3430 75f3a4660f0a3d87b9375472fae2f11226d8f906e17b56a51b3faacd12420d7b -->
~~~~markdown
---
title: Harness v5, v6 und v7 getrennt auswerten
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- baseline
- calibration
sources:
- v7/migration/README.md
- v7/release.json
- V4-OPERATIONS.md
- v7/extended/README.md
- v7/extended/comparison.csv
- v7/README.md
- v7/counters.md
- v7/results/reference.json
- tests/harness-comparison/README.md
- 09-harness.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- HANDOFF.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-101
  version: 5
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Harness v5, v6 und v7 getrennt auswerten

**Offener Widerspruch** · Methodik

V5 ist historisch. Für die begrenzte Freigabe von v7 mit einer Kopie gilt BP-SAFETY-100. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Der v7-Versuch auf Core 11350 bestätigt die v5-Rohmediane bei einfacher Ausführung. 5C und v7 zählen für die geprüften geradlinigen Kerne die erwarteten Nutzbefehle. Bei 6C bleiben Abweichungen. Bei zehn entrollten Kopien DCT-011 in v7 überschreiten neun von 800 Fenstern den Median um mehr als fünf Prozent. Die 10.240 separaten C-Vergleiche bestehen. Keine allgemeine Freigabe für andere Sequenzen oder Cores. Die Zehnfachvariante bleibt experimentell.

Auf der V4 Standalone mit Core 11350 stimmen bei 20 weiteren Kernen die Rohmediane von v5 und v7 mit einer Kopie überein. V7 trifft die IEP-Summe in 80 von 80 Läufen, die unveränderte v5 in keinem. Bei der DCT-Gegenprobe mit zehn Kopien sinkt die Zahl der Fenster über 5000 Takte von sechs auf null bei je 1600 Fenstern mit offenen bzw. kurz gesperrten Interrupts. Kleinere Abweichungen nehmen zu. Keine pauschale Interruptsperre oder automatische Migration der 288 noch ungeprüften Sequenzen.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

## Quellen und Grenzen

- [Freigabeverfahren](../../v7/migration/README.md)
- [Quellstände und Binärprüfsummen](../../v7/release.json)
- [Abschalten](../../V4-OPERATIONS.md#abschalten)

- [Erweiterter Vergleich und Inventar](../../v7/extended/README.md)
- [Auswertung](../../v7/extended/comparison.csv)

- [V7-Versuchsaufbau](../../v7/README.md)
- [Performance-Zähler](../../v7/counters.md)
- [C-Vergleiche](../../v7/results/reference.json)

- [Vergleich und Rohprotokolle](../../tests/harness-comparison/README.md)

- [09-harness.md](../../09-harness.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [HANDOFF.md](../../HANDOFF.md)

~~~~

<!-- file safety/bp-safety-129-v1.md 951 898f73b326c53e14888075172a40033daf21e02ae1948dc1691a0cf944794e74 -->
~~~~markdown
---
title: W3-T16 braucht einen neuen Hardwarelauf
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- touch
- invalid
- benchmark
sources:
- 38-water-touch.md
- seq-v6/W3-T16.i
apollo68080db:
  schema: 1
  id: BP-SAFETY-129
  version: 1
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# W3-T16 braucht einen neuen Hardwarelauf

**Offener Widerspruch** · Core 12900

Die alte Folge überschrieb zunächst D5 und nutzte später A6 statt A4 als zweite Quelle. Den archivierten Vergleich mit G16 verwerfen. Vor einer Bewertung die korrigierte Sequenz mit unverändertem Zeitregister neu messen. Im Spiel hatte A6 eine andere Rolle.

## Quellen und Grenzen

- [38-water-touch.md](../../38-water-touch.md)
- [seq-v6/W3-T16.i](../../seq-v6/W3-T16.i)

~~~~

<!-- file safety/bp-safety-149-v1.md 1001 d9c5f2e6d91a33bd090850d7239766dadd4420d28775202d48eb7bf01a5bc265 -->
~~~~markdown
---
title: Skalierte Indizes in Huffman und Dequant prüfen
type: pitfall
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- toolchain
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- scaled-index
- vasm
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-149
  version: 1
  in_force: false
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Skalierte Indizes in Huffman und Dequant prüfen

**Warnung** · Core 12900

Mit skalierten Indexformen ×2 und ×4 meldet der Decoder −5,7 dB und 26.980 ms. Im betroffenen Pfad den Versatz mit ADD oder LSL bilden und unskaliert adressieren. Das ist ein Befund zu diesem Build, kein allgemeines Verbot für alle Assembler.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)

~~~~

<!-- file safety/bp-safety-152-v1.md 1201 b5187e062e08424a8670fb7c2fa7c0eb8cef80b19d6f2c0a5dacef583bb5634d -->
~~~~markdown
---
title: E-Register über Taskwechsel schützen
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
  mode:
  - os-friendly
tags:
- task-switch
- ammx
sources:
- 47-a6000-adpcm.md
- 46-a6000-audio.md
- ../Projects/ADPCM_Decoder/tests/A6000-results.txt
apollo68080db:
  schema: 1
  id: BP-SAFETY-152
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
  os_version: A6000-Testumgebung der Kapitel 46 und 47
---

# E-Register über Taskwechsel schützen

**Warnung** · Core 12900

Der ADPCM-Player initialisiert das Apollo-SR-Bit $0800 einmal pro Task vor dem ASM-Pfad. Der MP3-Bericht nennt den Bibliothekseinstieg. Beide betreffen eigene Laufzeitkontexte. Keine pauschale SR-Schreibanweisung übernehmen. Vor einer Änderung Privilegien, OS und Taskwechsel prüfen.

## Quellen und Grenzen

- [47-a6000-adpcm.md](../../47-a6000-adpcm.md)
- [46-a6000-audio.md](../../46-a6000-audio.md)
- [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../../../Projects/ADPCM_Decoder/tests/A6000-results.txt)

~~~~

<!-- file safety/bp-safety-153-v1.md 923 a84a86493a224956f7f9a24b1fa92d48c8856aeb560425928fa26feb88127b21 -->
~~~~markdown
---
title: Nullwerte der PMU richtig lesen
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- cache
- counters
sources:
- 09-harness.md
- 46-a6000-audio.md
- ../AGENTS.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-153
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Nullwerte der PMU richtig lesen

**Warnung** · Methodik

Wenn DCH und DCM beide null liefern, ist keine Trefferquote bestimmbar. Entsprechend BPC und BPW behandeln. Eine niedrigere Zykluszahl kann trotz sinkendem IPC gewinnen. Versorgungslücken nur mit geeigneter Gegenprobe einer Ursache zuordnen.

## Quellen und Grenzen

- [09-harness.md](../../09-harness.md)
- [46-a6000-audio.md](../../46-a6000-audio.md)
- [../AGENTS.md](../../../AGENTS.md)

~~~~

<!-- file safety/bp-safety-156-v1.md 1115 31381e2661ca6535f278bb777ad67e2d8ddf96fe7cb36a5d1117ba5dae6173df -->
~~~~markdown
---
title: C und AMMX getrennt übersetzen
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- toolchain
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- abi
- compiler
sources:
- 09-harness.md
- ../AGENTS.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-156
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# C und AMMX getrennt übersetzen

**Warnung** · Methodik

Für GCC 6.5.0 gilt das Projektverbot für -m68080 mit -O2 bei C. C mit -O2 -m68020 -m68881 -ffast-math -fomit-frame-pointer -noixemul übersetzen, AMMX mit vasm -m68080. Versionen und Linkeroptionen festhalten. Im Listing Sprungweiten, symmetrischen Stack und Erhalt von D2–D7, A2–A6 und FP2–FP7 prüfen.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

## Quellen und Grenzen

- [09-harness.md](../../09-harness.md)
- [../AGENTS.md](../../../AGENTS.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)

~~~~

<!-- file safety/bp-safety-157-v1.md 1427 44a05a034a8b56e7de3ddc6872fd3edb50c4287932f67ba73354ffa8118f09b2 -->
~~~~markdown
---
title: V4 und A6000 vor dem Test unterscheiden
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- hardware
- deployment
sources:
- 47-a6000-adpcm.md
- ../Projects/ADPCM_Decoder/tests/A6000-results.txt
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-157
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# V4 und A6000 vor dem Test unterscheiden

**Warnung** · Core 12900

Die vorhandenen Profile unterscheiden V4 Standalone und UniCorn. Für A6000-Läufe mit Core 12900 sind 99 MHz eine zu prüfende Annahme. Identität und Takt vor Ort erfassen. Dateien nach ApolloExplorer-Transfer zurücklesen. Für amiagent (Port 7846) Zugangsdaten lokal halten. Die lokalen Adressen und die Relaiszuordnung vor Nutzung im Betriebsprofil prüfen. Neustartbedingungen angleichen und den externen Wiederherstellungsweg nur nach Freigabe verwenden.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

## Quellen und Grenzen

- [47-a6000-adpcm.md](../../47-a6000-adpcm.md)
- [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../../../Projects/ADPCM_Decoder/tests/A6000-results.txt)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)

~~~~

</details>

<!-- SHA256 cebf5ae27bc437879ecab0c69426bcc116d023651bdd251a5bf9dbd34694aa85 -->
