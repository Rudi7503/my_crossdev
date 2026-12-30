---
title: UNPACK1632 mit separatem Lesezeiger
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
- unpack
- postincrement
sources:
- 27-hurrican-blitting.md
- measurements/v5-files/Hurrican-Cave-Postincrement.csv
- measurements/v5-files/LINE0-PRE.post1.log
- measurements/v5-files/LINE0-POST.post1.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-144
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# UNPACK1632 mit separatem Lesezeiger

**Quellenbefund** · Core 12900

Auf dem A6000 verkürzt Postinkrement statt fester Versätze den Lampenpass von 6,226 auf 3,851 ms bei 640×480. Der Kern liest acht Bytes je UNPACK in zwei 64-Bit-Register. Den zusätzlichen Adressregistersatz sichern und bei In-place-Verarbeitung ungelesene Daten schützen.

## Quellen und Grenzen

- [27-hurrican-blitting.md](../../27-hurrican-blitting.md)
- [measurements/v5-files/Hurrican-Cave-Postincrement.csv](../../measurements/v5-files/Hurrican-Cave-Postincrement.csv)
- [measurements/v5-files/LINE0-PRE.post1.log](../../measurements/v5-files/LINE0-PRE.post1.log)
- [measurements/v5-files/LINE0-POST.post1.log](../../measurements/v5-files/LINE0-POST.post1.log)
