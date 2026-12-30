---
title: NOP als eigene Kalibrierung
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
- nop
- calibration
sources:
- 33-nop-calibration-and-pipelines.md
- 34-complete-harness-v6-reference.md
- cores/core-11350/suites_v6/nop_v6_logs/NOP-001.run01.log
- cores/core-11350/suites_v6/nop_v6_logs/NOP-009.run01.log
apollo68080db:
  schema: 1
  id: BP-PIPELINE-124
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# NOP als eigene Kalibrierung

**Quellenbefund** · Core 11350

Die v6-Reihe NOP-001 bis NOP-009 weist sechs zusätzliche Takte je NOP und ausschließlich IEP1 aus. Diese Kosten gelten für die geprüfte Folge. Ein NOP zwischen zwei Instruktionen verändert auch deren Paarungsmöglichkeit.

## Quellen und Grenzen

- [33-nop-calibration-and-pipelines.md](../../33-nop-calibration-and-pipelines.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [cores/core-11350/suites_v6/nop_v6_logs/NOP-001.run01.log](../../cores/core-11350/suites_v6/nop_v6_logs/NOP-001.run01.log)
- [cores/core-11350/suites_v6/nop_v6_logs/NOP-009.run01.log](../../cores/core-11350/suites_v6/nop_v6_logs/NOP-009.run01.log)
