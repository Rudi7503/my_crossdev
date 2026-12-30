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
