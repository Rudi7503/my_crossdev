---
title: Fünf Register mit MOVEM statt fünf MOVE.L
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
- movem
- transfer
- TIM-004
sources:
- 05-timing.md
- seq/TIM-004.i
- cores/core-11350/logs/TIM-004.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Fünf Register mit MOVEM statt fünf MOVE.L

**Quellenbefund** · Core 11350

Für fünf Register MOVEM mit fünf Einzeltransfers vergleichen. Dieselbe Reihenfolge im Speicher und dieselbe abschließende Zeigerposition sicherstellen.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-004.i](../../seq/TIM-004.i)
- [cores/core-11350/logs/TIM-004.run01.log](../../cores/core-11350/logs/TIM-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
