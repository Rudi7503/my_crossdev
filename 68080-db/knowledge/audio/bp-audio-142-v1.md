---
title: ADPCM-Blöcke bündeln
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
- adpcm
- batching
sources:
- 47-a6000-adpcm.md
- ../Projects/ADPCM_Decoder/tests/A6000-results.txt
apollo68080db:
  schema: 1
  id: BP-AUDIO-142
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# ADPCM-Blöcke bündeln

**Quellenbefund** · Core 12900

Für 7.680 Frames und 7.680 Byte Puffer sinkt der Median mit demselben korrigierten Kern von 696.149 auf 414.775 Zyklen. Mit aktivierter Registersicherung ergab der Nachtest 412.649. Aus verschiedenen Builds keinen Geschwindigkeitsgewinn des SR-Bits ableiten.

## Quellen und Grenzen

- [47-a6000-adpcm.md](../../47-a6000-adpcm.md)
- [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../../../Projects/ADPCM_Decoder/tests/A6000-results.txt)
