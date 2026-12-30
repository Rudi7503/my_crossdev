# Wegweiser durch die 68080-Befunde

Die Erstauswahl umfasst 113 Artikel aus 47 Kapiteln und der lokalen Sammlung.
Sie fasst ausgewählte Erkenntnisse zusammen. Vollständige Tabellen, Versuche
und abweichende Resultate stehen weiterhin in den Fachkapiteln.

**Leseregel.** Die Artikel sind Quellenreferate mit `verification: documented`.
Sie geben vorhandene Ergebnisse wieder. Die Migration enthält keine neuen
Hardwaretests. Bei einer Messung gelten die Bedingungen der zitierten Quelle.
Ein verlinktes Sequenzlog stützt nur seinen eigenen Mikrotest. Ein technischer
Hinweis mit `in_force: true` ersetzt keine Freigabe einer ASM-Optimierung.
Die [Formatbeschreibung](KNOWLEDGE-FORMAT.md) erklärt die Statusfelder.

## Offene Befunde

- [BP-AMX-009 · PAVGB und die abweichende Zuordnung von AMX-009](knowledge/ammx/bp-amx-009-v1.md)
- [BP-AMX-011 · BFLYW auf Core 11350 gesperrt](knowledge/ammx/bp-amx-011-v1.md)
- [BP-MEMORY-121 · Negative Nettozeit bei STR-001](knowledge/memory/bp-memory-121-v1.md)
- [BP-SAFETY-101 · v5 und v6 getrennt auswerten](knowledge/safety/bp-safety-101-v1.md)
- [BP-SAFETY-129 · W3-T16 braucht einen neuen Hardwarelauf](knowledge/safety/bp-safety-129-v1.md)

Die Nummern AMX-009 und AMX-011 bezeichnen in Kapitel 03 und unter `seq/`
verschiedene Operationen. Die zugehörigen Sequenzdateien zeigen die Abweichung.
Sie belegen weder PAVGB noch BFLYW. Für neue Messungen gilt weiterhin Harness v5.

## Bisherige Sammlung

Die bisherigen Best Practices und der Audio-Nachtrag wurden aus der
lokalen Sicherung von Phase 1 ausgewertet. Für den Abgleich stehen hier
die SHA-256-Werte der ursprünglichen Arbeitskopien. Die Originale bleiben
lokal erhalten. Netzadressen, lokale Pfade und Relaisbelegung bleiben im
Betriebsprofil. Die Messmethodik und die technischen Befunde sind unten
verlinkt.

- `68080-best-practices.md` · `6ea614931747292ba690cb9b3bca6da45908d7df0d5fba36c75caa8fb1366b92`
- `46-a6000-audio.md` · `556101f132737147b609492f2c810f9a08c9620d3ba0bdb5860b02cdeb8225a2`

### Hardware und Build

- [BP-SAFETY-157 · V4 und A6000 vor dem Test unterscheiden](knowledge/safety/bp-safety-157-v1.md)
- [BP-SAFETY-156 · C und AMMX getrennt übersetzen](knowledge/safety/bp-safety-156-v1.md)

### Messung und Korrektheit

- [BP-SAFETY-100 · Harness v5 als Pflichtmessung](knowledge/safety/bp-safety-100-v1.md)
- [BP-SAFETY-101 · v5 und v6 getrennt auswerten](knowledge/safety/bp-safety-101-v1.md)
- [BP-SAFETY-153 · Nullwerte der PMU richtig lesen](knowledge/safety/bp-safety-153-v1.md)
- [BP-GRAPHICS-154 · Spielzustand und Reihenfolge kontrollieren](knowledge/graphics/bp-graphics-154-v1.md)

### Breiten und Spiele

