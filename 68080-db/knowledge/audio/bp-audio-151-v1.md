---
title: Bitpuffer im Register halten
type: reference
owner: Rudi7503
status: draft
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
- mp2
- bitreader
- gcc
sources:
- 46-a6000-audio.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-AUDIO-151
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Bitpuffer im Register halten

**Entwurf** · Core 12900

MP2_READ hält bptr, bend, bbuf und bbits über vier Frame-Abschnitte bereit. Die ASM-Tripelschleife verlor mit 10.460 gegen 10.040 ms. Der spätere HQ-Gesamtlauf erreichte 9.500 ms bzw. 13,20× Echtzeit. Bei GCC 6.5 die Spezialisierung direkter Zweige vor einem Inline-Helfer mit Laufzeitflag use_q16 im Listing vergleichen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)
