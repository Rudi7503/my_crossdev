---
title: MOVEX im Bitstrom von geschätzten Varianten trennen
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
- endian
sources:
- 11-adpcm-candidates.md
apollo68080db:
  schema: 1
  id: BP-AUDIO-103
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVEX im Bitstrom von geschätzten Varianten trennen

**Quellenbefund** · Core 11350

Fresh15 liest vier Bytes mit Byte-Tausch per MOVEX.L. Die drei Einsätze je Block gehören zum getesteten Decoder. Eine mögliche VPERM-Entpackung braucht einen eigenen Golden-Test. Ein Ziel unter 700 Takten ist keine Messung.

## Quellen und Grenzen

- [11-adpcm-candidates.md](../../11-adpcm-candidates.md)
