---
title: MPEG-Vollblock hat eine Fehlertoleranz
type: pitfall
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
- mpeg
- tolerance
- DCT-011
sources:
- 17-mpeg.md
- seq/DCT-011.i
- cores/core-11350/logs/DCT-011.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-109
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# MPEG-Vollblock hat eine Fehlertoleranz

**Warnung** · Core 11350

Die kombinierte IDCT mit Bewegungskompensation ist mit bis zu 15 LSB Abweichung als PASS aufgeführt. Damit scheidet sie als bitgleiche Referenz aus. Das isolierte Residual-Add und der DC-Sonderfall melden dagegen diff = 0.

## Quellen und Grenzen

- [17-mpeg.md](../../17-mpeg.md)
- [seq/DCT-011.i](../../seq/DCT-011.i)
- [cores/core-11350/logs/DCT-011.run01.log](../../cores/core-11350/logs/DCT-011.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
