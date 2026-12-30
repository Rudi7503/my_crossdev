---
title: H.264 mit kombinierter Bewegungskompensation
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
- h264
- hadamard
- DCT-012
sources:
- 18-h264.md
- seq/DCT-012.i
- cores/core-11350/logs/DCT-012.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-110
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# H.264 mit kombinierter Bewegungskompensation

**Quellenbefund** · Core 11350

Der kombinierte 4×4-Pfad benötigt laut Kapitel 226 statt 465 Takte bei diff = 0. Die 52 Takte des Hadamard-Kerns gelten nur für diesen Teil. Für den Gesamtvergleich dieselben Referenzpixel und Residuen verwenden.

## Quellen und Grenzen

- [18-h264.md](../../18-h264.md)
- [seq/DCT-012.i](../../seq/DCT-012.i)
- [cores/core-11350/logs/DCT-012.run01.log](../../cores/core-11350/logs/DCT-012.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