- [BP-AMMX-131 · PAVGB und PADDUSB ändern acht Bytes](knowledge/ammx/bp-ammx-131-v1.md)
- [BP-MEMORY-132 · MOVE32 kopiert in den geprüften Formen 16 Bytes](knowledge/memory/bp-memory-132-v1.md)
- [BP-AMMX-155 · Farben der Decoder-Tabelle einordnen](knowledge/ammx/bp-ammx-155-v1.md)
- [BP-MEMORY-128 · TOUCH im Fischvergleich](knowledge/memory/bp-memory-128-v1.md)
- [BP-GRAPHICS-133 · W5a mischt die Wasserphase vorab](knowledge/graphics/bp-graphics-133-v1.md)
- [BP-GRAPHICS-134 · W6 kombiniert direkten Zugriff und geteilte Oberfläche](knowledge/graphics/bp-graphics-134-v1.md)
- [BP-GRAPHICS-136 · PMULA nach dem Entpacken von RGB565](knowledge/graphics/bp-graphics-136-v1.md)
- [BP-GRAPHICS-144 · UNPACK1632 mit separatem Lesezeiger](knowledge/graphics/bp-graphics-144-v1.md)

### Audio und Taskwechsel

- [BP-EMAC-145 · Zwei MACL mit verschiedenen Akkumulatoren](knowledge/emac/bp-emac-145-v1.md)
- [BP-EMAC-146 · Akkumulatoren unmittelbar nacheinander lesen](knowledge/emac/bp-emac-146-v1.md)
- [BP-EMAC-147 · ACC2 und ACC3 vor Verwendung prüfen](knowledge/emac/bp-emac-147-v1.md)
- [BP-PIPELINE-148 · Bereichsprüfung mit einem Sprung](knowledge/pipeline/bp-pipeline-148-v1.md)
- [BP-SAFETY-149 · Skalierte Indizes in Huffman und Dequant prüfen](knowledge/safety/bp-safety-149-v1.md)
- [BP-AUDIO-150 · IMDCT spezialisieren und Filterbank einbetten](knowledge/audio/bp-audio-150-v1.md)
- [BP-AUDIO-151 · Bitpuffer im Register halten](knowledge/audio/bp-audio-151-v1.md)
- [BP-SAFETY-152 · E-Register über Taskwechsel schützen](knowledge/safety/bp-safety-152-v1.md)

Die sieben Artikel 145–151 beruhen auf den lokalen Ergänzungen vom
24. und 25. Dezember in Kapitel 46. Sie bleiben Entwürfe. Der veröffentlichte
Kapitelstand allein reicht für deren Überprüfung nicht aus.

## Kapitelverzeichnis

Jeder Artikel steht unter seiner Hauptquelle. Weitere Quellen sind direkt im
Artikel verlinkt. Die Reihenfolge folgt der Kapitelnummer.

### [01-fusing.md](01-fusing.md)

- [BP-FUS-001 · MOVE.L + ADD.L zur 3-Operanden-Fusion](knowledge/pipeline/bp-fus-001-v1.md)
- [BP-FUS-002 · MOVE.L + NEG.L](knowledge/pipeline/bp-fus-002-v1.md)
- [BP-FUS-003 · MOVEQ + OR.L](knowledge/pipeline/bp-fus-003-v1.md)
- [BP-FUS-004 · Zwei MOVE.L (An)+,(Am)+ werden zu einem 64-Bit-Move](knowledge/pipeline/bp-fus-004-v1.md)
- [BP-FUS-005 · Zwei CLR.L (An)+ werden zu einem Quad-Clear](knowledge/pipeline/bp-fus-005-v1.md)

### [02-bonding.md](02-bonding.md)

- [BP-BND-001 · Abhängiges MOVEQ + ADD mit zwei Zielen bonden](knowledge/pipeline/bp-bnd-001-v1.md)
- [BP-BND-002 · Gleiches Ziel ist Fusing, nicht Bonding](knowledge/pipeline/bp-bnd-002-v1.md)
- [BP-BND-003 · Zwei unabhängige ALU-Instruktionen sind normales Superscalar](knowledge/pipeline/bp-bnd-003-v1.md)
- [BP-BND-004 · MOVEM belegt Pipe 1 – unabhängige ALU daneben legen](knowledge/pipeline/bp-bnd-004-v1.md)
- [BP-BND-005 · Drei unabhängige ALU-Instruktionen auf Drei-Pipe-Cores](knowledge/pipeline/bp-bnd-005-v1.md)

