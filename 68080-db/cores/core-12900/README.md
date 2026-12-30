# A6000 · UniCorn · Core 12900

[68080 Best Practices](../../68080-best-practices.md) · [AMMX-Breiten](../../68080-best-practices.md#bp-ammx-131-v1) · [MOVE32](../../68080-best-practices.md#bp-memory-132-v1)

[Wissensübersicht](../../KNOWLEDGE-MAP.md) · [MP2 und MP3](../../46-a6000-audio.md) · [ADPCM](../../47-a6000-adpcm.md)

PCR 1088/1 und VCoreRev 12900 gehören zu den dokumentierten Audioläufen.
Die 99 MHz der Zeitumrechnung vor einem neuen Lauf prüfen. Decoder-Tabelle
und Firmware liegen nur lokal vor. Der Dateiname einer Firmware ist kein
Nachweis für den aktuell geladenen Core.

## Befunde zum Core

- [BP-AMMX-131 · PAVGB und PADDUSB ändern acht Bytes](../../knowledge/ammx/bp-ammx-131-v1.md)
- [BP-AMMX-155 · Farben der Decoder-Tabelle einordnen](../../knowledge/ammx/bp-ammx-155-v1.md)
- [BP-AUDIO-139 · Q14 beim Packen prüfen](../../knowledge/audio/bp-audio-139-v1.md)
- [BP-AUDIO-140 · Tap 0 in E16 bis E23 behalten](../../knowledge/audio/bp-audio-140-v1.md)
- [BP-AUDIO-141 · MP2-Tripel bei festen Adressen nachprüfen](../../knowledge/audio/bp-audio-141-v1.md)
- [BP-AUDIO-142 · ADPCM-Blöcke bündeln](../../knowledge/audio/bp-audio-142-v1.md)
- [BP-AUDIO-143 · ADPCM mit direktem Speicheroperanden](../../knowledge/audio/bp-audio-143-v1.md)
- [BP-AUDIO-150 · IMDCT spezialisieren und Filterbank einbetten](../../knowledge/audio/bp-audio-150-v1.md) · Entwurf
- [BP-AUDIO-151 · Bitpuffer im Register halten](../../knowledge/audio/bp-audio-151-v1.md) · Entwurf
- [BP-AUDIO-159 · Huffman-Präfix und Vorzeichen trennen](../../knowledge/audio/bp-audio-159-v1.md)
- [BP-AUDIO-160 · MP2 vor der Multiplikation zentrieren](../../knowledge/audio/bp-audio-160-v1.md)
- [BP-AUDIO-162 · Rundungsrichtung bei ungeraden Taps umkehren](../../knowledge/audio/bp-audio-162-v1.md)
- [BP-AUDIO-164 · DCT-Spiegelung gegen Positionsrauschen prüfen](../../knowledge/audio/bp-audio-164-v1.md)
- [BP-EMAC-137 · Unabhängige ADDQ mit MACL kombinieren](../../knowledge/emac/bp-emac-137-v1.md)
- [BP-EMAC-138 · PMULH und MACL im Wechsel verlieren Zeit](../../knowledge/emac/bp-emac-138-v1.md)
- [BP-EMAC-145 · Zwei MACL mit verschiedenen Akkumulatoren](../../knowledge/emac/bp-emac-145-v1.md) · Entwurf
- [BP-EMAC-146 · Akkumulatoren unmittelbar nacheinander lesen](../../knowledge/emac/bp-emac-146-v1.md) · Entwurf
- [BP-EMAC-147 · ACC2 und ACC3 vor Verwendung prüfen](../../knowledge/emac/bp-emac-147-v1.md) · Entwurf
- [BP-FPU-135 · Matrixverfahren über die geforderte Genauigkeit auswählen](../../knowledge/fpu/bp-fpu-135-v1.md)
- [BP-GRAPHICS-118 · Quantisierung der Schockwelle vergleichen](../../knowledge/graphics/bp-graphics-118-v1.md)
- [BP-GRAPHICS-127 · W2 tauscht Speicher gegen weniger Umwandlungen](../../knowledge/graphics/bp-graphics-127-v1.md)
- [BP-GRAPHICS-130 · W4 spart Quelldaten ohne gesicherten Zeitgewinn](../../knowledge/graphics/bp-graphics-130-v1.md)
- [BP-GRAPHICS-133 · W5a mischt die Wasserphase vorab](../../knowledge/graphics/bp-graphics-133-v1.md)
- [BP-GRAPHICS-134 · W6 kombiniert direkten Zugriff und geteilte Oberfläche](../../knowledge/graphics/bp-graphics-134-v1.md)
- [BP-GRAPHICS-136 · PMULA nach dem Entpacken von RGB565](../../knowledge/graphics/bp-graphics-136-v1.md)
- [BP-GRAPHICS-144 · UNPACK1632 mit separatem Lesezeiger](../../knowledge/graphics/bp-graphics-144-v1.md)
- [BP-MEMORY-128 · TOUCH im Fischvergleich](../../knowledge/memory/bp-memory-128-v1.md)
- [BP-MEMORY-132 · MOVE32 kopiert in den geprüften Formen 16 Bytes](../../knowledge/memory/bp-memory-132-v1.md)
- [BP-MEMORY-158 · Zwei kurze Datenströme beim Löschen vergleichen](../../knowledge/memory/bp-memory-158-v1.md)
- [BP-MEMORY-161 · Nächste Ringadresse zwischen Vektoroperationen bilden](../../knowledge/memory/bp-memory-161-v1.md)
- [BP-MEMORY-163 · Ringzeile im Acht-Byte-Raster schreiben](../../knowledge/memory/bp-memory-163-v1.md)
- [BP-PIPELINE-148 · Bereichsprüfung mit einem Sprung](../../knowledge/pipeline/bp-pipeline-148-v1.md) · Entwurf
- [BP-SAFETY-129 · W3-T16 braucht einen neuen Hardwarelauf](../../knowledge/safety/bp-safety-129-v1.md) · Konflikt
- [BP-SAFETY-149 · Skalierte Indizes in Huffman und Dequant prüfen](../../knowledge/safety/bp-safety-149-v1.md) · Entwurf
- [BP-SAFETY-152 · E-Register über Taskwechsel schützen](../../knowledge/safety/bp-safety-152-v1.md)
- [BP-SAFETY-157 · V4 und A6000 vor dem Test unterscheiden](../../knowledge/safety/bp-safety-157-v1.md)
