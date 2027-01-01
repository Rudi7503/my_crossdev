---
title: RGB888-Kacheln nach Deckkraft trennen
type: example
owner: Rudi7503
status: draft
origin: ai-assisted
basis: [source-code]
components: [saga-video-isabelle]
applies_to:
  core: any
  os: [any]
  board: [v4-unicorn]
  mode: [any]
tags: [PRX2, MOVE16, STOREILM]
sources: [../Projects/V4_TileShooter/parallax24.s]
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-201
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# RGB888-Kacheln nach Deckkraft trennen

Eine volle Zeile mit 16 RGB888-Pixeln umfasst 48 Bytes. blit_tile_op16 kopiert sie mit drei MOVE16. blit_tile_key16 schreibt bei Magenta als Farbschlüssel mit STOREILM und Masken. Für angeschnittene Kacheln gilt ein eigener Pfad.

## Nachweis und Grenzen

[Projektquelle](../../../Projects/V4_TileShooter/parallax24.s), Zeilen 822–901. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.