### [03-ammx.md](03-ammx.md)

- [BP-AMX-001 · 64-Bit-LOAD/STORE statt zwei 32-Bit-Moves](knowledge/ammx/bp-amx-001-v1.md)
- [BP-AMX-002 · Acht Byte-Additionen mit PADDB](knowledge/ammx/bp-amx-002-v1.md)
- [BP-AMX-003 · Sättigende unsigned Byte-Adds mit PADDUSB](knowledge/ammx/bp-amx-003-v1.md)
- [BP-AMX-004 · Branchless Byte-Auswahl mit PCMPGTB + BSEL](knowledge/ammx/bp-amx-004-v1.md)
- [BP-AMX-005 · Chunky-to-Planar mit C2P](knowledge/ammx/bp-amx-005-v1.md)
- [BP-AMX-006 · 32-Bit-ARGB zu RGB565 mit PACK3216](knowledge/ammx/bp-amx-006-v1.md)
- [BP-AMX-007 · Vier 16-Bit-Lane-Additionen mit PADDW](knowledge/ammx/bp-amx-007-v1.md)
- [BP-AMX-008 · 16-Bit-Lane-Max mit PCMPGTW + BSEL (gemessen)](knowledge/ammx/bp-amx-008-v1.md)
- [BP-AMX-009 · PAVGB und die abweichende Zuordnung von AMX-009](knowledge/ammx/bp-amx-009-v1.md) · Konflikt
- [BP-AMX-010 · Emulation von PACKSSWB (Signed Saturation Word-zu-Byte mit PACKUSWB + Bias-Trick)](knowledge/ammx/bp-amx-010-v1.md)
- [BP-AMX-011 · BFLYW auf Core 11350 gesperrt](knowledge/ammx/bp-amx-011-v1.md) · Konflikt

### [04-register.md](04-register.md)

- [BP-REG-001 · E-Register als 64-Bit-Speicher – aber nicht als Allzweck-ALU](knowledge/pipeline/bp-reg-001-v1.md)
- [BP-REG-002 · B-Register nur mit den erlaubten Legacy-Formen](knowledge/pipeline/bp-reg-002-v1.md)
- [BP-REG-003 · Long/Quad-Updates statt Byte/Word-Merges](knowledge/pipeline/bp-reg-003-v1.md)
- [BP-REG-004 · Adressarithmetik in der EA-Einheit mit LEA](knowledge/pipeline/bp-reg-004-v1.md)
- [BP-REG-005 · Keine 3-Operanden-Syntax erzwingen](knowledge/pipeline/bp-reg-005-v1.md)

### [05-timing.md](05-timing.md)

- [BP-TIM-001 · Division durch eine Zweierpotenz durch Shift ersetzen](knowledge/pipeline/bp-tim-001-v1.md)
- [BP-TIM-002 · Adresse mit LEA erzeugen, nicht über ALU->EA](knowledge/pipeline/bp-tim-002-v1.md)
- [BP-TIM-003 · EA->EA-Ketten haben keine Latenz](knowledge/pipeline/bp-tim-003-v1.md)
- [BP-TIM-004 · Fünf Register mit MOVEM statt fünf MOVE.L](knowledge/pipeline/bp-tim-004-v1.md)
- [BP-TIM-005 · MOVE16 ist vier Takte – nicht automatisch schneller](knowledge/pipeline/bp-tim-005-v1.md)

### [06-memory.md](06-memory.md)

