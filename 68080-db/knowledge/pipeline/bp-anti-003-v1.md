---
title: Word-Updates statt Long-Updates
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
- partial
- writes
- ANTI-003
sources:
- 08-antipatterns.md
- seq/ANTI-003.i
- cores/core-11350/logs/ANTI-003.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Word-Updates statt Long-Updates

**Quellenbefund** · Core 11350

Ein Word-Update lässt das obere Halbwort stehen. Eine Long-Alternative erst nach Prüfung aller späteren Leser des Registers auswählen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-003.i](../../seq/ANTI-003.i)
- [cores/core-11350/logs/ANTI-003.run01.log](../../cores/core-11350/logs/ANTI-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
