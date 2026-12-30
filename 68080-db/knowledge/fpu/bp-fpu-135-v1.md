---
title: Matrixverfahren über die geforderte Genauigkeit auswählen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- matrix
- precision
- MAT-004
sources:
- 44-matrix-a6000-benchmark.md
- log-v6/MAT-004_a6000.log
- seq-v6/MAT-004.i
apollo68080db:
  schema: 1
  id: BP-FPU-135
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Matrixverfahren über die geforderte Genauigkeit auswählen

**Quellenbefund** · Core 12900

Für 4×4 nennt das Kapitel 57 Takte für 16-Bit-AMMX, 148 für Dual-ACC-Festkomma und 184 für Float. Vor dem Vergleich Skalierung und Überlaufgrenzen festlegen. Diese Formate liefern unterschiedliche numerische Verträge.

## Quellen und Grenzen

- [44-matrix-a6000-benchmark.md](../../44-matrix-a6000-benchmark.md)
- [log-v6/MAT-004_a6000.log](../../log-v6/MAT-004_a6000.log)
- [seq-v6/MAT-004.i](../../seq-v6/MAT-004.i)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
