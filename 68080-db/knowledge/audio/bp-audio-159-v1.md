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
