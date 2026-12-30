---
title: Bereichsprüfung mit einem Sprung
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
- clamp
- fusion
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-PIPELINE-148
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Bereichsprüfung mit einem Sprung

**Entwurf** · Core 12900

Der 1-Branch-Clamp mit zwei MOVE/ADD-Paaren, OR, CMP und BHI benötigt im Mikrotest 3,99 statt 7,98 Takte pro Paar. Bei der Übernahme die beiden Grenzwerte und den seltenen Rückfallpfad gegen C prüfen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
