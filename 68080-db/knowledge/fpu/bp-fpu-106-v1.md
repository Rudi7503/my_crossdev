---
title: FDCT in gerade und ungerade Beiträge zerlegen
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
- dct
- transform
- DCT-001
sources:
- 14-dct.md
- seq/DCT-001.i
- cores/core-11350/logs/DCT-001.run01.log
apollo68080db:
  schema: 1
  id: BP-FPU-106
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# FDCT in gerade und ungerade Beiträge zerlegen

**Quellenbefund** · Core 11350

Bei der 8×8-Transformation zuerst die symmetrischen Eingangspaare in Summen und Differenzen zerlegen. Das Kapitel berichtet für die 2D-FDCT 909 statt 1.174 Takte. Die Sequenz DCT-001 deckt nur eine Teiloperation ab.

## Quellen und Grenzen

- [14-dct.md](../../14-dct.md)
- [seq/DCT-001.i](../../seq/DCT-001.i)
- [cores/core-11350/logs/DCT-001.run01.log](../../cores/core-11350/logs/DCT-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
