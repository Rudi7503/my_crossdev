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
