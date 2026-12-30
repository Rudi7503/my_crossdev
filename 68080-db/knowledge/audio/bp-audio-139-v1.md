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
