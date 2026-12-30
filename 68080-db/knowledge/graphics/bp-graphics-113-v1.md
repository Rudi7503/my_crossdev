---
title: PMULA mit inverser Alpha-Konvention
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
- pmula
- alpha
- BLT-003
sources:
- 21-sprite-alpha-pmula.md
- 22-sprite-alpha-pmula-golden.md
- cores/core-11350/golden/pmula_golden.log
- seq/BLT-003.i
- cores/core-11350/logs/BLT-003.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-113
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PMULA mit inverser Alpha-Konvention

**Quellenbefund** · Core 11350

Bei Alpha 0 gilt aRGB, bei 255 bRGB. Dazwischen gilt pro Kanal min(255, aRGB + ((alpha × bRGB) >> 8)). Das Ergebnis hat ein Nullbyte an der Alphaposition. Der Golden-Test umfasst alle 256 Faktoren und 10.000 Zufallsvektoren.

## Quellen und Grenzen

- [21-sprite-alpha-pmula.md](../../21-sprite-alpha-pmula.md)
- [22-sprite-alpha-pmula-golden.md](../../22-sprite-alpha-pmula-golden.md)
- [cores/core-11350/golden/pmula_golden.log](../../cores/core-11350/golden/pmula_golden.log)
- [seq/BLT-003.i](../../seq/BLT-003.i)
- [cores/core-11350/logs/BLT-003.run01.log](../../cores/core-11350/logs/BLT-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
