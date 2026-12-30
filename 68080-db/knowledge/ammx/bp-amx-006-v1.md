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
