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
