---
title: EA->EA-Ketten haben keine Latenz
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
- effective
- address
- TIM-003
sources:
- 05-timing.md
- seq/TIM-003.i
- cores/core-11350/logs/TIM-003.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# EA->EA-Ketten haben keine Latenz

**Quellenbefund** · Core 11350

Aufeinanderfolgende Adressberechnungen als eigene Vergleichsfolge messen. Das Verhalten der EA-Kette lässt sich nicht auf beliebige ALU-Abhängigkeiten übertragen.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-003.i](../../seq/TIM-003.i)
- [cores/core-11350/logs/TIM-003.run01.log](../../cores/core-11350/logs/TIM-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
