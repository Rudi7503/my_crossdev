---
title: Quantisierung der Schockwelle vergleichen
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
- hurrican
- shockwave
- rounding
sources:
- 27-hurrican-blitting.md
- measurements/v5-files/Hurrican-Schockwelle-Vorberechnet-AB.csv
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-118
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Quantisierung der Schockwelle vergleichen

**Quellenbefund** · Core 12900

Vor dem Addieren auf RGB565 zu reduzieren ändert die Rundung. Beide Varianten stimmen mit ihrer eigenen C-Referenz überein, unterscheiden sich aber an 26.398 bis 45.544 von 307.200 Pixeln um maximal eine Kanalstufe. Der feste Ringmittelpunkt deckt bewegte Spielszenen nicht ab.

## Quellen und Grenzen

- [27-hurrican-blitting.md](../../27-hurrican-blitting.md)
- [measurements/v5-files/Hurrican-Schockwelle-Vorberechnet-AB.csv](../../measurements/v5-files/Hurrican-Schockwelle-Vorberechnet-AB.csv)