- [BP-MEM-001 · Zwei Long-Writes an einer Quad-Grenze ausrichten](knowledge/memory/bp-mem-001-v1.md)
- [BP-MEM-002 · TOUCH mit 12–15 Takten Vorlauf](knowledge/memory/bp-mem-002-v1.md)
- [BP-MEM-003 · Sequentielle Loads lösen den Auto-Prefetch aus](knowledge/memory/bp-mem-003-v1.md)
- [BP-MEM-004 · 32-Byte-Burst mit acht Long-Loads füllen](knowledge/memory/bp-mem-004-v1.md)
- [BP-MEM-005 · 64-Bit-Load/Store statt zweier 32-Bit-Zugriffe](knowledge/memory/bp-mem-005-v1.md)

### [07-patterns.md](07-patterns.md)

- [BP-PAT-001 · Kopierschleife mit 16 Byte pro Iteration](knowledge/memory/bp-pat-001-v1.md)
- [BP-PAT-002 · Clear-Schleife mit 8 Byte pro Iteration](knowledge/memory/bp-pat-002-v1.md)
- [BP-PAT-003 · Zeiger in der EA-Einheit fortschreiben](knowledge/memory/bp-pat-003-v1.md)
- [BP-PAT-004 · Branchless Byte-Blend mit AMMX](knowledge/memory/bp-pat-004-v1.md)
- [BP-PAT-005 · 32-Byte-Kopierburst pro Iteration](knowledge/memory/bp-pat-005-v1.md)

### [08-antipatterns.md](08-antipatterns.md)

- [BP-ANTI-001 · NOP zwischen MOVE und abhängigem ADD](knowledge/pipeline/bp-anti-001-v1.md)
- [BP-ANTI-002 · 68060-Scheduling durch Einschub einer unabhängigen Instruktion](knowledge/pipeline/bp-anti-002-v1.md)
- [BP-ANTI-003 · Word-Updates statt Long-Updates](knowledge/pipeline/bp-anti-003-v1.md)
- [BP-ANTI-004 · Zwei mehrzyklische Instruktionen auf Pipe 1 erwarten](knowledge/pipeline/bp-anti-004-v1.md)
- [BP-ANTI-005 · Unausgerichtete Long-Writes](knowledge/pipeline/bp-anti-005-v1.md)
- [BP-ANTI-006 · TOUCH unmittelbar vor dem Load](knowledge/pipeline/bp-anti-006-v1.md)
- [BP-ANTI-007 · Entrollung und Datenabhängigkeiten trennen](knowledge/pipeline/bp-anti-007-v1.md)

### [09-harness.md](09-harness.md)

- [BP-SAFETY-100 · Harness v5 als Pflichtmessung](knowledge/safety/bp-safety-100-v1.md) · Hinweis
- [BP-SAFETY-101 · v5 und v6 getrennt auswerten](knowledge/safety/bp-safety-101-v1.md) · Konflikt
- [BP-SAFETY-153 · Nullwerte der PMU richtig lesen](knowledge/safety/bp-safety-153-v1.md) · Hinweis
- [BP-SAFETY-156 · C und AMMX getrennt übersetzen](knowledge/safety/bp-safety-156-v1.md) · Hinweis

### [10-adpcm.md](10-adpcm.md)

- [BP-AUDIO-102 · ADPCM nach Kanalmodus auswerten](knowledge/audio/bp-audio-102-v1.md)

### [11-adpcm-candidates.md](11-adpcm-candidates.md)

- [BP-AUDIO-103 · MOVEX im Bitstrom von geschätzten Varianten trennen](knowledge/audio/bp-audio-103-v1.md)

### [12-matrix.md](12-matrix.md)

- [BP-FPU-104 · 4×4-FPU und Rechenuntergrenze](knowledge/fpu/bp-fpu-104-v1.md)

### [13-fft.md](13-fft.md)

- [BP-FPU-105 · FFT-Schmetterlinge ohne BFLYW](knowledge/fpu/bp-fpu-105-v1.md) · Hinweis

### [14-dct.md](14-dct.md)

- [BP-FPU-106 · FDCT in gerade und ungerade Beiträge zerlegen](knowledge/fpu/bp-fpu-106-v1.md)

