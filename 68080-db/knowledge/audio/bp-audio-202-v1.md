---
title: AUD15 für Musik reservieren
type: example
owner: Rudi7503
status: draft
origin: ai-assisted
basis: [source-code]
components: [saga-audio-arne]
applies_to:
  core: any
  os: [any]
  board: [v4-unicorn]
  mode: [any]
tags: [AUD15, DMA, SFX]
sources: [../Projects/V4_TileShooter/audio16.s]
apollo68080db:
  schema: 1
  id: BP-AUDIO-202
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# AUD15 für Musik reservieren

Der TileShooter legt die Musikschleife auf AUD15 und vergibt AUD0 bis AUD14 zyklisch an kurze Effekte. Eine Effekt-ID bezeichnet einen Tabelleneintrag und ist keine Kanalnummer.

## Nachweis und Grenzen

[Projektquelle](../../../Projects/V4_TileShooter/audio16.s), Zeilen 211 und 382–400. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.
