---
title: IMDCT spezialisieren und Filterbank einbetten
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
- mp3
- synthesis
- inlining
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-AUDIO-150
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# IMDCT spezialisieren und Filterbank einbetten

**Entwurf** · Core 12900

Für 6, 12 und 18 Taps entfallen Schleifenentscheidungen. IMDCT36_spec spart laut Nachtrag 8,1 Prozent. FB18_inline entfernt 18 Aufrufe je Granule und spart 1,5 Prozent. MP3 HQ erreicht 8,39× Echtzeit bei 64,50 dB. Die Prozentwerte verschiedener Teilpfade nicht addieren.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