### [15-mdct.md](15-mdct.md)

- [BP-AUDIO-107 · Overlap-Add und vollständige IMDCT auseinanderhalten](knowledge/audio/bp-audio-107-v1.md)

### [16-jpeg.md](16-jpeg.md)

- [BP-GRAPHICS-108 · JPEG mit ausschließlich DC-Anteil](knowledge/graphics/bp-graphics-108-v1.md)

### [17-mpeg.md](17-mpeg.md)

- [BP-GRAPHICS-109 · MPEG-Vollblock hat eine Fehlertoleranz](knowledge/graphics/bp-graphics-109-v1.md) · Hinweis

### [18-h264.md](18-h264.md)

- [BP-GRAPHICS-110 · H.264 mit kombinierter Bewegungskompensation](knowledge/graphics/bp-graphics-110-v1.md)

### [19-sprite-blit.md](19-sprite-blit.md)

- [BP-GRAPHICS-111 · Blit-Verfahren nach Kachelgröße wählen](knowledge/graphics/bp-graphics-111-v1.md)

### [20-sprite-transparency.md](20-sprite-transparency.md)

- [BP-GRAPHICS-112 · Transparente Pixel beim Schreiben auslassen](knowledge/graphics/bp-graphics-112-v1.md)

### [21-sprite-alpha-pmula.md](21-sprite-alpha-pmula.md)

- [BP-GRAPHICS-113 · PMULA mit inverser Alpha-Konvention](knowledge/graphics/bp-graphics-113-v1.md)

### [22-sprite-alpha-pmula-golden.md](22-sprite-alpha-pmula-golden.md)

- [BP-GRAPHICS-113 · PMULA mit inverser Alpha-Konvention](knowledge/graphics/bp-graphics-113-v1.md)

### [23-rgb565-alpha.md](23-rgb565-alpha.md)

- [BP-GRAPHICS-114 · RGB565 benötigt eine eigene Referenz](knowledge/graphics/bp-graphics-114-v1.md)

### [24-pmula-unroll-256.md](24-pmula-unroll-256.md)

- [BP-GRAPHICS-115 · PMULA mit Speicheroperand vergleichen](knowledge/graphics/bp-graphics-115-v1.md)

### [25-pmula-fullhd.md](25-pmula-fullhd.md)

- [BP-GRAPHICS-115 · PMULA mit Speicheroperand vergleichen](knowledge/graphics/bp-graphics-115-v1.md)

### [26-coding-guidelines.md](26-coding-guidelines.md)

- [BP-MEMORY-116 · Tabelle und direkte Berechnung vergleichen](knowledge/memory/bp-memory-116-v1.md)

### [27-hurrican-blitting.md](27-hurrican-blitting.md)

- [BP-GRAPHICS-117 · Nullblöcke nur bei teurer Zielarbeit überspringen](knowledge/graphics/bp-graphics-117-v1.md)
- [BP-GRAPHICS-118 · Quantisierung der Schockwelle vergleichen](knowledge/graphics/bp-graphics-118-v1.md)
- [BP-GRAPHICS-144 · UNPACK1632 mit separatem Lesezeiger](knowledge/graphics/bp-graphics-144-v1.md)

### [28-corpus-optimizations.md](28-corpus-optimizations.md)

- [BP-PIPELINE-119 · Interleaving je Matrixgröße prüfen](knowledge/pipeline/bp-pipeline-119-v1.md)

### [29-wavelet-dwt.md](29-wavelet-dwt.md)

- [BP-AMMX-120 · Wavelet-Schleifen getrennt entrollen](knowledge/ammx/bp-ammx-120-v1.md)

### [30-memory-string-sorting.md](30-memory-string-sorting.md)

- [BP-MEMORY-121 · Negative Nettozeit bei STR-001](knowledge/memory/bp-memory-121-v1.md) · Konflikt

### [31-branchless-bst.md](31-branchless-bst.md)

