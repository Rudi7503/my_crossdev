---
title: Division durch eine Zweierpotenz durch Shift ersetzen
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
- division
- shift
- TIM-001
sources:
- 05-timing.md
- seq/TIM-001.i
- cores/core-11350/logs/TIM-001.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Division durch eine Zweierpotenz durch Shift ersetzen

**Quellenbefund** · Core 11350

LSR ersetzt vorzeichenlose Division durch Zweierpotenzen. Bei negativen Zahlen rundet ASR anders als die C-Division gegen null. Mit −3 geteilt durch 2 gegenprüfen.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-001.i](../../seq/TIM-001.i)
- [cores/core-11350/logs/TIM-001.run01.log](../../cores/core-11350/logs/TIM-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
