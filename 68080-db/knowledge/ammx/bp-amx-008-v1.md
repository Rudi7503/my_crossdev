---
title: 16-Bit-Lane-Max mit PCMPGTW + BSEL (gemessen)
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
- maximum
- comparison
- AMX-008
sources:
- 03-ammx.md
- seq/AMX-008.i
- cores/core-11350/logs/AMX-008.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-008
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 16-Bit-Lane-Max mit PCMPGTW + BSEL (gemessen)

**Quellenbefund** · Core 11350

PCMPGTW und BSEL wählen für jedes Wort einen der beiden Eingangswerte. Vorzeichenbereich und Gleichheit gezielt gegen den skalaren Vergleich testen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-008.i](../../seq/AMX-008.i)
- [cores/core-11350/logs/AMX-008.run01.log](../../cores/core-11350/logs/AMX-008.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
