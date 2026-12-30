---
title: PMULA mit Speicheroperand vergleichen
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
- unroll
- blending
- BLT-004
- BLT-005
sources:
- 24-pmula-unroll-256.md
- 25-pmula-fullhd.md
- seq/BLT-004.i
- cores/core-11350/logs/BLT-004.run01.log
- seq/BLT-005.i
- cores/core-11350/logs/BLT-005.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-115
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PMULA mit Speicheroperand vergleichen

**Quellenbefund** · Core 11350

Für 32 Byte sinkt der Aufwand beim vierfach entrollten Kern von 16 auf 13 Takte mit Memory-VEA. Das entspricht 1,625 Takten je Pixel im Block. Für das Full-HD-Bild nennt Kapitel 25 dagegen 3,103 Takte je Pixel.

## Quellen und Grenzen

- [24-pmula-unroll-256.md](../../24-pmula-unroll-256.md)
- [25-pmula-fullhd.md](../../25-pmula-fullhd.md)
- [seq/BLT-004.i](../../seq/BLT-004.i)
- [cores/core-11350/logs/BLT-004.run01.log](../../cores/core-11350/logs/BLT-004.run01.log)
- [seq/BLT-005.i](../../seq/BLT-005.i)
- [cores/core-11350/logs/BLT-005.run01.log](../../cores/core-11350/logs/BLT-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