- [BP-PIPELINE-122 · Baumlayout vor dem Schleifenvergleich festlegen](knowledge/pipeline/bp-pipeline-122-v1.md)

### [32-harness-v6-and-bfly.md](32-harness-v6-and-bfly.md)

- [BP-PIPELINE-123 · Nutzdaten und Busverkehr getrennt zählen](knowledge/pipeline/bp-pipeline-123-v1.md)

### [33-nop-calibration-and-pipelines.md](33-nop-calibration-and-pipelines.md)

- [BP-PIPELINE-124 · NOP als eigene Kalibrierung](knowledge/pipeline/bp-pipeline-124-v1.md)

### [34-complete-harness-v6-reference.md](34-complete-harness-v6-reference.md)

- [BP-AMX-011 · BFLYW auf Core 11350 gesperrt](knowledge/ammx/bp-amx-011-v1.md) · Konflikt
- [BP-PIPELINE-123 · Nutzdaten und Busverkehr getrennt zählen](knowledge/pipeline/bp-pipeline-123-v1.md)
- [BP-PIPELINE-124 · NOP als eigene Kalibrierung](knowledge/pipeline/bp-pipeline-124-v1.md)
- [BP-SAFETY-101 · v5 und v6 getrennt auswerten](knowledge/safety/bp-safety-101-v1.md) · Konflikt

### [35-saga-display-and-bandwidth.md](35-saga-display-and-bandwidth.md)

- [BP-GRAPHICS-125 · SAGA-Bandbreite unter aktiver Ausgabe messen](knowledge/graphics/bp-graphics-125-v1.md)

### [36-vbl-frequencies-and-triple-buffering.md](36-vbl-frequencies-and-triple-buffering.md)

- [BP-GRAPHICS-126 · VBL an den tatsächlichen Grafikmodus binden](knowledge/graphics/bp-graphics-126-v1.md)

### [37-water-ammx.md](37-water-ammx.md)

- [BP-GRAPHICS-127 · W2 tauscht Speicher gegen weniger Umwandlungen](knowledge/graphics/bp-graphics-127-v1.md)

### [38-water-touch.md](38-water-touch.md)

- [BP-MEMORY-128 · TOUCH im Fischvergleich](knowledge/memory/bp-memory-128-v1.md)
- [BP-SAFETY-129 · W3-T16 braucht einen neuen Hardwarelauf](knowledge/safety/bp-safety-129-v1.md) · Konflikt

### [39-water-reuse.md](39-water-reuse.md)

- [BP-GRAPHICS-130 · W4 spart Quelldaten ohne gesicherten Zeitgewinn](knowledge/graphics/bp-graphics-130-v1.md)

### [40-ammx-128.md](40-ammx-128.md)

- [BP-AMMX-131 · PAVGB und PADDUSB ändern acht Bytes](knowledge/ammx/bp-ammx-131-v1.md)
- [BP-AMMX-155 · Farben der Decoder-Tabelle einordnen](knowledge/ammx/bp-ammx-155-v1.md)

### [41-move-family.md](41-move-family.md)

- [BP-MEMORY-132 · MOVE32 kopiert in den geprüften Formen 16 Bytes](knowledge/memory/bp-memory-132-v1.md) · Hinweis

### [42-water-premix.md](42-water-premix.md)

- [BP-GRAPHICS-133 · W5a mischt die Wasserphase vorab](knowledge/graphics/bp-graphics-133-v1.md)
- [BP-GRAPHICS-154 · Spielzustand und Reihenfolge kontrollieren](knowledge/graphics/bp-graphics-154-v1.md)

### [43-water-strips.md](43-water-strips.md)

- [BP-GRAPHICS-134 · W6 kombiniert direkten Zugriff und geteilte Oberfläche](knowledge/graphics/bp-graphics-134-v1.md)

### [44-matrix-a6000-benchmark.md](44-matrix-a6000-benchmark.md)

