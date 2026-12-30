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
