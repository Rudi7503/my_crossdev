---
title: MOVE16 ist vier Takte – nicht automatisch schneller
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
- move16
- alignment
- TIM-005
sources:
- 05-timing.md
- seq/TIM-005.i
- cores/core-11350/logs/TIM-005.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVE16 ist vier Takte – nicht automatisch schneller

**Quellenbefund** · Core 11350

MOVE16 bewegt einen großen Block. Für den Vergleich mit Long- oder AMMX-Kopien auch Ausrichtung, Rest und Adressfortschaltung einrechnen.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-005.i](../../seq/TIM-005.i)
- [cores/core-11350/logs/TIM-005.run01.log](../../cores/core-11350/logs/TIM-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
