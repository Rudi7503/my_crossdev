---
title: JPEG mit ausschließlich DC-Anteil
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
- jpeg
- sparse
- DCT-010
sources:
- 16-jpeg.md
- seq/DCT-010.i
- cores/core-11350/logs/DCT-010.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-108
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# JPEG mit ausschließlich DC-Anteil

**Quellenbefund** · Core 11350

Vor der vollständigen IDCT feststellen, ob alle AC-Koeffizienten null sind. Das Kapitel meldet 79 Takte für den DC-Fall und 1.043 für den allgemeinen Pfad mit PACKUSWB. Den Nutzen mit dem tatsächlichen Anteil dünn besetzter Blöcke bestimmen.

## Quellen und Grenzen

- [16-jpeg.md](../../16-jpeg.md)
- [seq/DCT-010.i](../../seq/DCT-010.i)
- [cores/core-11350/logs/DCT-010.run01.log](../../cores/core-11350/logs/DCT-010.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
