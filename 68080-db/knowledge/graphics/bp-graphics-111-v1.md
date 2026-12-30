---
title: Blit-Verfahren nach Kachelgröße wählen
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
- sprite
- tiling
- BLT-001
sources:
- 19-sprite-blit.md
- seq/BLT-001.i
- cores/core-11350/logs/BLT-001.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-111
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Blit-Verfahren nach Kachelgröße wählen

**Quellenbefund** · Core 11350

Bei 8×8 bis 128×128 lag die diskrete MOVE16-Kopie im Kacheltest vor der Scanline-Schleife. Für die Auswahl kleine Einzelkopien, gekachelte Flächen und Zielversatz getrennt messen. Der Durchsatz eines Vollbilds beschreibt kleine Sprites nur unzureichend.

## Quellen und Grenzen

- [19-sprite-blit.md](../../19-sprite-blit.md)
- [seq/BLT-001.i](../../seq/BLT-001.i)
- [cores/core-11350/logs/BLT-001.run01.log](../../cores/core-11350/logs/BLT-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
