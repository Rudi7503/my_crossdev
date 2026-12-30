---
title: ADPCM nach Kanalmodus auswerten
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
- adpcm
- stereo
sources:
- 10-adpcm.md
apollo68080db:
  schema: 1
  id: BP-AUDIO-102
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# ADPCM nach Kanalmodus auswerten

**Quellenbefund** · Core 11350

Fresh15 benötigt im dokumentierten 4-Bit-Vergleich 784 Takte für Stereo gegenüber 1.546 in der Ausgangsfassung. M/S liegt bei 920, Mono bei 729. Für einen Vergleich dieselbe Blockgröße und denselben Kanalmodus verwenden.

## Quellen und Grenzen

- [10-adpcm.md](../../10-adpcm.md)