- [BP-FPU-135 · Matrixverfahren über die geforderte Genauigkeit auswählen](knowledge/fpu/bp-fpu-135-v1.md)

### [45-soft-lamp-pmula.md](45-soft-lamp-pmula.md)

- [BP-GRAPHICS-136 · PMULA nach dem Entpacken von RGB565](knowledge/graphics/bp-graphics-136-v1.md)

### [46-a6000-audio.md](46-a6000-audio.md)

- [BP-AUDIO-139 · Q14 beim Packen prüfen](knowledge/audio/bp-audio-139-v1.md)
- [BP-AUDIO-140 · Tap 0 in E16 bis E23 behalten](knowledge/audio/bp-audio-140-v1.md)
- [BP-AUDIO-141 · MP2-Tripel bei festen Adressen nachprüfen](knowledge/audio/bp-audio-141-v1.md)
- [BP-AUDIO-150 · IMDCT spezialisieren und Filterbank einbetten](knowledge/audio/bp-audio-150-v1.md) · Entwurf
- [BP-AUDIO-151 · Bitpuffer im Register halten](knowledge/audio/bp-audio-151-v1.md) · Entwurf
- [BP-AUDIO-159 · Huffman-Präfix und Vorzeichen trennen](knowledge/audio/bp-audio-159-v1.md)
- [BP-AUDIO-160 · MP2 vor der Multiplikation zentrieren](knowledge/audio/bp-audio-160-v1.md)
- [BP-AUDIO-162 · Rundungsrichtung bei ungeraden Taps umkehren](knowledge/audio/bp-audio-162-v1.md)
- [BP-AUDIO-164 · DCT-Spiegelung gegen Positionsrauschen prüfen](knowledge/audio/bp-audio-164-v1.md)
- [BP-EMAC-137 · Unabhängige ADDQ mit MACL kombinieren](knowledge/emac/bp-emac-137-v1.md)
- [BP-EMAC-138 · PMULH und MACL im Wechsel verlieren Zeit](knowledge/emac/bp-emac-138-v1.md)
- [BP-EMAC-145 · Zwei MACL mit verschiedenen Akkumulatoren](knowledge/emac/bp-emac-145-v1.md) · Entwurf
- [BP-EMAC-146 · Akkumulatoren unmittelbar nacheinander lesen](knowledge/emac/bp-emac-146-v1.md) · Entwurf
- [BP-EMAC-147 · ACC2 und ACC3 vor Verwendung prüfen](knowledge/emac/bp-emac-147-v1.md) · Entwurf
- [BP-MEMORY-158 · Zwei kurze Datenströme beim Löschen vergleichen](knowledge/memory/bp-memory-158-v1.md)
- [BP-MEMORY-161 · Nächste Ringadresse zwischen Vektoroperationen bilden](knowledge/memory/bp-memory-161-v1.md)
- [BP-MEMORY-163 · Ringzeile im Acht-Byte-Raster schreiben](knowledge/memory/bp-memory-163-v1.md)
- [BP-PIPELINE-148 · Bereichsprüfung mit einem Sprung](knowledge/pipeline/bp-pipeline-148-v1.md) · Entwurf
- [BP-SAFETY-149 · Skalierte Indizes in Huffman und Dequant prüfen](knowledge/safety/bp-safety-149-v1.md) · Entwurf

### [47-a6000-adpcm.md](47-a6000-adpcm.md)

- [BP-AUDIO-142 · ADPCM-Blöcke bündeln](knowledge/audio/bp-audio-142-v1.md)
- [BP-AUDIO-143 · ADPCM mit direktem Speicheroperanden](knowledge/audio/bp-audio-143-v1.md)
- [BP-SAFETY-152 · E-Register über Taskwechsel schützen](knowledge/safety/bp-safety-152-v1.md) · Hinweis
- [BP-SAFETY-157 · V4 und A6000 vor dem Test unterscheiden](knowledge/safety/bp-safety-157-v1.md) · Hinweis
