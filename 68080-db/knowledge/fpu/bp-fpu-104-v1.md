---
title: 4×4-FPU und Rechenuntergrenze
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
- matrix
- latency
- MAT-003
sources:
- 12-matrix.md
- seq/MAT-003.i
- cores/core-11350/logs/MAT-003.run01.log
apollo68080db:
  schema: 1
  id: BP-FPU-104
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 4×4-FPU und Rechenuntergrenze

**Quellenbefund** · Core 11350

Für 64 Multiplikationen und 48 Additionen modelliert das Kapitel 112 Ausgabeschritte und sechs Takte bis zum letzten Ergebnis. MAT-003 benötigt tatsächlich 184 Takte. Beim Vergleich mit Festkomma die geänderte Genauigkeit ausweisen.

## Quellen und Grenzen

- [12-matrix.md](../../12-matrix.md)
- [seq/MAT-003.i](../../seq/MAT-003.i)
- [cores/core-11350/logs/MAT-003.run01.log](../../cores/core-11350/logs/MAT-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
