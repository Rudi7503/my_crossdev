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
